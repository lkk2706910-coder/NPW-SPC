# 把 test 站的 sched_checks.json（down chart 作業區的勾選）合併進正式站的檔。
# 用途：正式站換成新版頁面時，把這幾天在 test 站勾的紀錄帶過去，正式站原有的勾選也保留。
# 規則：key（機台|日期|測項）取聯集；兩邊都有同一個 key 時，留 at（勾選時間 yyyy-MM-dd HH:mm:ss）比較晚的那筆。
# 執行前會先把正式檔備份成 sched_checks.json.bak_時間。
# 時機：部署新版頁面之後、開始用正式站之前；中間不要有人在兩邊打勾。
# 用法：雙擊 Merge-SchedChecks.cmd，或
#   powershell -NoProfile -ExecutionPolicy Bypass -File Merge-SchedChecks.ps1 [-Live 路徑] [-Test 路徑] [-WhatIf]
param(
    [string]$Live = '\\umcesidb02\TF\TF2\EQ1\AMAT\NPW\sched_checks.json',
    [string]$Test = '\\umcesidb02\TF\TF2\EQ1\AMAT\NPW\test\sched_checks.json',
    [switch]$WhatIf     # 只顯示會怎麼合併，不寫檔
)
$ErrorActionPreference = 'Stop'

function Read-Checks([string]$path) {
    # 讀成 hashtable：key → @{ by; at }。檔不存在或是空的就當 0 筆。
    $m = [ordered]@{}
    if (-not (Test-Path -LiteralPath $path)) { Write-Host "  找不到 $path，當作 0 筆" -ForegroundColor Yellow; return $m }
    $raw = Get-Content -LiteralPath $path -Raw -Encoding UTF8
    if (-not $raw -or -not $raw.Trim()) { return $m }
    $obj = $raw | ConvertFrom-Json
    foreach ($p in $obj.PSObject.Properties) {
        $v = $p.Value
        if ($v -is [string] -or $v -is [int] -or $v -is [bool]) { $v = [pscustomobject]@{ by = ''; at = '' } }   # 很舊的格式（值只有 1）
        $m[$p.Name] = [pscustomobject]@{ by = [string]$v.by; at = [string]$v.at }
    }
    return $m
}

Write-Host "正式檔：$Live"
Write-Host "test 檔：$Test"
$a = Read-Checks $Live
$b = Read-Checks $Test
Write-Host ("正式 {0} 筆，test {1} 筆" -f $a.Count, $b.Count)

$m = [ordered]@{}
foreach ($k in $a.Keys) { $m[$k] = $a[$k] }
$added = New-Object System.Collections.ArrayList
$newer = New-Object System.Collections.ArrayList
foreach ($k in $b.Keys) {
    if (-not $m.Contains($k)) { $m[$k] = $b[$k]; [void]$added.Add($k) }
    elseif ([string]$b[$k].at -gt [string]$m[$k].at) { $m[$k] = $b[$k]; [void]$newer.Add($k) }
}

Write-Host ""
Write-Host ("合併後 {0} 筆：新增 {1}、以 test 的較新紀錄取代 {2}" -f $m.Count, $added.Count, $newer.Count) -ForegroundColor Cyan
foreach ($k in $added) { Write-Host ("  + {0}  [{1} {2}]" -f $k, $m[$k].by, $m[$k].at) }
foreach ($k in $newer) { Write-Host ("  ~ {0}  正式 [{1} {2}] → test [{3} {4}]" -f $k, $a[$k].by, $a[$k].at, $m[$k].by, $m[$k].at) }

if ($added.Count -eq 0 -and $newer.Count -eq 0) { Write-Host "沒有需要合併的資料，正式檔不動。"; exit 0 }
if ($WhatIf) { Write-Host "（-WhatIf：沒有寫檔）" -ForegroundColor Yellow; exit 0 }

# 輸出格式與網頁 savecheck 寫的一樣：{"key":{"by":"...","at":"..."},...}，UTF-8
$out = [ordered]@{}
foreach ($k in $m.Keys) { $out[$k] = [ordered]@{ by = $m[$k].by; at = $m[$k].at } }
$json = ($out | ConvertTo-Json -Compress -Depth 3)
if ($m.Count -eq 0) { $json = '{}' }

if (Test-Path -LiteralPath $Live) {
    $bak = $Live + '.bak_' + (Get-Date -Format 'yyyyMMdd_HHmmss')
    Copy-Item -LiteralPath $Live -Destination $bak
    Write-Host "已備份正式檔 → $bak"
}
[System.IO.File]::WriteAllText($Live, $json, [System.Text.Encoding]::UTF8)
Write-Host "已寫入 $Live（$($m.Count) 筆）" -ForegroundColor Green

# 讀回來確認筆數
$chk = Read-Checks $Live
if ($chk.Count -ne $m.Count) { Write-Host ("讀回筆數 {0} 與預期 {1} 不符，請檢查備份檔" -f $chk.Count, $m.Count) -ForegroundColor Red; exit 1 }
Write-Host "讀回確認 OK。接下來重新整理正式網頁，勾選應該都在。"
