#   NPW iAUTO 背景工具（個人版）
#   ---------------------------
#   在使用者自己的電腦上執行：向網頁（webUrl）領自己的工作，於已登入的 iAUTO User Interface 視窗
#   用 UI Automation 開啟 Full Auto → NPW Customization 延測 / 加測、填表、SUBMIT、擷取畫面、回報結果。
#   2.0 起所有讀寫都走網頁的 ?op=iauto… API，工具不碰共用資料夾，使用者不需要任何資料夾權限。
#
#   用法（必須 STA）：
#     powershell -STA -ExecutionPolicy Bypass -File NpwIautoWorker.ps1
#     powershell -STA -ExecutionPolicy Bypass -File NpwIautoWorker.ps1 -DryRun     # 只找控制項、不輸入不送出
#     powershell -STA -ExecutionPolicy Bypass -File NpwIautoWorker.ps1 -Once       # 處理一筆就結束
#
#   設定：同資料夾 iauto.config.xml。控制項對應請先用 Inspect-IautoUi.ps1 取得。
[CmdletBinding()]
param(
    [string]$ConfigPath = '',
    [switch]$DryRun,
    [switch]$Once
)

$ErrorActionPreference = 'Stop'
# 腳本所在資料夾（從 UNC 路徑執行時 $PSScriptRoot 可能是空的，改用 $PSCommandPath / MyInvocation）
$ScriptDir = $PSScriptRoot
if (-not $ScriptDir -and $PSCommandPath) { $ScriptDir = Split-Path -Parent $PSCommandPath }
if (-not $ScriptDir -and $MyInvocation.MyCommand.Path) { $ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path }
if (-not $ScriptDir) { $ScriptDir = (Get-Location).Path }
if (-not $ConfigPath) { $ConfigPath = Join-Path $ScriptDir 'iauto.config.xml' }
if (-not (Test-Path $ConfigPath)) { Write-Host "找不到設定檔 $ConfigPath" -ForegroundColor Red; exit 2 }
$ToolVersion = '2.14'   # EQ2（ULKCVD）版，從 TF2 CVD 版 2.7 分出來，之後各自編號
if ([System.Threading.Thread]::CurrentThread.GetApartmentState() -ne 'STA') {
    Write-Host 'UI Automation 需要 STA，請用：powershell -STA -ExecutionPolicy Bypass -File NpwIautoWorker.ps1' -ForegroundColor Red
    exit 2
}

Add-Type -AssemblyName UIAutomationClient
Add-Type -AssemblyName UIAutomationTypes
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
# 關掉主控台的「快速編輯模式」：滑鼠在黑視窗裡點一下就會進入選取狀態（標題出現「選取」），整個程式會停住不動直到按 Enter / Esc，
# 看起來像卡住。關掉之後點視窗不會暫停；要複製文字改用標題列右鍵 → 編輯 → 標記
try {
    Add-Type -Namespace NpwCon -Name Mode -MemberDefinition @'
[DllImport("kernel32.dll")] public static extern IntPtr GetStdHandle(int nStdHandle);
[DllImport("kernel32.dll")] public static extern bool GetConsoleMode(IntPtr h, out uint mode);
[DllImport("kernel32.dll")] public static extern bool SetConsoleMode(IntPtr h, uint mode);
'@
    $conIn = [NpwCon.Mode]::GetStdHandle(-10); $conMode = [uint32]0
    if ([NpwCon.Mode]::GetConsoleMode($conIn, [ref]$conMode)) {
        $newMode = ($conMode -band (-bnot [uint32]0x40)) -bor [uint32]0x80   # 清掉 ENABLE_QUICK_EDIT_MODE，設 ENABLE_EXTENDED_FLAGS
        [void][NpwCon.Mode]::SetConsoleMode($conIn, [uint32]$newMode)
    }
} catch { }
Add-Type @"
using System;
using System.Runtime.InteropServices;
public static class NpwNative {
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr hWnd);
    [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);
    [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr hWnd);
    [DllImport("user32.dll")] public static extern void keybd_event(byte bVk, byte bScan, uint dwFlags, UIntPtr dwExtraInfo);
    [DllImport("user32.dll")] public static extern bool IsHungAppWindow(IntPtr hWnd);
    [DllImport("user32.dll")] public static extern bool IsWindow(IntPtr hWnd);
    [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr hWnd);
    public delegate bool EnumWindowsProc(IntPtr hWnd, IntPtr lParam);
    [DllImport("user32.dll")] public static extern bool EnumWindows(EnumWindowsProc cb, IntPtr lParam);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern int GetWindowTextW(IntPtr hWnd, System.Text.StringBuilder sb, int max);
    // Top-level window whose caption matches the regex, found with plain Win32 calls only.
    // GetWindowText on another process's window reads the cached caption and never waits for that process,
    // so this works even when the app is hung (UI Automation would block there).
    public static IntPtr FindTopWindow(string pattern) {
        IntPtr found = IntPtr.Zero;
        var rx = new System.Text.RegularExpressions.Regex(pattern);
        EnumWindows(delegate(IntPtr h, IntPtr l) {
            if (!IsWindowVisible(h)) return true;
            var sb = new System.Text.StringBuilder(512);
            GetWindowTextW(h, sb, 512);
            if (sb.Length > 0 && rx.IsMatch(sb.ToString())) { found = h; return false; }
            return true;
        }, IntPtr.Zero);
        return found;
    }
}
"@
# 切換 Caps Lock：SendKeys 的 {CAPSLOCK} 在 iAUTO 視窗上有時沒效（關了還是打出小寫），改用 keybd_event 直接按一下 Caps Lock 鍵，之後讀回狀態確認
function Set-CapsLock([bool]$on) {
    for ($try = 0; $try -lt 2; $try++) {
        if ([System.Console]::CapsLock -eq $on) { return $true }
        [NpwNative]::keybd_event(0x14, 0x45, 0x1, [UIntPtr]::Zero); Start-Sleep -Milliseconds 40
        [NpwNative]::keybd_event(0x14, 0x45, 0x3, [UIntPtr]::Zero); Note-Synthetic; Start-Sleep -Milliseconds 150
    }
    return ([System.Console]::CapsLock -eq $on)
}

# ---------- 設定 ----------
[xml]$Cfg = Get-Content -Path $ConfigPath -Encoding UTF8
# 網頁網址（TF2_EQ2 NPW.aspx）：工具的所有讀寫都經由它的 ?op=iauto… 端點。從網頁「下載背景工具」拿到的設定檔已自動填好
$WebUrl = ''
try { $WebUrl = ([string]$Cfg.config.webUrl).Trim() } catch { }
if (-not $WebUrl) { Write-Host '設定檔缺少 webUrl（網頁 TF2_EQ2 NPW.aspx 的網址，例如 http://主機/TF2_EQ2/TF2_EQ2%20NPW.aspx）。從網頁「下載背景工具」拿到的設定檔會自動填好。' -ForegroundColor Red; exit 2 }
if ($WebUrl -notmatch '^https?://') { Write-Host "webUrl 必須是 http:// 或 https:// 開頭：$WebUrl" -ForegroundColor Red; exit 2 }
$WebUrl = $WebUrl -replace '[?#].*$', ''
$WebTimeout = 30
# https 的網站需要 TLS 1.2（PowerShell 5.1 預設可能只開 TLS 1.0）
if ($WebUrl -match '^https://') { try { [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor [System.Net.SecurityProtocolType]::Tls12 } catch { } }
try { if (([string]$Cfg.config.queueRoot).Trim()) { Write-Host 'queueRoot 已不再使用（2.0 起改走網頁 API，共用資料夾只有網站會寫），可從設定檔刪掉' -ForegroundColor Gray } } catch { }
$UserName  = $Cfg.config.userName.Trim()
if (-not $UserName) { $UserName = $env:USERNAME }
$PollSeconds = [int]$Cfg.config.pollSeconds
$HeartbeatSeconds = [int]$Cfg.config.heartbeatSeconds
# 向網頁領工作的間隔：剛啟動或剛做完工作的 5 分鐘內用 pollSeconds（最少 5 秒，舊設定檔寫 3 也當 5），
# 之後閒置用 idlePollSeconds（預設 30 秒，最多 60 秒：網頁超過 90 秒沒有心跳就當離線）
if ($PollSeconds -lt 5) { $PollSeconds = 5 }
if ($PollSeconds -gt 60) { $PollSeconds = 60 }
$IdlePollSeconds = 30
if ($null -ne $Cfg.config.idlePollSeconds -and [string]$Cfg.config.idlePollSeconds -ne '') { $IdlePollSeconds = [int]$Cfg.config.idlePollSeconds }
if ($IdlePollSeconds -gt 60) { $IdlePollSeconds = 60 }
if ($IdlePollSeconds -lt $PollSeconds) { $IdlePollSeconds = $PollSeconds }
$ActiveSeconds = 300
$script:LastActive = Get-Date
function Get-PollDelay { if (((Get-Date) - $script:LastActive).TotalSeconds -lt $ActiveSeconds) { return $PollSeconds } else { return $IdlePollSeconds } }
if ($HeartbeatSeconds -le 0) { $HeartbeatSeconds = 5 }
# 一筆工作做到 SUBMIT 之前最多幾秒（0 = 不限制）；超過就當失敗（暫時性失敗會自動重排）並把 iAUTO 畫面清回第一頁
$JobTimeout = 300
if ($null -ne $Cfg.config.jobTimeoutSeconds -and [string]$Cfg.config.jobTimeoutSeconds -ne '') { $JobTimeout = [int]$Cfg.config.jobTimeoutSeconds }
# iAUTO 畫面沒有回應（視窗超過 5 秒沒處理訊息，工作管理員會顯示「沒有回應」）時最多等幾秒；還是不動就把工作判失敗（0 = 不偵測）
$HungWait = 30
if ($null -ne $Cfg.config.hungSeconds -and [string]$Cfg.config.hungSeconds -ne '') { $HungWait = [int]$Cfg.config.hungSeconds }
$AskQueued = ([string]$Cfg.config.askQueuedOnStart).Trim() -ne 'false'   # 啟動時佇列有排隊中的工作先問（預設問）
# 暫時性失敗（找不到視窗 / 按鈕、等不到畫面、逾時…）自動重排：maxAttempts = 同一筆最多做幾次（含第一次），delaySeconds = 重排後多久再做
$RetryMax = 2; $RetryDelay = 60
$retryNode = $Cfg.config.retry
if ($retryNode) {
    try { if ([string]$retryNode.maxAttempts -ne '') { $RetryMax = [int]$retryNode.maxAttempts } } catch { }
    try { if ([string]$retryNode.delaySeconds -ne '') { $RetryDelay = [int]$retryNode.delaySeconds } } catch { }
}
if ($RetryMax -lt 1) { $RetryMax = 1 }
# logs\ images\ jobs\ 保留天數（0 = 不清理）
$KeepDays = 30
if ($null -ne $Cfg.config.keepDays -and [string]$Cfg.config.keepDays -ne '') { $KeepDays = [int]$Cfg.config.keepDays }
# 輸入方式：foreground = 真的滑鼠鍵盤（iAUTO 要在最前面、執行中使用者不能動電腦）；
#           background = 用 PostMessage 對 iAUTO 視窗送滑鼠 / 鍵盤訊息 + UIA pattern（不動游標、不搶前景、使用者可以繼續用電腦）
#           Probe-IautoBackground 實驗結果：WM_CHAR 打字 + Tab、SetValue + Tab、PostMessage 滑鼠點列、InvokePattern 按鈕在背景都被 iAUTO 接受
$InputMode = 'foreground'
try { $im = [string]$Cfg.config.inputMode; if ($im) { $InputMode = $im.Trim().ToLower() } } catch { }
$Background = ($InputMode -eq 'background')
$App = $Cfg.config.app

# ---------- 網頁 API ----------
# 每個呼叫都帶 user（網站有 Windows 驗證時以登入帳號為準）。失敗時 Invoke-RestMethod 會丟例外，Web-ErrorText 把網站回的 error 接在訊息後面
function Web-Url([string]$op, [hashtable]$query) {
    $u = $WebUrl + '?op=' + $op + '&user=' + [Uri]::EscapeDataString($UserName)
    if ($query) { foreach ($k in $query.Keys) { $u += '&' + $k + '=' + [Uri]::EscapeDataString([string]$query[$k]) } }
    return $u
}
function Web-Get([string]$op, [hashtable]$query) {
    return Invoke-RestMethod -Uri (Web-Url $op $query) -Method Get -UseDefaultCredentials -TimeoutSec $WebTimeout -Headers @{ 'Cache-Control' = 'no-cache' }
}
function Web-Post([string]$op, [hashtable]$body, [hashtable]$query) {
    if (-not $body) { $body = @{} }
    $body['user'] = $UserName
    $json = $body | ConvertTo-Json -Compress -Depth 5
    $bytes = [System.Text.Encoding]::UTF8.GetBytes($json)   # 用 byte[] 送，PowerShell 5.1 才不會把中文照 ANSI 編碼
    return Invoke-RestMethod -Uri (Web-Url $op $query) -Method Post -Body $bytes -ContentType 'application/json; charset=utf-8' -UseDefaultCredentials -TimeoutSec $WebTimeout
}
function Web-PostFile([string]$op, [hashtable]$query, [string]$file, [string]$contentType) {
    return Invoke-RestMethod -Uri (Web-Url $op $query) -Method Post -InFile $file -ContentType $contentType -UseDefaultCredentials -TimeoutSec $WebTimeout
}
function Web-ErrorText($err) {
    $m = [string]$err.Exception.Message
    try {
        $resp = $err.Exception.Response
        if ($resp) {
            $sr = New-Object System.IO.StreamReader($resp.GetResponseStream()); $t = $sr.ReadToEnd(); $sr.Dispose()
            if ($t) { try { $j = $t | ConvertFrom-Json; if ($j.error) { $m = $m + '：' + [string]$j.error } } catch { $m = $m + '：' + $t.Substring(0, [Math]::Min(200, $t.Length)) } }
        }
    } catch { }
    return $m
}
# 網頁連不上時只印一次，恢復時再印一次（不然每次重試都印會洗版）
$script:WebDown = $false
function Note-WebFail([string]$what, $err) {
    if (-not $script:WebDown) { Write-Host ('[' + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss') + "] $what 失敗：" + (Web-ErrorText $err) + "（網頁 $WebUrl；會一直重試）") -ForegroundColor Yellow; $script:WebDown = $true }
}
function Note-WebOk { if ($script:WebDown) { Write-Host ('[' + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss') + '] 網頁連線恢復') -ForegroundColor Green; $script:WebDown = $false } }

# 工作紀錄：執行工作時每一行都累積起來，隔幾秒或滿 4 KB 送一次到網頁（logs\<id>.txt），工作結束再送最後一批
$script:LogJobId = ''
$script:LogBuf = New-Object System.Text.StringBuilder
$script:LogFlushAt = Get-Date
function Flush-Log {
    $script:LogFlushAt = Get-Date
    if (-not $script:LogJobId -or $script:LogBuf.Length -eq 0) { return }
    $text = $script:LogBuf.ToString(); [void]$script:LogBuf.Clear()
    try { Web-Post 'iautologappend' @{ id = $script:LogJobId; text = $text } | Out-Null }
    catch { Write-Host ('  （工作紀錄送不到網頁：' + (Web-ErrorText $_) + '）') -ForegroundColor Yellow }
}
function Log([string]$msg, [string]$color = 'Gray') {
    $line = '[' + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss') + '] ' + $msg
    Write-Host $line -ForegroundColor $color
    if ($script:LogJobId) {
        [void]$script:LogBuf.AppendLine($line)
        if ($script:LogBuf.Length -ge 4096 -or ((Get-Date) - $script:LogFlushAt).TotalSeconds -ge 3) { Flush-Log }
    }
}
# 本機截圖暫存（上傳到網頁後留著備查，2 天後自動清）
$ShotDir = Join-Path $env:TEMP 'npw_iauto_shots'
New-Item -ItemType Directory -Force -Path $ShotDir | Out-Null
function Get-ShotPath([string]$id) { return (Join-Path $ShotDir "$id.png") }

# ---------- 佇列（經由網頁 API）----------
# 心跳：網頁以「90 秒內有心跳且 state 不是 stopped」當在線。執行工作時也要持續送（每個步驟 / Check-Cancel 都會 Touch），
# 不然一筆 3 分鐘的工作做到一半網頁就顯示未連線。附帶目前工作（id / 說明 / 開始時間）給「所有背景工具」總覽看。
# 網頁回應裡的 cancel = 使用者按了「中止」，順便記下來，不用另外查
$script:LastHb = [DateTime]::MinValue
$script:HbJob = $null
$script:CancelSeen = $false
function Write-Heartbeat([string]$state) {
    try {
        $b = @{ state = $state; machine = $env:COMPUTERNAME; toolVersion = $ToolVersion; pid = [string]$PID; startedUtc = $script:StartedUtc; iautoHung = (Get-HungFlag) }
        if ($script:HbJob -and $state -ne 'idle' -and $state -ne 'stopped') { $b.jobId = [string]$script:HbJob.id; $b.jobDesc = [string]$script:HbJob.desc; $b.jobSinceUtc = [string]$script:HbJob.since }
        $r = Web-Post 'iautoheartbeat' $b
        Note-WebOk
        if ($r -and $r.cancel -and $b.jobId -and $script:CurrentJobId -eq $b.jobId) { $script:CancelSeen = $true }
    } catch { Note-WebFail 'heartbeat' $_ }
    $script:LastHb = Get-Date
}
$script:StartedUtc = [DateTime]::UtcNow.ToString('o')
# 執行中的工作每隔 heartbeatSeconds 才真的送一次（各步驟都會呼叫，不用自己算時間）
function Touch-Heartbeat([string]$state = 'busy') {
    if (((Get-Date) - $script:LastHb).TotalSeconds -ge $HeartbeatSeconds) { Write-Heartbeat $state }
}
# 網站記 state / phase / error；第一次 running 記 startedUtc，完成或失敗記 finishedUtc（網頁排程工作窗格算花費時間用）
# 進度回報（running）送不出去只記警告、不中斷工作；最後的完成 / 失敗送不出去才丟例外
function Update-Job([string]$id, [string]$state, [string]$phase, [string]$error) {
    try { Web-Post 'iautoupdate' @{ id = $id; state = $state; phase = $phase; error = $error; machine = $env:COMPUTERNAME } | Out-Null; Note-WebOk }
    catch { if ($state -eq 'running') { Log ('進度回報失敗（忽略）：' + (Web-ErrorText $_)) 'Yellow' } else { throw ('回報結果到網頁失敗：' + (Web-ErrorText $_)) } }
    if ($state -eq 'running') { Touch-Heartbeat 'busy' }
}
# 暫時性失敗 → 請網站放回佇列：state 回 queued、記第幾次重試與「不早於」時刻；網站會建一張時間戳 = 那個時刻的 ticket，到時才領得到
function Requeue-Job([string]$id, [int]$attempt, [string]$reason) {
    $phase = "暫時性失敗，$RetryDelay 秒後自動重試（第 $attempt 次重試，最多 $($RetryMax - 1) 次）：$reason"
    try { Web-Post 'iautorequeue' @{ id = $id; attempt = $attempt; delaySeconds = $RetryDelay; phase = $phase } | Out-Null }
    catch { throw ('重排工作失敗：' + (Web-ErrorText $_)) }
}
# 工作結束（不論成敗）：請網站拿掉 running ticket 與中止旗標
function Release-Job([string]$id) {
    try { Web-Post 'iautorelease' @{ id = $id } | Out-Null } catch { Log ('釋放工作失敗：' + (Web-ErrorText $_)) 'Yellow' }
}
# 哪些錯誤算「暫時性」（畫面沒跟上、找不到控制項、逾時…重做一次通常就好）；iAUTO 明確拒絕（Duplicate、格式錯誤、超過有效時間、
# 查無資料、網頁對照設定不對…）不算，重做也會一樣。沒列到的一律當非暫時性，不要無限重試
function Test-TransientError([string]$msg) {
    if (-not $msg) { return $false }
    if ($msg -match '失敗：|Duplicate|格式錯誤|超過NC單有效時間|限制|不可為空|缺少必要欄位|沒有任何 action|找不到對應的延測|狀態為|無法決定|沒有符合|查詢結果沒有|下拉清單裡沒有|加錯列|設定檔沒有') { return $false }
    if ($msg -match '^工作逾時') { return $true }
    if ($msg -match '找不到 iAUTO|沒有回應|讀不到.*port 機況|還在排隊|找不到.*(按鈕|功能表|表格|儲存格|選項)|等不到|不在畫面上|無法點擊|無法點選|無法雙擊|無法用鍵盤|沒有回到第一頁|回不到第一頁|沒有開出|欄位無法設定為|勾不起來|無法在查詢結果選到|表格沒有新增列|RESET 之後') { return $true }
    return $false
}
# ---------- 所有使用者共用的檔案（網站 shared\ 資料夾，經由 ?op=iautoshared）----------
# 欄位填法記憶 strategy.json、測項排程時刻 sched_cache.json：新電腦不用從頭學
function Get-SharedText([string]$name) {
    try { $r = Web-Get 'iautoshared' @{ name = $name }; Note-WebOk; return [string]$r.text }
    catch { Log ("讀取共用 $name 失敗（忽略）：" + (Web-ErrorText $_)) 'Yellow'; return '' }
}
function Set-SharedText([string]$name, [string]$text) {
    Web-Post 'iautoshared' @{ name = $name; text = $text } | Out-Null
}
# ---------- 測項排程時刻快取（sched_cache.json）----------
# 延測的 QUERY 結果有每個測項的 SCHSTARTDATE / SCHSTARTTIME；加測決定 Life Time 要知道這個時刻，所以每次查詢都記下來，
# key = EQPID|MONITOR NAME，值 = 日期、時刻、記錄時間（超過 3 天的不用）
function Load-SchedCache {
    $h = @{}
    try {
        $raw = Get-SharedText 'sched_cache.json'
        if ($raw -and $raw.Trim()) { $obj = $raw | ConvertFrom-Json; foreach ($prop in $obj.PSObject.Properties) { $h[[string]$prop.Name] = $prop.Value } }
    } catch { }
    return $h
}
function Save-SchedCache($headers, $rows) {
    $ci = -1; $cn = -1; $cd = -1; $ct = -1
    for ($i = 0; $i -lt $headers.Count; $i++) {
        $h = ([string]$headers[$i]).Trim().ToUpper()
        if ($h -eq 'EQPID') { $ci = $i } elseif ($h -eq 'MONITOR NAME') { $cn = $i } elseif ($h -eq 'SCHSTARTDATE') { $cd = $i } elseif ($h -eq 'SCHSTARTTIME') { $ct = $i }
    }
    if ($ci -lt 0 -or $cn -lt 0 -or $cd -lt 0 -or $ct -lt 0) { return }
    $cache = Load-SchedCache
    $now = [DateTime]::Now.ToString('o'); $n = 0
    foreach ($r in $rows) {
        if ($r.Cells.Count -le [Math]::Max([Math]::Max($ci, $cn), [Math]::Max($cd, $ct))) { continue }
        $eqp = ([string]$r.Cells[$ci]).Trim(); $nm = ([string]$r.Cells[$cn]).Trim(); $d = ([string]$r.Cells[$cd]).Trim(); $t = ([string]$r.Cells[$ct]).Trim()
        if (-not $eqp -or -not $nm -or $d -notmatch '^\d{8}$' -or $t -notmatch '^\d{1,6}$') { continue }
        $cache[($eqp + '|' + $nm).ToUpper()] = @{ d = $d; t = $t.PadLeft(6, '0'); at = $now }; $n++
    }
    if ($n -eq 0) { return }
    $sb = New-Object System.Text.StringBuilder; [void]$sb.Append('{')
    $first = $true
    foreach ($k in $cache.Keys) {
        $v = $cache[$k]
        if (-not $first) { [void]$sb.Append(',') }; $first = $false
        [void]$sb.Append('"' + $k.Replace('\', '\\').Replace('"', '\"') + '":{"d":"' + [string]$v.d + '","t":"' + [string]$v.t + '","at":"' + [string]$v.at + '"}')
    }
    [void]$sb.Append('}')
    try { Set-SharedText 'sched_cache.json' $sb.ToString() } catch { Log ('寫入 sched_cache.json 失敗（忽略）：' + (Web-ErrorText $_)) 'Yellow'; return }
    Log "已記下 $n 個測項的排程時刻（加測決定 Life Time 用）" 'Gray'
}
# 回傳測項的排程時刻 [DateTime]，沒有或太舊回 $null
function Get-SchedTime([string]$eqp, [string]$name) {
    if (-not $eqp -or -not $name) { return $null }
    $cache = Load-SchedCache
    $v = $cache[($eqp.Trim() + '|' + $name.Trim()).ToUpper()]
    if (-not $v) { return $null }
    try {
        $at = [DateTime]::Parse([string]$v.at); if (((Get-Date) - $at).TotalDays -gt 3) { return $null }
        return [DateTime]::ParseExact(([string]$v.d) + ([string]$v.t).PadLeft(6, '0'), 'yyyyMMddHHmmss', $null)
    } catch { return $null }
}
# 網頁「中止」執行中的工作：網站記一個旗標；每個步驟開始前檢查（最多每 5 秒問網頁一次，心跳回應也會帶），看到就丟出固定訊息，
# 主迴圈接到後把 iAUTO 畫面清掉（第二頁 CANCEL、第一頁 RESET）並把工作標成「已由使用者中止」。旗標由網站在 Release-Job 時清掉
$script:CancelMsg = '使用者從網頁中止這筆工作'
$script:CurrentJobId = ''
$script:LastCancelCheck = [DateTime]::MinValue
function Test-CancelRequested([string]$id) {
    if (-not $id) { return $false }
    if ($script:CancelSeen) { return $true }
    if (((Get-Date) - $script:LastCancelCheck).TotalSeconds -lt 5) { return $false }
    $script:LastCancelCheck = Get-Date
    try { $r = Web-Get 'iautocancelled' @{ id = $id }; if ($r.cancel) { $script:CancelSeen = $true; return $true } } catch { }
    return $false
}
function Clear-CancelFlag([string]$id) { $script:CancelSeen = $false }
# 工作逾時：Run-Job 開始時記 JobStart；按 SUBMIT 之前的每個檢查點比一下時間，超過 jobTimeoutSeconds 就丟出固定開頭的訊息。
# 按了 SUBMIT（SubmitStarted）之後不再逾時：NC 可能已經建立，中途放棄反而不知道結果
$script:JobStart = $null
$script:SubmitStarted = $false
$script:TimeoutMsg = "工作逾時：超過 $JobTimeout 秒還沒做到 SUBMIT"
function Check-Timeout {
    if ($script:JobStart -and $JobTimeout -gt 0 -and -not $script:SubmitStarted) {
        if (((Get-Date) - $script:JobStart).TotalSeconds -gt $JobTimeout) { throw $script:TimeoutMsg }
    }
}
# ---------- iAUTO 沒有回應（畫面不動）偵測 ----------
# IsHungAppWindow：視窗超過 5 秒沒處理訊息就算「沒有回應」（工作管理員顯示「沒有回應」用的是同一個判斷）。
# 工作中每個檢查點（Check-Cancel）都看一次：沒有回應就先等最多 hungSeconds 秒，期間恢復就繼續；還是不動就丟出失敗。
# SUBMIT 前算暫時性失敗（會自動重排一次，重排前要清畫面；畫面清不掉就直接失敗）；SUBMIT 後不重排，請使用者到 iAUTO 確認 NC
# 注意：這裡只能用 Win32（EnumWindows / GetWindowText / IsHungAppWindow），不能經過 UI Automation：
# UIA 讀一個沒有回應的視窗時自己也會卡住，2.1 閒置迴圈就是這樣停住、不送心跳的
$script:HungMsg = 'iAUTO 沒有回應'
$script:HungHwnd = [IntPtr]::Zero
function Test-IautoHung {
    try {
        $h = $script:HungHwnd
        if ($h -eq [IntPtr]::Zero -or -not [NpwNative]::IsWindow($h)) { $h = [NpwNative]::FindTopWindow([string]$App.windowTitleRegex); $script:HungHwnd = $h }
        if ($h -eq [IntPtr]::Zero) { return $false }
        return [bool][NpwNative]::IsHungAppWindow($h)
    } catch { return $false }
}
function Check-Hung([string]$where = '') {
    if ($HungWait -le 0) { return }
    if (-not (Test-IautoHung)) { return }
    $t0 = Get-Date
    Log ("iAUTO 畫面沒有回應，最多等 $HungWait 秒看會不會恢復…" + $(if ($where) { "（$where）" } else { '' })) 'Yellow'
    while (((Get-Date) - $t0).TotalSeconds -lt $HungWait) {
        Start-Sleep -Milliseconds 1000
        if (-not (Test-IautoHung)) { Log ('  iAUTO 恢復回應（等了 ' + [int]((Get-Date) - $t0).TotalSeconds + ' 秒）') 'Green'; return }
    }
    throw ($script:HungMsg + "（畫面卡住超過 $HungWait 秒" + $(if ($where) { "，$where" } else { '' }) + "），請到電腦上確認 iAUTO，必要時重開 iAUTO 後在網頁重送")
}
# 心跳帶給網頁的旗標（網頁「所有背景工具」與狀態列會顯示「iAUTO 沒有回應」）
function Get-HungFlag { if ($HungWait -gt 0 -and (Test-IautoHung)) { return 'true' }; return 'false' }
# 閒置時也看一下（每次領工作前），狀態改變才記 log、並立刻補一次心跳讓網頁跟著變，不洗版
$script:IdleHungLogged = $false
function Watch-IautoIdle {
    if ($HungWait -le 0) { return }
    $hung = Test-IautoHung
    if ($hung -and -not $script:IdleHungLogged) { Log 'iAUTO 畫面沒有回應（閒置中偵測到）：領到工作時若還是沒回應會失敗，請到電腦上確認 iAUTO' 'Yellow'; $script:IdleHungLogged = $true; $script:LastHb = (Get-Date).AddDays(-1) }
    elseif (-not $hung -and $script:IdleHungLogged) { Log 'iAUTO 恢復回應' 'Green'; $script:IdleHungLogged = $false; $script:LastHb = (Get-Date).AddDays(-1) }
}
function Check-Cancel {
    Check-Timeout
    Check-Hung
    Touch-Heartbeat 'busy'
    if (Test-CancelRequested $script:CurrentJobId) { throw $script:CancelMsg }
}
# 把 iAUTO 畫面清回第一頁（第二頁 CANCEL → RESET）；中止 / 逾時 / 自動重排前用。回傳 $null = 成功，否則是錯誤說明
function Clear-IautoScreen([string]$why) {
    try {
        $w = Find-MainWindow
        if (-not $w) { Log '找不到 iAUTO 視窗，無法清畫面' 'Yellow'; return '找不到 iAUTO 視窗，無法清畫面' }
        $formOpen = $false
        try { $formOpen = ($null -ne (Find-Control $w 'BTN_ADD_ACTION')) -or ($null -ne (Find-Control $w 'BTN_APPLY')) } catch { $formOpen = $true }
        if ($formOpen) { Recover-ToFirstPage $w; Log "已清回第一頁（$why）" } else { Log '表單還沒開啟，不用清畫面' }
        return $null
    } catch {
        Log "清畫面失敗：$($_.Exception.Message)（請手動在 iAUTO 按 CANCEL / RESET）" 'Yellow'
        return ('清畫面失敗：' + $_.Exception.Message + '（請手動在 iAUTO 按 CANCEL / RESET）')
    }
}
# 閒置時每 12 小時請網站清一次超過 keepDays 的 logs\ images\ jobs\（網頁的排程工作窗格最多只看 21 天）；本機截圖暫存清 2 天前的
$script:LastPrune = [DateTime]::MinValue
function Remove-OldFiles {
    if (((Get-Date) - $script:LastPrune).TotalHours -lt 12) { return }
    $script:LastPrune = Get-Date
    try { foreach ($f in Get-ChildItem $ShotDir -Filter '*.png' -ErrorAction SilentlyContinue) { if ($f.LastWriteTime -lt (Get-Date).AddDays(-2)) { Remove-Item $f.FullName -Force -ErrorAction SilentlyContinue } } } catch { }
    if ($KeepDays -le 0) { return }
    try {
        $r = Web-Post 'iautoprune' @{ keepDays = $KeepDays }
        if ($r -and [int]$r.deleted -gt 0) { Log "已清掉 $($r.deleted) 個超過 $KeepDays 天的紀錄 / 截圖 / 工作檔" 'Gray' }
    } catch { }
}
# 向網站領一筆到期的工作（網站把 ticket 從 pending\ 移到 running\ 並回傳工作內容）；沒有就 $null
# 閒置時的心跳併在這個請求裡（heartbeatSeconds 到了才帶 heartbeat = true），閒置每次輪詢只打一次網頁
function Claim-Job {
    $b = @{}
    $hb = (((Get-Date) - $script:LastHb).TotalSeconds -ge $HeartbeatSeconds)
    # heartbeat 送字串 'true'（不要送布林：舊版網站把 JSON 布林轉成 "True"，區分大小寫比對不到，閒置心跳就不會寫）
    if ($hb) { $b = @{ heartbeat = 'true'; machine = $env:COMPUTERNAME; toolVersion = $ToolVersion; pid = [string]$PID; startedUtc = $script:StartedUtc; iautoHung = (Get-HungFlag) } }
    try { $r = Web-Post 'iautoclaim' $b; Note-WebOk; if ($hb) { $script:LastHb = Get-Date } } catch { Note-WebFail '向網頁領工作' $_; return $null }
    if (-not $r -or -not $r.job) { return $null }
    # 之後的程式用 $claim.Xml.job.xxx 讀工作（與 1.x 的 XML 寫法相同），所以包一層 job
    return @{ Id = [string]$r.job.id; Xml = [pscustomobject]@{ job = $r.job }; Ticket = [string]$r.ticket }
}
# 網站回的 JSON：fields = { 名稱: 值 }，actions = [ { 名稱: 值 }, … ]
function Get-JobFields($job) {
    $f = @{}
    $fo = $job.job.fields
    if ($fo) { foreach ($p in $fo.PSObject.Properties) { $f[[string]$p.Name] = [string]$p.Value } }
    $acts = @()
    $ao = $job.job.actions
    if ($ao) {
        foreach ($a in @($ao)) {
            if (-not $a) { continue }
            $one = @{}
            foreach ($p in $a.PSObject.Properties) { $one[[string]$p.Name] = [string]$p.Value }
            $acts += ,$one
        }
    }
    return @{ Fields = $f; Actions = $acts }
}

# ---------- UI Automation 基本工具 ----------
$AE = [System.Windows.Automation.AutomationElement]
$TS = [System.Windows.Automation.TreeScope]
function Find-MainWindow {
    $rx = $App.windowTitleRegex
    foreach ($w in $AE::RootElement.FindAll($TS::Children, [System.Windows.Automation.Condition]::TrueCondition)) {
        try { if ($w.Current.Name -match $rx) { return $w } } catch { }
    }
    return $null
}
function Bring-ToFront($win) {
    $h = [IntPtr]$win.Current.NativeWindowHandle
    if ($h -ne [IntPtr]::Zero) {
        # 背景模式：不搶前景；只有被縮到最小時用 SW_SHOWNOACTIVATE 還原（縮小時控制項沒有座標，滑鼠訊息送不到）
        if ($Background) { if ([NpwNative]::IsIconic($h)) { [NpwNative]::ShowWindow($h, 4) | Out-Null; Start-Sleep -Milliseconds 300 }; return }
        if ([NpwNative]::IsIconic($h)) { [NpwNative]::ShowWindow($h, 9) | Out-Null }
        [NpwNative]::SetForegroundWindow($h) | Out-Null
    }
    Start-Sleep -Milliseconds 300
}
function Find-ByName($root, [string]$name, $scope = $TS::Descendants) {
    # 不分大小寫（YES / Yes / yes 都要找得到）
    $c = New-Object System.Windows.Automation.PropertyCondition($AE::NameProperty, $name, [System.Windows.Automation.PropertyConditionFlags]::IgnoreCase)
    return $root.FindFirst($scope, $c)
}
function Find-ById($root, [string]$id) {
    # 同一個 AutomationId 可能同時存在於被切換掉的分頁（延測 / 加測各一個 TabItem），優先取畫面上看得到的
    $c = New-Object System.Windows.Automation.PropertyCondition($AE::AutomationIdProperty, $id)
    $first = $null
    foreach ($e in $root.FindAll($TS::Descendants, $c)) {
        try { if (-not $first) { $first = $e }; if (-not $e.Current.IsOffscreen) { return $e } } catch { }
    }
    return $first
}
# 同程序的其他頂層視窗（下拉清單 Popup、訊息框）
function Get-ProcessPopups($win) {
    $list = @()
    $procId = $win.Current.ProcessId
    foreach ($w in $AE::RootElement.FindAll($TS::Children, [System.Windows.Automation.Condition]::TrueCondition)) {
        try { if ($w.Current.ProcessId -eq $procId -and $w -ne $win) { $list += $w } } catch { }
    }
    return $list
}
# 某個元素是不是在表格（DataGrid / Table）裡面：往上最多找 8 層祖先
function Test-InsideGrid($e, $win) {
    $walker = [System.Windows.Automation.TreeWalker]::ControlViewWalker
    $node = $e
    for ($i = 0; $i -lt 8; $i++) {
        try { $node = $walker.GetParent($node) } catch { return $false }
        if ($null -eq $node -or $node -eq $win) { return $false }
        try { if ($node.Current.ControlType.ProgrammaticName -match 'DataGrid|Table') { return $true } } catch { }
    }
    return $false
}
# 列出目前下拉清單 Popup 裡的項目（ListItem / DataItem / MenuItem，含其內文字）
function Get-PopupItems($win, $anchor = $null) {
    $items = @()
    $roots = @(Get-ProcessPopups $win)
    $roots += $win
    $ar = $null; if ($anchor) { try { $ar = $anchor.Current.BoundingRectangle } catch { } }
    foreach ($r in $roots) {
        $inMain = ($r -eq $win)
        foreach ($e in $r.FindAll($TS::Descendants, [System.Windows.Automation.Condition]::TrueCondition)) {
            try {
                if ($e.Current.ControlType.ProgrammaticName -notmatch 'ListItem|DataItem|MenuItem') { continue }
                if ($inMain) {
                    # 主視窗內只收「在畫面上、位於輸入框下方附近」的項目，避免抓到表格列
                    if ($e.Current.IsOffscreen) { continue }
                    if ($ar) {
                        $b = $e.Current.BoundingRectangle
                        if ($b.Top -lt $ar.Bottom - 5 -or $b.Top -gt $ar.Bottom + 400 -or $b.Right -lt $ar.Left - 50 -or $b.Left -gt $ar.Right + 50) { continue }
                    }
                    # 表格（DataGrid / Table）裡的列不是下拉清單項目（例如 NPW MONITOR ITEM INFO 的 grid 剛好在 combo 下方）
                    if (Test-InsideGrid $e $win) { continue }
                }
                # 資料繫結的項目 Name 常是型別名稱（System.Data.DataRowView），實際文字在裡面的 Text 子元素
                $texts = @()
                foreach ($t in $e.FindAll($TS::Descendants, (New-Object System.Windows.Automation.PropertyCondition($AE::ControlTypeProperty, [System.Windows.Automation.ControlType]::Text)))) { try { $tn = [string]$t.Current.Name; if ($tn) { $texts += $tn } } catch { } }
                $n = [string]$e.Current.Name
                if ((-not $n -or $n -match '^System\.|DataRowView') -and $texts.Count -gt 0) { $n = ($texts -join ' | ') }
                $items += ,@($n, $e, $texts)
            } catch { }
        }
    }
    return ,$items
}
# 在下拉清單 Popup 找名稱相同的項目；清單可能慢慢載入，最多等 $waitMs
# 萬用字元比對：% 或 * 代表任意文字（和 SQL LIKE 一樣），不分大小寫
function Test-WildMatch([string]$text, [string]$pattern) {
    if ($null -eq $text) { return $false }
    $rx = '^' + (([regex]::Escape($pattern.Replace('%', '*'))) -replace '\\\*', '.*') + '$'
    return ($text.Trim() -match $rx)
}
function Find-PopupItem($win, [string]$name, [int]$waitMs = 2500, $anchor = $null, [bool]$dump = $false) {
    $until = (Get-Date).AddMilliseconds($waitMs)
    $seen = @()
    $wild = ($name -match '[*%]')
    while ($true) {
        $items = Get-PopupItems $win $anchor
        if ($wild) {
            # 萬用字元：收集所有符合的項目，取第一個（log 列出全部）
            $hits = @()
            foreach ($it in $items) {
                $ok = (Test-WildMatch $it[0] $name)
                if (-not $ok) { foreach ($tx in $it[2]) { if (Test-WildMatch $tx $name) { $ok = $true; break } } }
                if ($ok) { $hits += ,$it }
            }
            if ($hits.Count -gt 0) {
                $names = @($hits | ForEach-Object { if ($_[0] -and $_[0] -notmatch '^System\.') { $_[0] } elseif ($_[2].Count) { $_[2][0] } else { '?' } })
                Log ("  清單符合「$name」" + $hits.Count + " 個：" + ($names -join ' / ') + $(if ($hits.Count -gt 1) { '（取第一個）' } else { '' }))
                $script:LastPopupPick = $names[0]
                return $hits[0][1]
            }
            $seen = @($items | ForEach-Object { $_[0] })
            if ((Get-Date) -gt $until) { break }
            Start-Sleep -Milliseconds 300
            continue
        }
        foreach ($it in $items) { if ($it[0] -eq $name) { return $it[1] } }
        foreach ($it in $items) { if ($it[0].Trim() -eq $name.Trim()) { return $it[1] } }
        foreach ($it in $items) { foreach ($tx in $it[2]) { if ($tx.Trim() -eq $name.Trim()) { return $it[1] } } }
        # 多欄顯示（例如「TF1 | 說明」）時，第一欄相同也算
        foreach ($it in $items) { if ($it[2].Count -gt 0 -and $it[2][0].Trim() -eq $name.Trim()) { return $it[1] } }
        $seen = @($items | ForEach-Object { $_[0] })
        if ((Get-Date) -gt $until) { break }
        Start-Sleep -Milliseconds 300
    }
    # 主視窗內（非 Popup）的清單項目
    foreach ($e in $win.FindAll($TS::Descendants, (New-Object System.Windows.Automation.PropertyCondition($AE::NameProperty, $name)))) {
        try { if ($e.Current.ControlType.ProgrammaticName -match 'ListItem|DataItem|MenuItem' -and -not $e.Current.IsOffscreen) { return $e } } catch { }
    }
    # 診斷傾印很花時間（約 1 秒）又洗 log，只在呼叫端說要（最後一種方式也失敗）時才印
    if ($seen.Count -gt 0) { Log ('  清單項目（前 20 個）：' + (($seen | Select-Object -First 20) -join ' / ')) } else { Log '  沒有看到任何下拉清單項目'; if ($dump) { Dump-DropdownDebug $win } }
    return $null
}
# 第二頁的 EQPID / CHILD EQPID / MONITOR NAME 與 Query 區的 EQPID：從今天所有 log 看，「直接打字 + Tab」第一次從來沒成功過，
# 不管等多久（連試 20 次 90 秒也一樣）；但緊接著換個動作（點下拉鈕、或打字 + 方向鍵）就成功，通常 2-3 次、7-20 秒內。
# 也就是這幾格要「先把下拉清單打開，再打字」，iAUTO 才把打的字當成選到項目；清單沒開時打的字一離開焦點就被清掉。
# 下拉清單本身 UIA 看不到，不知道現在是開是關，所以兩種交替試：奇數次先點下拉鈕再打字（openTypeTab），偶數次不點鈕（typeTab，
# 以免剛好把已經開著的清單關掉）。每次都在 Tab 之後讀回驗證，留住就完成回 $true；超過上限回 $false（呼叫端再輪流試方向鍵方式）
function Wait-ComboAccepts($root, $el, [string]$field, [string]$value, [int]$maxSec) {
    $t0 = Get-Date; $n = 0
    while ($true) {
        Check-Timeout
        $n++
        $st = $(if ($n % 2 -eq 1) { 'openTypeTab' } else { 'typeTab' })
        try {
            if ($field) { try { $fresh = Find-Control $root $field; if ($fresh) { $el = $fresh } } catch { } }
            if (-not (Get-Center $el)) { Log "  $field 文字框不在畫面上，無法探測" 'Yellow'; return $false }
            if ($st -eq 'openTypeTab') { Open-ComboPopup $root $el }
            Click-At $el; Send-Keys('^a'); Start-Sleep -Milliseconds 80
            Send-Text $value; Start-Sleep -Milliseconds 700
            Send-Keys('{TAB}'); Start-Sleep -Milliseconds 900
            if ($field) { try { $fresh = Find-Control $root $field; if ($fresh) { $el = $fresh } } catch { } }
            $now = [string](Get-ElementValue $el)
            $sec = [int]((Get-Date) - $t0).TotalSeconds
            if ($now.Trim() -eq $value.Trim()) { Log "  方式 $st 成功（第 $n 次，$sec 秒）"; Save-FieldStrategy $field $st; return $true }
            if ($n -eq 1) { Log "  方式 $st 之後畫面值 '$now'，下拉可能沒開 / 清單還在載入，交替再試（最多 $maxSec 秒）…" }
            elseif ($now) { Log "  第 $n 次 $st（$sec 秒）畫面值 '$now'" 'Gray' }
            elseif ($n % 4 -eq 0) { Log "  第 $n 次還是沒留住（已 $sec 秒）…" 'Gray' }
        } catch { Log "  探測出錯：$($_.Exception.Message)" 'Yellow' }
        if (((Get-Date) - $t0).TotalSeconds -ge $maxSec) { Log "  等了 $maxSec 秒還是填不進去，改用方向鍵方式" 'Yellow'; return $false }
        Start-Sleep -Milliseconds 1000
    }
}
# 把可編輯下拉的清單打開：點同列右側的下拉鈕（PART_DropdownButton）；找不到鈕就在文字框按 Alt+Down
function Open-ComboPopup($root, $el) {
    $btn = $null
    try { $btn = Find-RowButton $root $el } catch { }
    if ($btn) { Click-At $btn; Start-Sleep -Milliseconds 400 }
    else { Click-At $el; Send-Keys('%{DOWN}'); Start-Sleep -Milliseconds 400 }
}
# 每個欄位各自記住成功的填法（第一頁 typeTab、第二頁 typeList…），存在網站共用的 strategy.json，重啟 / 換電腦都還在
$script:StrategyVersion = '2'
function Load-FieldStrategy {
    $script:FieldStrategy = @{}
    try {
        $raw = Get-SharedText 'strategy.json'
        if ($raw -and $raw.Trim()) {
            $obj = $raw | ConvertFrom-Json
            # _v：填法順序改過（typeTab 優先）時舊的記憶作廢重學，不然學到的還是慢的方式
            if ([string]$obj._v -ne $script:StrategyVersion) { Log '欄位填法記憶是舊版格式，重新學習' 'Gray' }
            else { foreach ($prop in $obj.PSObject.Properties) { if ($prop.Name -ne '_v' -and $prop.Value) { $script:FieldStrategy[[string]$prop.Name] = [string]$prop.Value } } }
        }
    } catch { Log "讀取 strategy.json 失敗（忽略）：$($_.Exception.Message)" 'Yellow'; $script:FieldStrategy = @{} }
}
function Save-FieldStrategy([string]$field, [string]$st) {
    if (-not $field -or -not $st) { return }
    if (-not $script:FieldStrategy) { $script:FieldStrategy = @{} }
    if ($script:FieldStrategy[$field] -eq $st) { return }
    $script:FieldStrategy[$field] = $st
    try {
        $o = New-Object PSObject
        $o | Add-Member -NotePropertyName '_v' -NotePropertyValue $script:StrategyVersion
        foreach ($k in ($script:FieldStrategy.Keys | Sort-Object)) { $o | Add-Member -NotePropertyName $k -NotePropertyValue $script:FieldStrategy[$k] }
        Set-SharedText 'strategy.json' ($o | ConvertTo-Json)
    } catch { Log ('寫入 strategy.json 失敗（忽略）：' + (Web-ErrorText $_)) 'Yellow' }
}
# 診斷：下拉鈕按下後把同程序的其他視窗、以及主視窗內所有 List / ListItem / Popup 類型的控制項印進 log
function Dump-DropdownDebug($win) {
    try {
        $n = 0
        foreach ($w in (Get-ProcessPopups $win)) {
            Log ("  [診斷] 同程序視窗：" + $w.Current.ControlType.ProgrammaticName + " name=" + $w.Current.Name + " class=" + $w.Current.ClassName)
            foreach ($e in $w.FindAll($TS::Descendants, [System.Windows.Automation.Condition]::TrueCondition)) {
                try { Log ("  [診斷]   " + $e.Current.ControlType.ProgrammaticName + " name=" + $e.Current.Name + " id=" + $e.Current.AutomationId + " class=" + $e.Current.ClassName); $n++ } catch { }
                if ($n -ge 40) { break }
            }
        }
        $n = 0
        foreach ($e in $win.FindAll($TS::Descendants, [System.Windows.Automation.Condition]::TrueCondition)) {
            try {
                $ct = $e.Current.ControlType.ProgrammaticName
                if ($ct -notmatch 'List|ListItem|DataItem|Tree|Custom' -or $e.Current.IsOffscreen) { continue }
                if ($ct -eq 'ControlType.Custom' -and $e.Current.ClassName -notmatch 'Popup|List|Drop|Complete|Combo') { continue }
                $b = $e.Current.BoundingRectangle
                Log ("  [診斷] 主視窗內 " + $ct + " name=" + $e.Current.Name + " id=" + $e.Current.AutomationId + " class=" + $e.Current.ClassName + " at " + [int]$b.Left + "," + [int]$b.Top + "," + [int]$b.Width + "," + [int]$b.Height)
                $n++; if ($n -ge 40) { break }
            } catch { }
        }
    } catch { }
}
# 與 $el 同一列、右側最近的按鈕（可編輯下拉的 PART_DropdownButton）
function Find-RowButton($root, $el) {
    $r = $el.Current.BoundingRectangle
    $best = $null; $bestDist = [double]::MaxValue
    foreach ($e in $root.FindAll($TS::Descendants, (New-Object System.Windows.Automation.PropertyCondition($AE::ControlTypeProperty, [System.Windows.Automation.ControlType]::Button)))) {
        try {
            if ($e.Current.IsOffscreen) { continue }
            $b = $e.Current.BoundingRectangle
            $sameRow = [Math]::Abs(($b.Top + $b.Height / 2) - ($r.Top + $r.Height / 2)) -lt [Math]::Max(18, $r.Height)
            if (-not $sameRow -or $b.Left -lt $r.Right - 6) { continue }
            $dist = $b.Left - $r.Right
            if ($dist -lt $bestDist -and $dist -lt 60) { $bestDist = $dist; $best = $e }
        } catch { }
    }
    return $best
}
function Get-ElementValue($el) {
    $p = $null
    try { if ($el.TryGetCurrentPattern([System.Windows.Automation.ValuePattern]::Pattern, [ref]$p)) { return [string]$p.Current.Value } } catch { }
    try {
        $sp = $null
        if ($el.TryGetCurrentPattern([System.Windows.Automation.SelectionPattern]::Pattern, [ref]$sp)) { $sel = $sp.Current.GetSelection(); if ($sel.Length -gt 0) { return [string]$sel[0].Current.Name } }
    } catch { }
    try { $child = $el.FindFirst($TS::Children, (New-Object System.Windows.Automation.PropertyCondition($AE::ControlTypeProperty, [System.Windows.Automation.ControlType]::Edit))); if ($child) { return Get-ElementValue $child } } catch { }
    return ''
}
function Find-ByNameRegex($root, [string]$rx, $type = $null) {
    foreach ($e in $root.FindAll($TS::Descendants, [System.Windows.Automation.Condition]::TrueCondition)) {
        try {
            if ($type -and $e.Current.ControlType.ProgrammaticName -ne $type) { continue }
            if ($e.Current.Name -match $rx) { return $e }
        } catch { }
    }
    return $null
}
# 標籤旁邊的輸入控制項：$dir = 'right'（同一列、標籤右側最近）或 'below'（標籤正下方最近）
# 只找畫面上看得到的（IsOffscreen = false），所以第一頁被第二頁蓋住時不會誤抓到第一頁同名欄位。
function Find-LabelRel($root, [string]$label, [string]$dir = 'right') {
    # 同名標籤可能不只一個（表格欄位標題也叫 EQPID），逐一試到旁邊真的有輸入框為止
    foreach ($e in $root.FindAll($TS::Descendants, [System.Windows.Automation.Condition]::TrueCondition)) {
        try {
            if ($e.Current.IsOffscreen) { continue }
            $n = $e.Current.Name
            if ($n -eq $label -or $n -eq ($label.TrimEnd(':')) -or $n -eq ($label + ':') -or $n -eq ($label.TrimEnd(':') + ' :')) {
                $ct = $e.Current.ControlType.ProgrammaticName
                if ($ct -match 'Text|Label|Edit|Group|Pane') {
                    $found = Find-InputNearLabel $root $e $dir
                    if ($found) { return $found }
                }
            }
        } catch { }
    }
    return $null
}
function Find-InputNearLabel($root, $lbl, [string]$dir) {
    $r = $lbl.Current.BoundingRectangle
    $best = $null; $bestDist = [double]::MaxValue
    foreach ($e in $root.FindAll($TS::Descendants, [System.Windows.Automation.Condition]::TrueCondition)) {
        try {
            if ($e -eq $lbl) { continue }
            $ct = $e.Current.ControlType.ProgrammaticName
            if ($ct -notmatch 'Edit|ComboBox|Document|Custom|Pane|DataGrid|CheckBox|Spinner|Button') { continue }
            if ($e.Current.IsOffscreen) { continue }
            $b = $e.Current.BoundingRectangle
            if ($b.Width -le 0) { continue }
            if ($dir -eq 'below') {
                $overlap = ($b.Right -gt $r.Left) -and ($b.Left -lt $r.Right + 40)
                if (-not $overlap -or $b.Top -lt $r.Bottom - 4) { continue }
                $dist = $b.Top - $r.Bottom
                if ($dist -gt 60) { continue }
            } else {
                $sameRow = [Math]::Abs(($b.Top + $b.Height / 2) - ($r.Top + $r.Height / 2)) -lt [Math]::Max(18, $r.Height)
                if (-not $sameRow -or $b.Left -lt $r.Right - 4) { continue }
                $dist = $b.Left - $r.Right
            }
            if ($dist -lt $bestDist) { $bestDist = $dist; $best = $e }
        } catch { }
    }
    return $best
}
function Find-LabelNext($root, [string]$label) { return Find-LabelRel $root $label 'right' }
# 控制項定義可帶 scope="<容器 AutomationId>"：先找到容器，再在容器內找（避免同名標籤互相干擾）
function Resolve-Scope($root, $def) {
    if ($def -and $def.scope) { $c = Find-ById $root $def.scope; if ($c) { return $c } }
    return $root
}
function Get-ControlDef([string]$field) {
    foreach ($c in $App.controls.control) { if ($c.field -eq $field) { return $c } }
    return $null
}
function Find-ByMethod($root, [string]$by, [string]$value) {
    if (-not $value) { return $null }
    switch ($by) {
        'automationId' { return Find-ById $root $value }
        'name'         { return Find-ByName $root $value }
        'labelNext'    { return Find-LabelRel $root $value 'right' }
        'labelBelow'   { return Find-LabelRel $root $value 'below' }
        default        { return $null }
    }
}
function Find-Control($root, [string]$field) {
    $def = Get-ControlDef $field
    if (-not $def) { throw "設定檔沒有欄位 $field 的控制項定義" }
    if ($def.by -eq 'radio') { return $null }
    $r = Resolve-Scope $root $def
    $el = Find-ByMethod $r $def.by $def.value
    # 備用找法（by2 / value2）：主要找法找不到時使用，例如延測頁的 AutomationId 不同時改用標籤
    if (-not $el -and $def.by2) { $el = Find-ByMethod $r $def.by2 $def.value2 }
    return $el
}
# 依設定的 type 把值填進控制項（空值一律略過）；$F 為欄位值表
function Set-FieldValue($scope, [string]$fld, [string]$v) {
    if ($null -eq $v -or $v -eq '') { return }
    Check-Cancel
    $def = Get-ControlDef $fld
    if (-not $def) { Log "設定檔沒有欄位 $fld，略過（值 $v）" 'Yellow'; return }
    if ($def.by -eq 'radio' -or $def.type -eq 'radio') { Log "選取 $fld = $v"; if (-not $DryRun) { Select-Radio $scope $v }; return }
    $el = Find-Control $scope $fld
    if (-not $el) { Log "找不到欄位 $fld 的控制項（值 $v）" 'Yellow'; return }
    Log "設定 $fld = $v"
    if ($DryRun) { Log ("  [DryRun] 找到控制項 " + $el.Current.ControlType.ProgrammaticName + " id=" + $el.Current.AutomationId + "，目前值=" + (Get-ElementValue $el)); return }
    # {clear} = 把欄位清成空白（例如第二頁的 Extra Grace Period：測項帶出來的值不在下拉清單裡，CONFIRM 會被擋，刪掉留白就能過）：
    # 滑鼠點欄位 → Ctrl+A → Delete → Tab；讀回還有字才退回 SetValue('')
    if ($v -eq '{clear}') {
        $old = [string](Get-ElementValue $el)
        if (-not $old.Trim()) { Log '  本來就是空白'; return }
        Click-At $el; Start-Sleep -Milliseconds 150
        Send-Keys('^a'); Start-Sleep -Milliseconds 80
        Send-Keys('{DEL}'); Start-Sleep -Milliseconds 150
        Send-Keys('{TAB}'); Start-Sleep -Milliseconds 400
        try { $fresh = Find-Control $scope $fld; if ($fresh) { $el = $fresh } } catch { }
        $now = [string](Get-ElementValue $el)
        if ($now.Trim()) {
            Log "  Delete 之後畫面值還是「$now」，改用 SetValue 清空再 Tab 離開" 'Yellow'
            $p = $null
            try { if ($el.TryGetCurrentPattern([System.Windows.Automation.ValuePattern]::Pattern, [ref]$p) -and -not $p.Current.IsReadOnly) { $p.SetValue(''); Start-Sleep -Milliseconds 120 } } catch { }
            Focus-Element $el
            Send-Keys('{TAB}'); Start-Sleep -Milliseconds 300
            $now = [string](Get-ElementValue $el)
        }
        if ($now.Trim()) { Log "  畫面值 = $now（沒有清掉，請確認）" 'Yellow' } else { Log "  原本「$old」→ 已清成空白" }
        return
    }
    # 值的特殊寫法：{after:文字}尾巴 = 讀畫面目前的文字，在「文字」後面插入「尾巴」（例如 NEW MONITOR NAME 在測項名稱後加 chamber）
    #               {append}尾巴    = 在畫面目前的文字最後面加「尾巴」
    if ($v -match '^\{after:(.*?)\}(.*)$') {
        $anchor = $Matches[1]; $tail = $Matches[2]
        $cur = [string](Get-ElementValue $el)
        $idx = $cur.IndexOf($anchor)
        if ($anchor -and $idx -ge 0) { $v = $cur.Substring(0, $idx + $anchor.Length) + $tail + $cur.Substring($idx + $anchor.Length) }
        elseif ($cur.IndexOf('_NPWNC') -ge 0) {
            # anchor 對不上（例如規則裡還是萬用字元）：iAUTO 預設文字是「測項_NPWNC工號」，尾巴插在 _NPWNC 前面才符合格式（加在最後面會被判「New Monitor Name 格式錯誤」）
            $i2 = $cur.IndexOf('_NPWNC'); Log "  畫面文字「$cur」裡找不到「$anchor」，改插在 _NPWNC 前面" 'Yellow'; $v = $cur.Substring(0, $i2) + $tail + $cur.Substring($i2)
        }
        else { Log "  畫面文字「$cur」裡找不到「$anchor」，改成加在最後面" 'Yellow'; $v = $cur + $tail }
        Log "  目前「$cur」→「$v」"
    } elseif ($v -match '^\{append\}(.*)$') {
        $cur = [string](Get-ElementValue $el); $v = $cur + $Matches[1]; Log "  目前「$cur」→「$v」"
    }
    if (-not $script:ResolvedValues) { $script:ResolvedValues = @{} }
    $script:ResolvedValues[$fld] = $v   # 展開後的實際文字，CONFIRM 前再驗一次用
    switch ($def.type) {
        'combo'  { Set-ComboValue $el $v $scope $fld }
        'date'   { Set-DateValue $el $v }
        'time'   { Set-TimeValue $el $v }
        'check'  { Set-CheckValue $el $v }
        'button' { if ($v -match '^(Y|1|true|yes)$') { Invoke-Element $el; Start-Sleep -Milliseconds 400 }; return }
        default  { Set-EditValue $el $v }
    }
    $now = Get-ElementValue $el
    $same = $false
    if ($def.type -eq 'date') { try { $same = ([DateTime]::Parse($now)).Date -eq ([DateTime]::ParseExact($v, 'yyyy-MM-dd', $null)).Date } catch { } }
    if ($now -and ($same -or $now -eq $v -or $now -match [regex]::Escape($v) -or $v -match [regex]::Escape($now))) { Log "  畫面值 = $now" }
    elseif ($now) { Log "  畫面值 = $now（與設定值不同，請確認）" 'Yellow' }
}
# 控制項中心點；不在畫面上（空矩形 / NaN / 無限大）就回 $null，避免轉 int 時炸掉
function Get-Center($el) {
    try {
        $b = $el.Current.BoundingRectangle
        if ($b.IsEmpty -or [double]::IsNaN($b.Left) -or [double]::IsNaN($b.Top) -or [double]::IsInfinity($b.Width) -or [double]::IsInfinity($b.Height) -or $b.Width -le 0 -or $b.Height -le 0) { return $null }
        return New-Object System.Drawing.Point([int]($b.Left + $b.Width / 2), [int]($b.Top + $b.Height / 2))
    } catch { return $null }
}
function Invoke-Element($el) {
    $p = $null
    if ($el.TryGetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern, [ref]$p)) { $p.Invoke(); return }
    if ($el.TryGetCurrentPattern([System.Windows.Automation.SelectionItemPattern]::Pattern, [ref]$p)) { $p.Select(); return }
    # 退而求其次：點擊中心點
    $pt = Get-Center $el
    if (-not $pt) { throw '控制項不在畫面上，無法點擊' }
    Click-Point $pt $el
}
Add-Type @"
using System;
using System.Runtime.InteropServices;
public static class NpwMouse {
    [DllImport("user32.dll")] public static extern void mouse_event(uint dwFlags, uint dx, uint dy, uint dwData, UIntPtr dwExtraInfo);
    public static void Click() { mouse_event(0x0002, 0, 0, 0, UIntPtr.Zero); mouse_event(0x0004, 0, 0, 0, UIntPtr.Zero); }
    public static void DoubleClick() { Click(); System.Threading.Thread.Sleep(90); Click(); }
}
"@
function Click-Mouse { [NpwMouse]::Click(); Note-Synthetic; Start-Sleep -Milliseconds 150 }
# ---------- 背景模式：PostMessage 視窗訊息（不動游標、不需要 iAUTO 在最前面） ----------
Add-Type @"
using System;
using System.Runtime.InteropServices;
public static class NpwBg {
    [StructLayout(LayoutKind.Sequential)] public struct POINT { public int X; public int Y; }
    [StructLayout(LayoutKind.Sequential)] public struct RECT { public int Left; public int Top; public int Right; public int Bottom; }
    [DllImport("user32.dll")] public static extern bool PostMessage(IntPtr hWnd, uint msg, IntPtr wParam, IntPtr lParam);
    [DllImport("user32.dll")] public static extern bool ScreenToClient(IntPtr hWnd, ref POINT pt);
    [DllImport("user32.dll")] public static extern IntPtr RealChildWindowFromPoint(IntPtr hwndParent, POINT pt);
    [DllImport("user32.dll")] public static extern uint MapVirtualKey(uint uCode, uint uMapType);
    [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr hWnd, IntPtr hdc, uint flags);
    [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr hWnd, out RECT rc);
    // 從頂層視窗往下找螢幕座標所在的最深子視窗（別的程式蓋在上面也沒關係）
    public static IntPtr ChildAt(IntPtr top, int sx, int sy) {
        IntPtr h = top;
        for (int i = 0; i < 20; i++) {
            POINT p; p.X = sx; p.Y = sy; ScreenToClient(h, ref p);
            IntPtr c = RealChildWindowFromPoint(h, p);
            if (c == IntPtr.Zero || c == h) break;
            h = c;
        }
        return h;
    }
    public static IntPtr PostClick(IntPtr top, int sx, int sy, bool dbl) {
        IntPtr h = ChildAt(top, sx, sy);
        POINT p; p.X = sx; p.Y = sy; ScreenToClient(h, ref p);
        IntPtr lp = (IntPtr)((p.Y << 16) | (p.X & 0xFFFF));
        PostMessage(h, 0x200, IntPtr.Zero, lp);
        PostMessage(h, 0x201, (IntPtr)1, lp); PostMessage(h, 0x202, IntPtr.Zero, lp);
        if (dbl) { System.Threading.Thread.Sleep(80); PostMessage(h, 0x203, (IntPtr)1, lp); PostMessage(h, 0x202, IntPtr.Zero, lp); }
        return h;
    }
    // 功能鍵：WM_KEYDOWN / WM_KEYUP（alt = WM_SYSKEYDOWN）。文字一律只送 WM_CHAR：WPF 的訊息迴圈會對 KEYDOWN 再做 TranslateMessage，多送會打兩次
    public static void PostKey(IntPtr h, int vk, bool alt) {
        long sc = (long)MapVirtualKey((uint)vk, 0);
        long down = 1L | (sc << 16); if (alt) down |= (1L << 29);
        long up = down | (1L << 30) | (1L << 31);
        PostMessage(h, alt ? 0x104u : 0x100u, (IntPtr)vk, (IntPtr)down);
        PostMessage(h, alt ? 0x105u : 0x101u, (IntPtr)vk, (IntPtr)up);
    }
    public static void PostChar(IntPtr h, char ch) { PostMessage(h, 0x102, (IntPtr)((int)ch), (IntPtr)1); }
}
"@
$script:BgFocus = $null      # 背景模式最後聚焦 / 點過的控制項（^a 清空、鍵盤要送到哪個視窗用）
# 元素所屬的頂層視窗 hwnd（主視窗 / 訊息框 / 下拉 Popup）；拿不到就回主視窗
function Get-TopHwndOf($el) {
    try {
        $walker = [System.Windows.Automation.TreeWalker]::ControlViewWalker
        $node = $el
        for ($i = 0; $i -lt 30 -and $node; $i++) {
            $h = [IntPtr]$node.Current.NativeWindowHandle
            $parent = $walker.GetParent($node)
            if ($null -eq $parent -or $parent -eq $AE::RootElement) { if ($h -ne [IntPtr]::Zero) { return $h }; break }
            $node = $parent
        }
    } catch { }
    return (Get-MainHwnd)
}
function Get-MainHwnd {
    $w = $script:MainWin; if (-not $w) { $w = Find-MainWindow; $script:MainWin = $w }
    if ($w) { return [IntPtr]$w.Current.NativeWindowHandle }
    return [IntPtr]::Zero
}
# 螢幕座標所在的頂層視窗：先看同程序的其他視窗（訊息框、Popup 在主視窗上面），再退回主視窗
function Get-TopHwndAt($pt, $el = $null) {
    if ($el) { return (Get-TopHwndOf $el) }
    $w = $script:MainWin; if (-not $w) { $w = Find-MainWindow }
    if ($w) {
        foreach ($p in (Get-ProcessPopups $w)) {
            try { $b = $p.Current.BoundingRectangle; if ($b.Width -gt 0 -and $pt.X -ge $b.Left -and $pt.X -le $b.Right -and $pt.Y -ge $b.Top -and $pt.Y -le $b.Bottom) { $h = [IntPtr]$p.Current.NativeWindowHandle; if ($h -ne [IntPtr]::Zero) { return $h } } } catch { }
        }
    }
    return (Get-MainHwnd)
}
function Get-BgKeyHwnd { if ($script:BgFocus) { return (Get-TopHwndOf $script:BgFocus) }; return (Get-MainHwnd) }
# 背景模式的 Ctrl+A：組合鍵用 PostMessage 送不進 WPF（它看真實鍵盤狀態），改用 ValuePattern 把最後聚焦的文字框清空
function Clear-BgFocused {
    $el = $script:BgFocus
    if (-not $el) { try { $el = [System.Windows.Automation.AutomationElement]::FocusedElement } catch { } }
    if (-not $el) { Log '  [背景] 不知道目前聚焦的欄位，無法清空' 'Yellow'; return }
    $vp = $null
    try { if ($el.TryGetCurrentPattern([System.Windows.Automation.ValuePattern]::Pattern, [ref]$vp) -and -not $vp.Current.IsReadOnly) { $vp.SetValue(''); Start-Sleep -Milliseconds 120; return } } catch { }
    # 沒有 ValuePattern：Home + Shift 選不到，退而求其次 End 再退格 60 次
    $h = Get-BgKeyHwnd
    [NpwBg]::PostKey($h, 0x23, $false); for ($i = 0; $i -lt 60; $i++) { [NpwBg]::PostKey($h, 0x08, $false) }; Start-Sleep -Milliseconds 150
}
$script:BgVk = @{ TAB = 0x09; ENTER = 0x0D; RETURN = 0x0D; ESC = 0x1B; ESCAPE = 0x1B; BS = 0x08; BACKSPACE = 0x08; DEL = 0x2E; DELETE = 0x2E; HOME = 0x24; END = 0x23; UP = 0x26; DOWN = 0x28; LEFT = 0x25; RIGHT = 0x27; PGUP = 0x21; PGDN = 0x22; INS = 0x2D; INSERT = 0x2D; SPACE = 0x20 }
for ($fi = 1; $fi -le 12; $fi++) { $script:BgVk["F$fi"] = 0x6F + $fi }
# 把 SendKeys 語法（{TAB} {ENTER} ^a %{DOWN} 一般文字）翻成 PostMessage：功能鍵送 KEYDOWN/UP、文字送 WM_CHAR、^a 清空、Alt 當 SYSKEY、其他修飾鍵忽略
function Post-SendKeys([string]$keys) {
    $h = Get-BgKeyHwnd
    $i = 0; $alt = $false; $ctrl = $false; $shift = $false
    while ($i -lt $keys.Length) {
        $c = $keys[$i]
        if ($c -eq '^') { $ctrl = $true; $i++; continue }
        if ($c -eq '%') { $alt = $true; $i++; continue }
        if ($c -eq '+') { $shift = $true; $i++; continue }
        $tok = ''
        if ($c -eq '{') {
            $j = $keys.IndexOf('}', $i + 1)
            if ($j -eq $i + 1 -and $keys.Length -gt $j + 1 -and $keys[$j + 1] -eq '}') { $j = $j + 1 }   # {}} = 右大括號本身
            if ($j -lt 0) { $tok = [string]$c; $i++ } else { $tok = $keys.Substring($i + 1, $j - $i - 1); $i = $j + 1 }
        } else { $tok = [string]$c; $i++ }
        $up = $tok.ToUpper()
        if ($ctrl -and $up -eq 'A') { Clear-BgFocused }
        elseif ($up -eq 'CAPSLOCK') { }
        elseif ($script:BgVk.ContainsKey($up)) { [NpwBg]::PostKey($h, [int]$script:BgVk[$up], $alt) }
        elseif ($tok.Length -eq 1) {
            if ($ctrl) { Log "  [背景] 不支援 Ctrl+$tok，略過" 'Yellow' }
            else { $ch = $tok[0]; if ($shift) { $ch = [char]::ToUpper($ch) }; [NpwBg]::PostChar($h, $ch) }
        }
        else { Log "  [背景] 不認得的按鍵 {$tok}，略過" 'Yellow' }
        $alt = $false; $ctrl = $false; $shift = $false
        Start-Sleep -Milliseconds 25
    }
}
function Post-Chars([string]$text) { $h = Get-BgKeyHwnd; foreach ($ch in $text.ToCharArray()) { [NpwBg]::PostChar($h, $ch); Start-Sleep -Milliseconds 20 } }
function DoubleClick-Point($pt, $el = $null) {
    if ($Background) { $h = Get-TopHwndAt $pt $el; [NpwBg]::PostClick($h, [int]$pt.X, [int]$pt.Y, $true) | Out-Null; Start-Sleep -Milliseconds 300; return }
    Wait-UserIdle
    [System.Windows.Forms.Cursor]::Position = $pt
    [NpwMouse]::DoubleClick(); Note-Synthetic; Start-Sleep -Milliseconds 300
}
# ---------- 使用者閒置偵測：使用者正在動滑鼠 / 鍵盤時先等他停下，避免點歪或打到別的視窗 ----------
Add-Type @"
using System;
using System.Runtime.InteropServices;
public static class NpwIdle {
    [StructLayout(LayoutKind.Sequential)] public struct LASTINPUTINFO { public uint cbSize; public uint dwTime; }
    [DllImport("user32.dll")] static extern bool GetLastInputInfo(ref LASTINPUTINFO plii);
    public static long LastInputTick() { var li = new LASTINPUTINFO(); li.cbSize = (uint)Marshal.SizeOf(li); if (!GetLastInputInfo(ref li)) return 0; return li.dwTime; }
    public static long Now() { return Environment.TickCount & 0x7FFFFFFF; }
}
"@
$script:SynthTick = 0
function Note-Synthetic { $script:SynthTick = [NpwIdle]::Now() }
# 回傳使用者（非本工具）最後一次輸入到現在的毫秒數；本工具自己送的滑鼠 / 鍵盤不算
function Get-UserIdleMs {
    $last = [NpwIdle]::LastInputTick(); $now = [NpwIdle]::Now()
    if ($last -le 0) { return 999999 }
    if ([Math]::Abs($last - $script:SynthTick) -le 500) { return 999999 }
    return [Math]::Max(0, $now - $last)
}
function Wait-UserIdle([int]$needMs = 700, [int]$maxWaitSec = 20) {
    if ($Background) { return }   # 背景模式不碰真實滑鼠鍵盤，使用者可以一直用電腦
    $start = Get-Date; $warned = $false
    while ((Get-UserIdleMs) -lt $needMs) {
        if (-not $warned) { Log '  偵測到使用者正在操作滑鼠 / 鍵盤，先暫停等待停下…' 'Yellow'; $warned = $true }
        if (((Get-Date) - $start).TotalSeconds -ge $maxWaitSec) { Log '  等太久，繼續執行' 'Yellow'; break }
        Check-Cancel
        Start-Sleep -Milliseconds 200
    }
}
# 把滑鼠移到座標並點一下（點之前先確認使用者沒在動）
function Click-Point($pt, $el = $null) {
    if ($Background) {
        if ($el) { $script:BgFocus = $el }
        $h = Get-TopHwndAt $pt $el
        [NpwBg]::PostClick($h, [int]$pt.X, [int]$pt.Y, $false) | Out-Null
        Start-Sleep -Milliseconds 150
        return
    }
    Wait-UserIdle
    [System.Windows.Forms.Cursor]::Position = $pt
    Click-Mouse
}
# 送鍵盤（送之前先確認使用者沒在打字；送完記下時間，避免把自己的輸入當成使用者）
function Send-Keys([string]$keys) {
    if ($Background) { Post-SendKeys $keys; return }
    Wait-UserIdle
    [System.Windows.Forms.SendKeys]::SendWait($keys)
    Note-Synthetic
}
# 真正的滑鼠點擊（有些自訂控制項只認滑鼠事件，不認 InvokePattern）
function Click-At($el) {
    $pt = Get-Center $el
    if (-not $pt) { throw '控制項不在畫面上，無法點擊' }
    Click-Point $pt $el
}
function Focus-Element($el) {
    $ok = $false
    try { $el.SetFocus(); $ok = $true } catch { }
    if ($Background) { $script:BgFocus = $el }
    if (-not $ok) {
        $pt = Get-Center $el
        if ($pt) { Click-Point $pt $el } else { Log '  無法聚焦：控制項不在畫面上' 'Yellow' }
    }
    Start-Sleep -Milliseconds 120
}
function Send-Text([string]$text) {
    if ($Background) { Post-Chars $text; Start-Sleep -Milliseconds 120; return }
    # SendKeys 特殊字元跳脫
    $t = $text -replace '([+^%~(){}\[\]])', '{$1}'
    Send-Keys($t)
    Start-Sleep -Milliseconds 120
}
function Set-EditValue($el, [string]$value) {
    # 用 ValuePattern 寫進去畫面會顯示新值（讀回也對），但 iAUTO 在 CONFIRM 時用的還是舊值：
    # NEW MONITOR NAME 畫面有 A、CONFIRM 後沒有 A；SetValue 之後再聚焦 + Tab 離開也一樣。
    # iAUTO 只認真正的鍵盤輸入事件，所以一律用真的滑鼠點欄位、Ctrl+A、打字、Tab；讀回不對才退回 SetValue
    Click-At $el; Start-Sleep -Milliseconds 150
    Send-Keys('^a'); Start-Sleep -Milliseconds 80
    Send-Text $value
    Send-Keys('{TAB}'); Start-Sleep -Milliseconds 300
    # iAUTO 忙的時候按鍵會慢慢才進欄位：太早讀回會只看到前幾個字（例如「_DA」），這時改用 SetValue 的話，
    # 還沒處理完的按鍵之後會插進新值裡（「Y__DAILY_」）。所以先等畫面值對了、或停止變化 1 秒以上，最多等 4 秒
    $now = [string](Get-ElementValue $el); $same = 0
    for ($w = 0; $w -lt 20 -and $now.Trim() -ne $value.Trim() -and $same -lt 5; $w++) {
        Start-Sleep -Milliseconds 200
        $n2 = [string](Get-ElementValue $el)
        if ($n2 -eq $now) { $same++ } else { $same = 0; $now = $n2 }
    }
    if ($now.Trim() -eq $value.Trim()) { return }
    Log "  鍵盤輸入後畫面值是「$now」，改用 SetValue 寫入再 Tab 離開" 'Yellow'
    $p = $null
    if ($el.TryGetCurrentPattern([System.Windows.Automation.ValuePattern]::Pattern, [ref]$p) -and -not $p.Current.IsReadOnly) {
        try { $p.SetValue($value); Start-Sleep -Milliseconds 120 } catch { }
    }
    Focus-Element $el
    Send-Keys('{TAB}'); Start-Sleep -Milliseconds 300
}
# 關掉打開的下拉清單：不用 ESC（第二頁是對話框，ESC 會把整頁關掉）。先再點一次下拉鈕，不行就用程式收合
function Close-Popup($root, $el, $btn) {
    $open = { param($w) (@(Get-ProcessPopups $w)).Count -gt 0 }
    if (-not (& $open $root)) { return }
    if ($btn) { try { Click-At $btn; Start-Sleep -Milliseconds 300 } catch { } }
    if (-not (& $open $root)) { return }
    $walker = [System.Windows.Automation.TreeWalker]::ControlViewWalker
    $node = $el
    for ($i = 0; $i -lt 4 -and $node; $i++) {
        $ec = $null
        try { if ($node.TryGetCurrentPattern([System.Windows.Automation.ExpandCollapsePattern]::Pattern, [ref]$ec)) { $ec.Collapse(); Start-Sleep -Milliseconds 300; break } } catch { }
        try { $node = $walker.GetParent($node) } catch { $node = $null }
    }
    if (& $open $root) { Log '  下拉清單沒關起來（不送 ESC，避免關掉整頁）' 'Yellow' }
}
function Set-ComboValue($el, [string]$value, $root = $null, [string]$field = '') {
    if (-not $value) { return }
    if (-not $root) { $root = $script:MainWin }
    $ct = $el.Current.ControlType.ProgrammaticName
    # 可編輯下拉（iAUTO 的 ADHOC TYPE / AREA / EQPTYPE 只露出 PART_EditableTextBox + PART_DropdownButton）：
    # 先按右邊的下拉鈕從清單點選；清單裡沒有就直接打字 + Tab
    if ($ct -eq 'ControlType.Edit') {
        # 幾種方式輪流試，每種都在焦點離開（Tab）後讀回驗證；成功的方式記住，下次優先用。最便宜的 typeTab（約 3 秒）放最前面
        $strategies = @('typeTab', 'openTypeTab', 'typeList', 'list', 'typeDownTab', 'typeDownEnter', 'value')
        # 優先順序：這次指定的一次性方式（$script:ForceStrategy，例如驗證沒留住要改用 list）> 這個欄位上次成功的方式 > 預設順序
        $pref = ''
        if ($script:ForceStrategy) { $pref = $script:ForceStrategy; $script:ForceStrategy = '' }
        elseif ($field -and $script:FieldStrategy -and $script:FieldStrategy[$field]) { $pref = [string]$script:FieldStrategy[$field] }
        # 值含萬用字元（% / *）：只能從清單挑，不能用打字
        $wild = ($value -match '[*%]')
        # 設定檔 probe="Y" 的欄位（第二頁 EQPID / CHILD EQPID / MONITOR NAME、Query 區 EQPID）：要先開下拉清單再打字才會留住，
        # 但清單 UIA 看不到、不知道開著沒，所以 Wait-ComboAccepts 用「點鈕再打字」和「直接打字」交替試，Tab 之後留住就完成
        $def0 = $null; if ($field) { $def0 = Get-ControlDef $field }
        if (-not $wild -and $def0 -and [string]$def0.probe -match '^(Y|1|true)$') {
            $maxSec = 45; try { if ($App.subForm.probeSeconds) { $maxSec = [int]$App.subForm.probeSeconds } } catch { }
            if (Wait-ComboAccepts $root $el $field $value $maxSec) { return }
            # 探測已經把打字 + Tab 的兩種變化試過很多次（typeList 在清單看不到時也等於打字 + Tab），輪流時不再重試，
            # 直接用打字 + 方向鍵選項目的方式（值打錯時會選到別的項目，讀回驗證擋得住）
            $strategies = @('typeDownEnter', 'typeDownTab', 'list', 'value')
            if ($pref -and $strategies -notcontains $pref) { $pref = '' }
        }
        if ($pref) { $strategies = @($pref) + @($strategies | Where-Object { $_ -ne $pref }) }
        if ($wild) { $strategies = @('list') }
        $last = $strategies[$strategies.Count - 1]
        foreach ($st in $strategies) {
            $dump = ($st -eq $last)   # 最後一種也失敗才印診斷
            try {
                # 下拉開合後原本的元素可能失效（座標變空），每種方式前重新找一次
                if ($field) { try { $fresh = Find-Control $root $field; if ($fresh) { $el = $fresh } } catch { } }
                if (-not (Get-Center $el)) { Log "  方式 $st：文字框不在畫面上，略過" 'Yellow'; continue }
                # 注意：PowerShell 的 continue 在 switch 內只會跳出 switch，所以用 $skip 旗標
                $skip = $false
                switch ($st) {
                    'list' {
                        $btn = Find-RowButton $root $el
                        if (-not $btn) { Log '  沒有下拉鈕，略過 list 方式'; $skip = $true; break }
                        Click-At $btn; Start-Sleep -Milliseconds 700
                        $item = Find-PopupItem $root $value 2500 $el $dump
                        if (-not $item) { Close-Popup $root $el $btn; $skip = $true; break }
                        $pt = Get-Center $item
                        if ($pt) { Click-Point $pt $item } else { Invoke-Element $item }
                        Start-Sleep -Milliseconds 400
                    }
                    'typeList' {
                        # 長清單（例如 MONITOR NAME）：先在文字框打字讓清單過濾，再從清單挑
                        Click-At $el; Send-Keys('^a'); Start-Sleep -Milliseconds 80
                        Send-Text $value; Start-Sleep -Milliseconds 900
                        $item = Find-PopupItem $root $value 2000 $el $dump
                        if ($item) { $pt = Get-Center $item; if ($pt) { Click-Point $pt $item } else { Invoke-Element $item }; Start-Sleep -Milliseconds 400 }
                        else { Log '  打字後清單裡沒有這個項目，直接 Tab 試試'; $btn = Find-RowButton $root $el; Close-Popup $root $el $btn }
                    }
                    'typeTab' {
                        Click-At $el; Send-Keys('^a'); Start-Sleep -Milliseconds 80
                        Send-Text $value; Start-Sleep -Milliseconds 700
                    }
                    'openTypeTab' {
                        # 先點下拉鈕把清單打開再打字（第二頁 / Query 區的 EQPID、MONITOR NAME 要這樣打的字才會留住）
                        Open-ComboPopup $root $el
                        Click-At $el; Send-Keys('^a'); Start-Sleep -Milliseconds 80
                        Send-Text $value; Start-Sleep -Milliseconds 700
                    }
                    'typeDownTab' {
                        Click-At $el; Send-Keys('^a'); Start-Sleep -Milliseconds 80
                        Send-Text $value; Start-Sleep -Milliseconds 700
                        Send-Keys('{DOWN}'); Start-Sleep -Milliseconds 300
                    }
                    'typeDownEnter' {
                        Click-At $el; Send-Keys('^a'); Start-Sleep -Milliseconds 80
                        Send-Text $value; Start-Sleep -Milliseconds 700
                        Send-Keys('{DOWN}'); Start-Sleep -Milliseconds 300
                        Send-Keys('{ENTER}'); Start-Sleep -Milliseconds 300
                    }
                    'value' {
                        $p = $null
                        if ($el.TryGetCurrentPattern([System.Windows.Automation.ValuePattern]::Pattern, [ref]$p) -and -not $p.Current.IsReadOnly) { $p.SetValue($value); Start-Sleep -Milliseconds 300 } else { $skip = $true }
                    }
                }
                if ($skip) { continue }
                # 焦點離開，讓控制項做它的驗證 / 選取，再讀回
                Send-Keys('{TAB}'); Start-Sleep -Milliseconds 900
                if ($field) { try { $fresh = Find-Control $root $field; if ($fresh) { $el = $fresh } } catch { } }
                $now = [string](Get-ElementValue $el)
                if ($now.Trim() -eq $value.Trim() -or ($wild -and (Test-WildMatch $now $value))) { Log "  方式 $st 成功"; if (-not $wild -and $field) { Save-FieldStrategy $field $st }; return }
                Log "  方式 $st 之後畫面值 = '$now'" 'Yellow'
            } catch { Log "  方式 $st 失敗：$($_.Exception.Message)" 'Yellow' }
        }
        if ($wild) { throw "下拉清單裡沒有符合「$value」的項目" }
        throw "欄位無法設定為「$value」（所有方式都試過）"
    }
    $ec = $null
    if ($el.TryGetCurrentPattern([System.Windows.Automation.ExpandCollapsePattern]::Pattern, [ref]$ec)) {
        $ec.Expand(); Start-Sleep -Milliseconds 400
        $item = Find-ByName $el $value
        if (-not $item) { $item = Find-PopupItem $root $value }
        if ($item) { Invoke-Element $item; Start-Sleep -Milliseconds 200; try { $ec.Collapse() } catch { }; Log "  從下拉清單選取 $value"; return }
        try { $ec.Collapse() } catch { }
        Log "  下拉清單沒有「$value」" 'Yellow'
    }
    $p = $null
    if ($el.TryGetCurrentPattern([System.Windows.Automation.ValuePattern]::Pattern, [ref]$p) -and -not $p.Current.IsReadOnly) {
        try { $p.SetValue($value); Start-Sleep -Milliseconds 200; if ($p.Current.Value -eq $value) { return } } catch { }
    }
    # 用鍵盤：聚焦後輸入文字 + Enter
    Focus-Element $el
    Send-Text $value
    Send-Keys('{ENTER}'); Start-Sleep -Milliseconds 150
}
function Set-DateValue($el, [string]$ymd) {
    if (-not $ymd) { return }
    $d = [DateTime]::ParseExact($ymd, 'yyyy-MM-dd', $null)
    $want = $d.ToString('yyyy/MM/dd')
    $p = $null
    # WPF DatePicker（dpStart / dpEnd）支援 ValuePattern，直接設文字
    if ($el.TryGetCurrentPattern([System.Windows.Automation.ValuePattern]::Pattern, [ref]$p) -and -not $p.Current.IsReadOnly) {
        foreach ($fmt in @('yyyy/MM/dd', 'yyyy-MM-dd')) {
            try { $p.SetValue($d.ToString($fmt)); Start-Sleep -Milliseconds 250; $now = [string]$p.Current.Value; if ($now -match ($d.ToString('yyyy') + '[/-]' + $d.ToString('MM') + '[/-]' + $d.ToString('dd')) -or $now -match ($d.ToString('yyyy') + '[/-]' + $d.Month + '[/-]' + $d.Day + '\b')) { return } } catch { }
        }
    }
    # 退而求其次：找 DatePicker 內的文字框（PART_TextBox），打字後 Enter 讓它解析
    $tb = $null
    try { $tb = $el.FindFirst($TS::Descendants, (New-Object System.Windows.Automation.PropertyCondition($AE::ControlTypeProperty, [System.Windows.Automation.ControlType]::Edit))) } catch { }
    if ($tb) {
        Focus-Element $tb
        Send-Keys('^a'); Start-Sleep -Milliseconds 80
        Send-Text $want
        Send-Keys('{ENTER}'); Start-Sleep -Milliseconds 200
        return
    }
    # Win32 DateTimePicker：聚焦後依年/月/日輸入
    Focus-Element $el
    Send-Keys('{LEFT}{LEFT}{LEFT}')
    Send-Text ($d.ToString('yyyy') + $d.ToString('MM') + $d.ToString('dd'))
}
function Set-TimeValue($el, [string]$hm) {
    # 時間欄（DateTimePicker HH:mm）：接受 HH:mm 或 HHmm
    if (-not $hm) { return }
    $t = [DateTime]::ParseExact(($hm -replace '[^0-9]', '').PadLeft(4, '0'), 'HHmm', $null)
    $p = $null
    if ($el.TryGetCurrentPattern([System.Windows.Automation.ValuePattern]::Pattern, [ref]$p) -and -not $p.Current.IsReadOnly) {
        try { $p.SetValue($t.ToString('HH:mm')); Start-Sleep -Milliseconds 150; return } catch { }
    }
    Focus-Element $el
    Send-Keys('{LEFT}{LEFT}{LEFT}')
    Send-Text ($t.ToString('HH') + $t.ToString('mm'))
}
function Set-CheckValue($el, [string]$v) {
    # Y/1/true 打勾，N/0/false 取消；其他值略過
    $want = $null
    if ($v -match '^(Y|1|true|yes)$') { $want = 'On' } elseif ($v -match '^(N|0|false|no)$') { $want = 'Off' } else { return }
    $tp = $null
    if ($el.TryGetCurrentPattern([System.Windows.Automation.TogglePattern]::Pattern, [ref]$tp)) {
        if ($tp.Current.ToggleState.ToString() -ne $want) { $tp.Toggle(); Start-Sleep -Milliseconds 200 }
        return
    }
    Invoke-Element $el
}
function Select-Radio($root, [string]$name) {
    if (-not $name) { return }
    # 優先找 RadioButton；沒有就找同名的 Button / CheckBox / 其他可點的控制項（第二頁的 ADD 是一個點選控制項）
    $el = $null; $alt = $null
    foreach ($e in $root.FindAll($TS::Descendants, [System.Windows.Automation.Condition]::TrueCondition)) {
        try {
            if ($e.Current.IsOffscreen) { continue }
            $nm = [string]$e.Current.Name; if (-not $nm) { continue }
            $ct = $e.Current.ControlType.ProgrammaticName
            $exact = ($nm.Trim() -eq $name.Trim()); $like = ($nm -match [regex]::Escape($name))
            if ($ct -eq 'ControlType.RadioButton') { if ($exact) { $el = $e; break }; if (-not $el -and $like) { $el = $e } }
            elseif ($ct -match 'Button|CheckBox|ListItem|TabItem|Text|Custom|Image' -and $exact -and -not $alt) { $alt = $e }
        } catch { }
    }
    if (-not $el) { $el = $alt }
    if (-not $el) { throw "找不到選項：$name（RadioButton / Button / CheckBox 都沒有）" }
    Log ("  點選 " + $el.Current.ControlType.ProgrammaticName.Replace('ControlType.', '') + "「" + $el.Current.Name + "」")
    try { Invoke-Element $el } catch { Click-At $el }
    Start-Sleep -Milliseconds 300
}
# 等某個控制項出現在畫面上（第二頁開啟 / 關閉用）
function Wait-Control($scope, [string]$field, [int]$seconds, [bool]$present = $true) {
    $until = (Get-Date).AddSeconds($seconds)
    while ((Get-Date) -lt $until) {
        Check-Timeout
        $el = $null
        try { $el = Find-Control $scope $field; if ($el -and $el.Current.IsOffscreen) { $el = $null } } catch { $el = $null }
        if ($present -and $el) { return $el }
        if (-not $present -and -not $el) { return $true }
        Start-Sleep -Milliseconds 400
    }
    return $null
}
function Open-Menu($win, [string]$path) {
    $parts = $path.Split('|')
    Bring-ToFront $win
    $first = Find-ByName $win $parts[0]
    if (-not $first) { throw "找不到功能表 $($parts[0])" }
    $ec = $null
    if ($first.TryGetCurrentPattern([System.Windows.Automation.ExpandCollapsePattern]::Pattern, [ref]$ec)) { $ec.Expand() } else { Invoke-Element $first }
    Start-Sleep -Milliseconds 400
    for ($i = 1; $i -lt $parts.Length; $i++) {
        $item = Find-ByName $first $parts[$i]
        if (-not $item) { $item = Find-ByName $AE::RootElement $parts[$i] }
        if (-not $item) { throw "找不到功能表項目 $($parts[$i])" }
        Invoke-Element $item
        Start-Sleep -Milliseconds 500
    }
}
function Wait-Form($win, [string]$rx, [int]$seconds = 15) {
    $until = (Get-Date).AddSeconds($seconds)
    while ((Get-Date) -lt $until) {
        $f = Find-ByNameRegex $win $rx
        if ($f) { return $f }
        Start-Sleep -Milliseconds 400
    }
    throw "等不到表單畫面（$rx）"
}
function Save-Screenshot($win, [string]$path) {
    try {
        $b = $win.Current.BoundingRectangle
        if ($Cfg.config.screenshotFull -eq 'true' -or $b.Width -le 0) {
            $scr = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
            $rect = New-Object System.Drawing.Rectangle($scr.X, $scr.Y, $scr.Width, $scr.Height)
        } else { $rect = New-Object System.Drawing.Rectangle([int]$b.Left, [int]$b.Top, [int]$b.Width, [int]$b.Height) }
        $bmp = New-Object System.Drawing.Bitmap($rect.Width, $rect.Height)
        $g = [System.Drawing.Graphics]::FromImage($bmp)
        $printed = $false
        if ($Background -and $Cfg.config.screenshotFull -ne 'true') {
            # 背景模式 iAUTO 可能被別的視窗蓋住：用 PrintWindow（PW_RENDERFULLCONTENT）直接向視窗要畫面，不是抓螢幕
            try {
                $h = [IntPtr]$win.Current.NativeWindowHandle
                $hdc = $g.GetHdc()
                try { $printed = [NpwBg]::PrintWindow($h, $hdc, 2) } finally { $g.ReleaseHdc($hdc) }
            } catch { $printed = $false }
        }
        if (-not $printed) { $g.CopyFromScreen($rect.Location, [System.Drawing.Point]::Empty, $rect.Size) }
        $g.Dispose()
        $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()
        # 存在本機暫存後上傳到網頁（images\<id>.png），網頁徽章視窗就看得到
        $id = [System.IO.Path]::GetFileNameWithoutExtension($path)
        try { Web-PostFile 'iautoupload' @{ id = $id } $path 'image/png' | Out-Null; Log "已截圖並上傳到網頁（本機暫存 $path）" }
        catch { Log ('截圖上傳失敗：' + (Web-ErrorText $_) + "（本機暫存 $path）") 'Yellow' }
    } catch { Log "截圖失敗：$($_.Exception.Message)" 'Yellow' }
}
# 訊息視窗的內容：文字（Text 等）與按鈕分開
function New-DialogInfo($root, [string]$title) {
    $texts = @(); $btns = @()
    foreach ($t in $root.FindAll($TS::Descendants, [System.Windows.Automation.Condition]::TrueCondition)) {
        try {
            $ct = $t.Current.ControlType.ProgrammaticName
            $nm = [string]$t.Current.Name
            if ($ct -eq 'ControlType.Button') { if ($nm) { $btns += $t }; continue }
            # 訊息常放在文字框（Edit / Document）：Name 是空的，要用 ValuePattern / TextPattern 讀
            if ($ct -match 'Edit|Document|Text') {
                $vp = $null; $tp = $null
                try { if ($t.TryGetCurrentPattern([System.Windows.Automation.ValuePattern]::Pattern, [ref]$vp)) { $v = [string]$vp.Current.Value; if ($v.Trim()) { $texts += $v.Trim(); continue } } } catch { }
                try { if ($t.TryGetCurrentPattern([System.Windows.Automation.TextPattern]::Pattern, [ref]$tp)) { $v = [string]$tp.DocumentRange.GetText(2000); if ($v.Trim()) { $texts += $v.Trim(); continue } } } catch { }
            }
            if (-not $nm) { continue }
            if ($ct -match 'Text|Edit|Document|Window|Pane|Custom|Group') { if ($nm -ne $title) { $texts += $nm } }
        } catch { }
    }
    return @{ Root = $root; Title = $title; Texts = $texts; Buttons = $btns }
}
# 找訊息視窗：(1) 同程序的其他頂層視窗 (2) 主視窗裡畫出來的對話框
#   iAUTO 的 DIALOGUE 是畫在主視窗內（不是獨立視窗）：畫面上有 YES / NO / OK / 確定 按鈕，往上找得到標題
function Find-Dialogs($win) {
    $r = $App.result
    $titleRx = [string]$r.titleRegex; if (-not $titleRx) { $titleRx = 'DIALOGUE|Dialog|訊息|Message|提示|警告|Warning|Confirm|確認' }
    $btnRx = '^\s*(yes|no|ok|cancel|確定|取消|是|否|確認)\s*$'
    $found = @(); $seenRoot = @{}
    $procId = $win.Current.ProcessId
    foreach ($w in $AE::RootElement.FindAll($TS::Children, [System.Windows.Automation.Condition]::TrueCondition)) {
        try {
            if ($w.Current.ProcessId -ne $procId -or $w -eq $win) { continue }
            if ($w.Current.ControlType.ProgrammaticName -ne 'ControlType.Window') { continue }
            $d = New-DialogInfo $w ([string]$w.Current.Name)
            if ($d.Buttons.Count -gt 0) { $found += $d; $seenRoot[[string]$w.GetHashCode()] = $true }
        } catch { }
    }
    $wb = $null; try { $wb = $win.Current.BoundingRectangle } catch { }
    $btnCond = New-Object System.Windows.Automation.PropertyCondition($AE::ControlTypeProperty, [System.Windows.Automation.ControlType]::Button)
    $walker = [System.Windows.Automation.TreeWalker]::ControlViewWalker
    foreach ($b in $win.FindAll($TS::Descendants, $btnCond)) {
        try {
            if ($b.Current.IsOffscreen) { continue }
            if ([string]$b.Current.Name -notmatch $btnRx) { continue }
            $node = $walker.GetParent($b); $hit = $null; $title = ''
            for ($i = 0; $i -lt 8 -and $node; $i++) {
                if ($node -eq $win) { break }
                $nb = $node.Current.BoundingRectangle
                if ($wb -and -not $wb.IsEmpty -and $nb.Width * $nb.Height -gt 0.6 * $wb.Width * $wb.Height) { break }
                $nm = [string]$node.Current.Name
                if ($nm -match $titleRx) { $hit = $node; $title = $nm; break }
                foreach ($t in $node.FindAll($TS::Descendants, [System.Windows.Automation.Condition]::TrueCondition)) {
                    try { $tn = [string]$t.Current.Name; if ($tn -and $tn -match $titleRx -and $t.Current.ControlType.ProgrammaticName -ne 'ControlType.Button') { $hit = $node; $title = $tn; break } } catch { }
                }
                if ($hit) { break }
                $node = $walker.GetParent($node)
            }
            if (-not $hit) { continue }
            $k = [string]$hit.GetHashCode()
            if ($seenRoot.ContainsKey($k)) { continue }
            $seenRoot[$k] = $true
            $d = New-DialogInfo $hit $title
            # 訊息視窗只有一兩顆按鈕、沒有輸入欄位；第二頁這種有 APPLY / CANCEL / CONFIRM 和一堆欄位的頁面不算
            if ($d.Buttons.Count -gt 3) { continue }
            $hasInput = $false
            try { foreach ($t in $hit.FindAll($TS::Descendants, [System.Windows.Automation.Condition]::TrueCondition)) { try { if ($t.Current.ControlType.ProgrammaticName -match 'Edit|ComboBox|DataGrid|Table|Calendar') { $hasInput = $true; break } } catch { } } } catch { }
            if ($hasInput) { continue }
            $found += $d
        } catch { }
    }
    return ,$found
}
# 沒找到訊息視窗時把線索寫進 log：同程序的頂層視窗、主視窗內畫面上的 YES / NO / OK 按鈕與其上層
function Dump-DialogDebug($win) {
    try {
        $procId = $win.Current.ProcessId
        $tops = @()
        foreach ($w in $AE::RootElement.FindAll($TS::Children, [System.Windows.Automation.Condition]::TrueCondition)) { try { if ($w.Current.ProcessId -eq $procId) { $tops += ($w.Current.ControlType.ProgrammaticName + ':' + $w.Current.Name + $(if ($w -eq $win) { '(主視窗)' } else { '' })) } } catch { } }
        Log ("  [debug] 同程序頂層視窗：" + ($tops -join ' / '))
        $btnCond = New-Object System.Windows.Automation.PropertyCondition($AE::ControlTypeProperty, [System.Windows.Automation.ControlType]::Button)
        $walker = [System.Windows.Automation.TreeWalker]::ControlViewWalker
        $n = 0
        foreach ($b in $win.FindAll($TS::Descendants, $btnCond)) {
            try {
                if ($b.Current.IsOffscreen) { continue }
                if ([string]$b.Current.Name -notmatch '^\s*(yes|no|ok|cancel|確定|取消|是|否|確認)\s*$') { continue }
                $chain = @(); $node = $walker.GetParent($b)
                for ($i = 0; $i -lt 6 -and $node -and $node -ne $win; $i++) { $chain += ($node.Current.ControlType.ProgrammaticName.Replace('ControlType.', '') + '[' + $node.Current.AutomationId + '|' + $node.Current.Name + ']'); $node = $walker.GetParent($node) }
                Log ("  [debug] 畫面上的按鈕「" + $b.Current.Name + "」上層：" + ($chain -join ' < '))
                $n++; if ($n -ge 6) { break }
            } catch { }
        }
        if ($n -eq 0) { Log '  [debug] 主視窗內沒有看得到的 YES / NO / OK / 確定 按鈕' }
    } catch { Log "  [debug] 失敗：$($_.Exception.Message)" 'Yellow' }
}
# SUBMIT / CONFIRM 之後的訊息視窗：讀文字、判定、按確定；確認框（YES / NO）按 YES 後繼續等結果視窗
function Wait-ResultDialog($win, [int]$seconds = -1) {
    $r = $App.result
    if ($seconds -lt 0) { $seconds = [int]$r.waitSeconds }
    $until = (Get-Date).AddSeconds($seconds)
    $seen = @{}
    $last = $null
    $hungSince = $null
    while ((Get-Date) -lt $until) {
        # iAUTO 卡住（沒有回應）連續超過 hungSeconds 秒：不用再等結果視窗，直接回報
        if ($HungWait -gt 0 -and (Test-IautoHung)) {
            if (-not $hungSince) { $hungSince = Get-Date; Log 'iAUTO 畫面沒有回應，等它恢復…' 'Yellow' }
            elseif (((Get-Date) - $hungSince).TotalSeconds -ge $HungWait) {
                if ($script:ShotPath) { try { Save-Screenshot $win $script:ShotPath } catch { } }
                return @{ Ok = $false; Hung = $true; Message = ($script:HungMsg + "：SUBMIT 後畫面卡住超過 $HungWait 秒，無法確認 NC 是否已建立。請到電腦上確認 iAUTO（必要時重開），再到 iAUTO 查詢這筆 NC 有沒有建立；沒有才在網頁重送") }
            }
            Start-Sleep -Milliseconds 1000; continue
        } elseif ($hungSince) { Log '  iAUTO 恢復回應，繼續等結果視窗' 'Green'; $hungSince = $null }
        foreach ($d in (Find-Dialogs $win)) {
            try {
                $btnNames = @($d.Buttons | ForEach-Object { [string]$_.Current.Name })
                # 按鈕上的文字（_OK / _YES …）不算訊息內文，否則「OK」會被當成「成功」
                $bodyTexts = @($d.Texts | Where-Object { $_ -notmatch '^\s*_?(OK|YES|NO|CANCEL|確定|取消|是|否)\s*$' })
                $body = ($d.Title + ' | ' + ($bodyTexts -join ' | '))
                $msg = $body + $(if ($btnNames.Count) { '（按鈕：' + ($btnNames -join ' / ') + '）' } else { '' })
                $sig = [string]$d.Root.GetHashCode() + '|' + $msg
                if ($seen.ContainsKey($sig)) { continue }
                $seen[$sig] = $true
                Log "訊息視窗：$msg"
                if ($script:ShotPath) { Save-Screenshot $win $script:ShotPath }
                # 成功 / 失敗只比對文字，不比對按鈕名稱（避免 OK 按鈕被當成功）
                $ok = $body -match $r.successRegex
                $bad = $body -match $r.failRegex
                # 標題就是 ERROR INFORMATION 之類的一律當失敗
                if ($d.Title -match 'ERROR|錯誤|失敗') { $bad = $true; $ok = $false }
                $hasYes = ($btnNames | Where-Object { $_ -match '^\s*(是|Yes|確定|OK|Y)\s*$' }).Count -gt 0
                $hasNo = ($btnNames | Where-Object { $_ -match '^\s*(否|No|取消|Cancel|N)\s*$' }).Count -gt 0
                $isConfirm = ($hasYes -and $hasNo -and -not $bad -and ($body -match '是否|確定要|確認|\?|？' -or -not $ok))
                $btn = $null
                foreach ($bn in $r.closeButtonNames.Split(',')) { $want = $bn.Trim(); foreach ($b in $d.Buttons) { if (([string]$b.Current.Name).Trim() -ieq $want) { $btn = $b; break } }; if ($btn) { break } }
                if (-not $btn) { foreach ($b in $d.Buttons) { if ([string]$b.Current.Name -match '^\s*(yes|ok|確定|是|確認)\s*$') { $btn = $b; break } } }
                if ($btn) { Log "  按「$($btn.Current.Name)」"; try { Invoke-Element $btn } catch { Click-At $btn } } else { Log '  找不到可按的按鈕（確定 / OK / YES / 是）' 'Yellow' }
                Start-Sleep -Milliseconds 600
                if ($isConfirm) { Log '  視為確認框，已按肯定鍵，繼續等結果視窗'; $last = @{ Ok = $true; Message = $msg; Confirm = $true }; continue }
                if ($bad -and -not $ok) { return @{ Ok = $false; Message = $msg } }
                return @{ Ok = $true; Message = $msg }
            } catch { Log "  讀訊息視窗失敗：$($_.Exception.Message)" 'Yellow' }
        }
        Start-Sleep -Milliseconds 500
    }
    if ($last) { $last.Message = $last.Message + '（之後沒有再出現結果視窗，請看截圖）'; Dump-DialogDebug $win; return $last }
    if ($seconds -ge 5) { Log "等了 $seconds 秒沒有找到訊息視窗" 'Yellow'; Dump-DialogDebug $win }
    return @{ Ok = $true; Message = ''; None = $true }
}

# ---------- DataGrid 工具 ----------
function Get-GridPattern($grid) {
    $gp = $null
    if ($grid -and $grid.TryGetCurrentPattern([System.Windows.Automation.GridPattern]::Pattern, [ref]$gp)) { return $gp }
    return $null
}
function Get-GridRowCount($grid) { $gp = Get-GridPattern $grid; if ($gp) { return [int]$gp.Current.RowCount }; return -1 }
function Get-GridHeaders($grid) {
    $names = @()
    $tp = $null
    if ($grid.TryGetCurrentPattern([System.Windows.Automation.TablePattern]::Pattern, [ref]$tp)) {
        foreach ($h in $tp.Current.GetColumnHeaders()) { try { $names += [string]$h.Current.Name } catch { $names += '' } }
    }
    return ,$names
}
function Get-CellText($cell) {
    if (-not $cell) { return '' }
    $p = $null
    try { if ($cell.TryGetCurrentPattern([System.Windows.Automation.ValuePattern]::Pattern, [ref]$p)) { $v = [string]$p.Current.Value; if ($v) { return $v } } } catch { }
    # 空格子的 Name 會是「項目: System.Data.DataRowView，資料行顯示索引: 2」這種內部文字，當成空白
    try { $n = [string]$cell.Current.Name; if ($n -and $n -notmatch '^System\.|System\.Data\.DataRowView') { return $n } } catch { }
    $texts = @()
    try { foreach ($t in $cell.FindAll($TS::Descendants, [System.Windows.Automation.Condition]::TrueCondition)) { try { $tn = [string]$t.Current.Name; if ($tn -and $tn -notmatch '^System\.|System\.Data\.DataRowView') { $texts += $tn } } catch { } } } catch { }
    return ($texts -join ' ')
}
function Get-GridRows($grid, [int]$maxCols = 0) {
    # 回傳 @( @{ Index; Cells=@(文字...); First=第一格元素 } ... )
    # UIA 逐格讀很慢（約 0.2 秒一格）：$maxCols > 0 時只讀前幾欄（MONITOR ITEM 表格有 44 欄，只需要前面幾欄）
    $rows = @()
    $gp = Get-GridPattern $grid
    if (-not $gp) { return ,$rows }
    $nc = $gp.Current.ColumnCount; if ($maxCols -gt 0 -and $maxCols -lt $nc) { $nc = $maxCols }
    for ($r = 0; $r -lt $gp.Current.RowCount; $r++) {
        $cells = @(); $first = $null
        for ($c = 0; $c -lt $nc; $c++) {
            $cell = $null; try { $cell = $gp.GetItem($r, $c) } catch { }
            if ($c -eq 0) { $first = $cell }
            $cells += (Get-CellText $cell)
        }
        $rows += ,@{ Index = $r; Cells = $cells; First = $first }
    }
    return ,$rows
}
# 取得某列的儲存格；$col 指定欄（例如 MONITOR NAME 欄，一定在畫面上），拿不到就退回第一格
function Get-GridCell($grid, $row, [int]$col = 0) {
    $gp = Get-GridPattern $grid
    $cell = $null
    if ($col -gt 0 -and $gp) { try { $cell = $gp.GetItem($row.Index, $col) } catch { } }
    if (-not $cell) { $cell = $row.First }
    if (-not $cell -and $gp) { try { $cell = $gp.GetItem($row.Index, 0) } catch { } }
    return $cell
}
# 由儲存格往上找整列（DataItem）
function Get-RowItem($cell) {
    $walker = [System.Windows.Automation.TreeWalker]::ControlViewWalker
    $node = $cell
    for ($i = 0; $i -lt 4 -and $node; $i++) {
        try { if ($node.Current.ControlType.ProgrammaticName -eq 'ControlType.DataItem') { return $node } } catch { }
        try { $node = $walker.GetParent($node) } catch { return $null }
    }
    return $null
}
# 選取表格某一列。方式 select = SelectionItem.Select + 滑鼠點；click = 只用滑鼠點指定欄的格子；
# keys = 滑鼠點第一列那一欄，再按 ↓ 移到目標列（給不認 UIA 選取的表格用）
function Select-GridRow($grid, $row, [int]$col = 0, [string]$how = 'select') {
    $cell = Get-GridCell $grid $row $col
    if (-not $cell) { throw "找不到第 $($row.Index + 1) 列的儲存格" }
    if ($how -eq 'keys') {
        $first = Get-GridCell $grid @{ Index = 0; First = $null } $col
        $pt = $null; if ($first) { $pt = Get-Center $first }
        if (-not $pt) { throw '表格第一列不在畫面上，無法用鍵盤移動選取' }
        Click-Point $pt $first; Start-Sleep -Milliseconds 300
        for ($i = 0; $i -lt $row.Index; $i++) { Send-Keys('{DOWN}'); Start-Sleep -Milliseconds 60 }
        Start-Sleep -Milliseconds 300
        return
    }
    try { $sp = $null; if ($cell.TryGetCurrentPattern([System.Windows.Automation.ScrollItemPattern]::Pattern, [ref]$sp)) { $sp.ScrollIntoView(); Start-Sleep -Milliseconds 200 } } catch { }
    if ($how -eq 'select') {
        $item = Get-RowItem $cell
        $si = $null
        if ($item -and $item.TryGetCurrentPattern([System.Windows.Automation.SelectionItemPattern]::Pattern, [ref]$si)) { try { $si.Select(); Start-Sleep -Milliseconds 300 } catch { } }
    }
    $pt = Get-Center $cell
    if (-not $pt -and $row.First) { $pt = Get-Center $row.First }
    if (-not $pt) { throw "第 $($row.Index + 1) 列不在畫面上，無法點選" }
    Click-Point $pt $cell; Start-Sleep -Milliseconds 300
}
# 目前表格選取的列文字（用來驗證有沒有選到想要的那一列）；讀不到回 ''
function Get-GridSelectionText($grid) {
    $sp = $null
    try {
        if (-not $grid.TryGetCurrentPattern([System.Windows.Automation.SelectionPattern]::Pattern, [ref]$sp)) { return '' }
        $texts = @()
        foreach ($s in $sp.Current.GetSelection()) { $t = Get-CellText $s; if ($t) { $texts += $t } }
        return ($texts -join ' / ')
    } catch { return '' }
}
# 這一列是不是目前選取的：$true / $false，兩種方式都讀不到就回 $null（不知道）
function Test-RowSelected($grid, $row, [int]$col, [string]$key) {
    $cell = Get-GridCell $grid $row $col
    $known = $false
    if ($cell) {
        $item = Get-RowItem $cell
        foreach ($e in @($item, $cell)) {
            if (-not $e) { continue }
            $si = $null
            try { if ($e.TryGetCurrentPattern([System.Windows.Automation.SelectionItemPattern]::Pattern, [ref]$si)) { $known = $true; if ($si.Current.IsSelected) { return $true } } } catch { }
        }
    }
    $sel = Get-GridSelectionText $grid
    if ($sel) { $known = $true; if ($sel -match [regex]::Escape($key)) { return $true } }
    if ($known) { return $false }
    return $null
}
function Wait-GridRows($grid, [int]$minRows, [int]$seconds) {
    $until = (Get-Date).AddSeconds($seconds)
    while ((Get-Date) -lt $until) {
        $n = Get-GridRowCount $grid
        if ($n -ge $minRows) { return $n }
        Start-Sleep -Milliseconds 400
    }
    return (Get-GridRowCount $grid)
}

# 延測：Query NPW Monitor 區 → EQPID 填機台 → QUERY → 在結果表格選該測項 → ADD → 等出現在 Create NC Action
# 從延測的 MONITOR NAME 規則取 Query 用的關鍵字：規則可多條（; 分隔）、含 % / * 萬用字元，
# 取所有規則「萬用字元之間」共同的開頭或結尾文字（取較長的那段）。例如
#   %_DAILY_NOSCRB_PA_A;%_DAILY_NOSCRB_PA_B;%_DAILY_NOSCRB_PA_C → _DAILY_NOSCRB_PA_
#   %_B_DAILY2_PA;%_C_DAILY2_PA → _DAILY2_PA；%_DAILY_XFER-PORT% → _DAILY_XFER-PORT；太短（< 3 字）就不填
function Get-QueryKeyword([string]$mon) {
    $pats = @(([string]$mon).Replace('%', '*').Split(';') | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    if ($pats.Count -eq 0) { return '' }
    $pres = @(); $sufs = @()
    foreach ($p in $pats) {
        $core = $p.TrimStart('*'); $i = $core.IndexOf('*'); $pres += $(if ($i -ge 0) { $core.Substring(0, $i) } else { $core })
        $core = $p.TrimEnd('*'); $i = $core.LastIndexOf('*'); $sufs += $(if ($i -ge 0) { $core.Substring($i + 1) } else { $core })
    }
    $pre = $pres[0]
    foreach ($s in $pres) { $n = 0; while ($n -lt $pre.Length -and $n -lt $s.Length -and [char]::ToUpper($pre[$n]) -eq [char]::ToUpper($s[$n])) { $n++ }; $pre = $pre.Substring(0, $n) }
    $suf = $sufs[0]
    foreach ($s in $sufs) { $n = 0; while ($n -lt $suf.Length -and $n -lt $s.Length -and [char]::ToUpper($suf[$suf.Length - 1 - $n]) -eq [char]::ToUpper($s[$s.Length - 1 - $n])) { $n++ }; $suf = $suf.Substring($suf.Length - $n) }
    $kw = $(if ($suf.Length -gt $pre.Length) { $suf } else { $pre })
    if ($kw.Length -lt 3) { return '' }
    return $kw
}
function Fill-QueryAdd($scope, $a) {
    $q = $App.query
    $wait = [int]$q.waitSeconds
    $eqp = [string]$a['EQPID']; $mon = [string]$a['MONITOR_NAME']
    if (-not $eqp) { throw 'ADD ACTION 缺少 EQPID（機台）' }
    Check-Cancel
    $resGrid = Find-Control $scope 'QUERY_GRID'; if (-not $resGrid) { throw '找不到查詢結果表格 QUERY_GRID' }
    $tgtGrid = Find-Control $scope 'ACTION_GRID'; if (-not $tgtGrid) { throw '找不到 Create NC Action 表格 ACTION_GRID' }
    $qbtn = Find-Control $scope 'BTN_QUERY'; if (-not $qbtn) { throw '找不到 QUERY 按鈕' }
    $abtn = Find-Control $scope 'BTN_QADD'; if (-not $abtn) { throw '找不到 Query 區的 ADD 按鈕' }
    if ($DryRun) {
        $e = Find-Control $scope 'Q_EQPID'
        Log ("[DryRun] Query EQPID 控制項：" + $(if ($e) { '找到' } else { '找不到' }) + "；QUERY / ADD / 兩個表格都找到；不查詢不新增") $(if ($e) { 'Gray' } else { 'Yellow' })
        return
    }
    Set-ComboVerified $scope 'Q_EQPID' $eqp
    # Query 區的 MONITOR NAME 是關鍵字篩選（含這段文字的才列出）：fillMonitorName = keyword 時從規則取共同的字串填進去，結果少、找得快；
    # true = 原樣填規則；false = 不填。不管填不填，上一筆留下的關鍵字都要清掉，不然會篩不到
    $fm = ([string]$q.fillMonitorName).Trim().ToLower()
    $kw = ''
    if ($mon -and $fm -eq 'true') { $kw = $mon } elseif ($mon -and $fm -eq 'keyword') { $kw = Get-QueryKeyword $mon }
    $qm = $null; try { $qm = Find-Control $scope 'Q_MONITOR_NAME' } catch { $qm = $null }
    if ($qm) {
        $cur = [string](Get-ElementValue $qm)
        if ($kw) {
            if ($cur.Trim() -eq $kw) { Log "Query MONITOR NAME 關鍵字已是「$kw」" } else { Log "Query MONITOR NAME 關鍵字 = 「$kw」（由規則 $mon 取出）"; Set-EditValue $qm $kw }
            # 按 QUERY 前確認關鍵字真的填對：填錯會查不到資料，卻被當成「沒有資料」；不對就再填一次，還是不對當暫時性失敗（會自動重排）
            $chk = ([string](Get-ElementValue $qm)).Trim()
            if ($chk -ne $kw) {
                Log "  Query MONITOR NAME 畫面值是「$chk」（應為「$kw」），重填一次" 'Yellow'
                Start-Sleep -Milliseconds 1000
                Set-EditValue $qm $kw
                Start-Sleep -Milliseconds 500
                $chk = ([string](Get-ElementValue $qm)).Trim()
                if ($chk -ne $kw) { throw "無法用鍵盤填入 Query MONITOR NAME 關鍵字（畫面值「$chk」，應為「$kw」）" }
            }
        } elseif ($cur.Trim()) {
            Log "清掉 Query MONITOR NAME 的舊值「$cur」"
            Click-At $qm; Start-Sleep -Milliseconds 150; Send-Keys('^a'); Send-Keys('{DEL}'); Send-Keys('{TAB}'); Start-Sleep -Milliseconds 300
        }
    } elseif ($kw) { Log '找不到 Query 區的 MONITOR NAME 欄位（Q_MONITOR_NAME），不填關鍵字' 'Yellow' }
    Log 'QUERY'
    Invoke-Element $qbtn
    Start-Sleep -Milliseconds 800
    $dlg = Wait-ResultDialog $scope 1
    if (-not $dlg.None) { Log "QUERY 後訊息：$($dlg.Message)"; if (-not $dlg.Ok) { throw "QUERY 失敗：$($dlg.Message)" } }
    $n = Wait-GridRows $resGrid 1 $wait
    if ($n -le 0) {
        $kwNow = ''; if ($qm) { try { $kwNow = ([string](Get-ElementValue $qm)).Trim() } catch { } }
        throw ("QUERY 之後結果表格沒有資料（EQPID=$eqp" + $(if ($kwNow) { "，MONITOR NAME 關鍵字「$kwNow」" } else { '' }) + "）。若該測項前一次的延測還沒結束，iAUTO 不會列出下一次，請到 iAUTO 確認")
    }
    $headers = Get-GridHeaders $resGrid
    $rows = Get-GridRows $resGrid
    $col = -1
    for ($i = 0; $i -lt $headers.Count; $i++) { if ($headers[$i] -eq $q.matchColumn) { $col = $i; break } }
    Log ("查詢結果 " + $rows.Count + " 列；欄位：" + ($headers -join ' | '))
    foreach ($r in $rows) { Log ("  第 " + ($r.Index + 1) + " 列：" + ($r.Cells -join ' | ')) }
    # 把每個測項的排程日期 / 時刻（SCHSTARTDATE / SCHSTARTTIME）記進 sched_cache.json：加測決定 Life Time 要用（見 Run-Job 的說明）
    try { Save-SchedCache $headers $rows } catch { Log "排程時刻快取寫入失敗：$($_.Exception.Message)" 'Yellow' }
    # 比對規則：MONITOR_NAME 可用 * 當萬用字元，多個規則用 ; 分隔（例如 *_DAILY_*_PA_*;*XFER*）；
    # 先找完全相同，再找萬用字元 / 包含；符合的列全部加入（逐列 選取 → ADD）
    $picks = @()
    if ($mon) {
        # % 也當萬用字元（和 SQL LIKE 一樣寫法）
        $pats = @($mon.Replace('%', '*').Split(';') | ForEach-Object { $_.Trim() } | Where-Object { $_ })
        $nameOf = { param($r) if ($col -ge 0) { $r.Cells[$col] } else { ($r.Cells -join ' | ') } }
        foreach ($r in $rows) { $nm = (& $nameOf $r).Trim(); foreach ($pt in $pats) { if ($nm -eq $pt) { $picks += $r; break } } }
        if ($picks.Count -eq 0) {
            foreach ($r in $rows) {
                $nm = (& $nameOf $r).Trim()
                foreach ($pt in $pats) {
                    $rx = '^' + (([regex]::Escape($pt)) -replace '\\\*', '.*') + '$'
                    if ($nm -match $rx -or ($pt -notmatch '\*' -and $nm -match [regex]::Escape($pt))) { $picks += $r; break }
                }
            }
        }
    }
    # selectIfSingle 只在「沒有 MONITOR NAME 規則」時才用：有規則卻沒有一列符合，就是查詢結果裡沒有要的測項（例如關鍵字 _DAILY_ 只篩到 XFER），
    # 不能拿唯一的那一列充數（會把 XFER 當 DAILY_PA 延測）
    if ($picks.Count -eq 0 -and -not $mon -and $rows.Count -eq 1 -and $q.selectIfSingle -eq 'true') { $picks = @($rows[0]); Log '沒有規則且只有一列，直接選取' }
    if ($picks.Count -eq 0) { throw "查詢結果沒有符合 MONITOR NAME「$mon」的列：iAUTO 還沒列出這個測項（前一次延測還沒結束時不會列出下一次，等它結束後再到網頁重送；若測項已到期卻沒列出，請對照上面的查詢結果調整網頁對照設定 items 的 MONITOR_NAME，可用 * 萬用字元、; 分隔多個）" }
    Log ("符合 " + $picks.Count + " 列：" + (($picks | ForEach-Object { $_.Cells[[Math]::Max($col, 0)] }) -join ' / '))
    $script:PickedNames = @($picks | ForEach-Object { $_.Cells[[Math]::Max($col, 0)] })
    $added = 0
    $keyRx = { param($k) [regex]::Escape($k) }
    foreach ($pick in $picks) {
        $key = if ($col -ge 0) { $pick.Cells[$col] } else { $pick.Cells -join ' | ' }
        # 已經在 Create NC Action 裡（例如上一輪加過）就不再加
        $already = $false
        foreach ($r in (Get-GridRows $tgtGrid)) { if (($r.Cells -join ' | ') -match (& $keyRx $key)) { $already = $true; break } }
        if ($already) { Log "  「$key」已在 Create NC Action，略過" 'Yellow'; $added++; continue }
        $done = $false
        $cc = [Math]::Max($col, 0)
        for ($try = 1; $try -le 2 -and -not $done; $try++) {
            # 找回那一列：先只讀原來位置的那一格（整張表逐格讀很慢，16 列要 20 秒），文字不對（ADD 後列有變動）才整張重讀依文字找
            $cur = $null
            try { $c1 = Get-GridCell $resGrid $pick $cc; if ($c1) { $t1 = ([string](Get-CellText $c1)).Trim(); if ($t1 -eq $key) { $cur = $pick } } } catch { $cur = $null }
            if (-not $cur) { foreach ($r in (Get-GridRows $resGrid)) { $k2 = if ($col -ge 0) { $r.Cells[$col] } else { $r.Cells -join ' | ' }; if ($k2 -eq $key) { $cur = $r; break } } }
            if (-not $cur) { Log "  找不到列「$key」（可能已加入），略過" 'Yellow'; break }
            Log ("選取第 " + ($cur.Index + 1) + " 列：" + ($cur.Cells -join ' | '))
            # 依序試三種選取方式，每種做完都驗證是不是真的選到這一列
            # select（SelectionItemPattern）在 iAUTO 從來沒成功過，先用真的滑鼠點
            $hows = @('click', 'select', 'keys'); if ($script:RowSelectHow) { $hows = @($script:RowSelectHow) + ($hows | Where-Object { $_ -ne $script:RowSelectHow }) }
            $ok = $null
            foreach ($how in $hows) {
                try { Select-GridRow $resGrid $cur $cc $how } catch { Log "  方式 $how 失敗：$($_.Exception.Message)" 'Yellow'; continue }
                $ok = Test-RowSelected $resGrid $cur $col $key
                $sel = Get-GridSelectionText $resGrid
                $selNote = ''; if ($sel) { $selNote = "（目前選取：$sel）" }
                if ($ok -eq $true) { Log ("  方式 $how 選取成功" + $selNote); $script:RowSelectHow = $how; break }
                if ($ok -eq $false) { Log ("  方式 $how 之後選到的不是這一列" + $selNote) 'Yellow'; continue }
                Log "  方式 $how 做完，但讀不到表格選取狀態，先往下做（ADD 後再核對）" 'Yellow'; break
            }
            if ($ok -eq $false) { throw "無法在查詢結果選到「$key」（三種方式都沒選到），請把 iAUTO 畫面截圖給我" }
            $before = Get-GridRowCount $tgtGrid
            Log "ADD（Create NC Action 目前 $before 列）"
            Invoke-Element $abtn
            Start-Sleep -Milliseconds 800
            $dlg = Wait-ResultDialog $scope 1
            if (-not $dlg.None) { Log "ADD 後訊息：$($dlg.Message)"; if (-not $dlg.Ok) { throw "ADD 失敗：$($dlg.Message)" } }
            $after = Wait-GridRows $tgtGrid ($before + 1) $wait
            $trows = Get-GridRows $tgtGrid
            if ($after -ge $before + 1) {
                $last = $trows[$trows.Count - 1]
                $lastText = ''; if ($last) { $lastText = ($last.Cells -join ' | ') }
                if ($lastText -and $lastText -notmatch (& $keyRx $key)) {
                    # 加進去的不是要的那一列：停下來，不要繼續加錯
                    throw ("ADD 加錯列：要加「$key」，但 Create NC Action 新增的是「$lastText」。請在 iAUTO 用 REMOVE ACTION 移除後再送一次，並把畫面截圖給我")
                }
                $done = $true; $added++
                if ($last) { Log ("  已加入 → Create NC Action 第 " + ($last.Index + 1) + " 列：" + $lastText) }
                # REMOVE_ITEMS（例如 USG50 延測要把 PARTICLE 拿掉）：雙擊這一列開細項頁，把那些 MONITOR ITEM 的 REMOVE 打勾後 CONFIRM
                # KEEP_CHAMBERS（一個測項包全部 chamber、只延其中幾個）：同一個細項頁，把其他 chamber 的列 REMOVE 打勾
                if ($last -and ([string]$a['REMOVE_ITEMS'] -or [string]$a['KEEP_CHAMBERS'])) { Edit-ActionRowItems $scope $tgtGrid $last 0 $key ([string]$a['REMOVE_ITEMS']) $a }
                continue
            }
            # 列數沒變：先看是不是其實已經在表格裡
            $hit = $false
            foreach ($r in $trows) { if (($r.Cells -join ' | ') -match (& $keyRx $key)) { $hit = $true; break } }
            if ($hit) { Log "  列數沒變，但 Create NC Action 已有「$key」，視為已加入" 'Yellow'; $done = $true; $added++; continue }
            $dlg2 = Wait-ResultDialog $scope 2
            $extra = ''
            if (-not $dlg2.None) { $extra = "；訊息視窗：$($dlg2.Message)" }
            $cur2 = (($trows | ForEach-Object { $_.Cells -join ' | ' }) -join ' ‖ ')
            if ($try -lt 2) {
                Log "  ADD 後 Create NC Action 沒有新增列（之前 $before 列，現在 $after 列）$extra，重選一次再 ADD" 'Yellow'
            } else {
                throw ("ADD 之後 Create NC Action 表格沒有新增列（之前 $before 列，現在 $after 列）" + $extra + "；目前內容：" + $cur2)
            }
        }
    }
    if ($added -eq 0) { throw '沒有任何列被加入 Create NC Action' }
    $trows = Get-GridRows $tgtGrid
    foreach ($r in $trows) { Log ("  Create NC Action 第 " + ($r.Index + 1) + " 列：" + ($r.Cells -join ' | ')) }
}
# 可編輯下拉：填完讀回驗證，沒留住就強制用清單方式再填一次
function Set-ComboVerified($scope, [string]$fld, [string]$v) {
    if (-not $v) { return }
    Set-FieldValue $scope $fld $v
    $el = Find-Control $scope $fld; if (-not $el) { return }
    $now = [string](Get-ElementValue $el)
    if ($now.Trim() -eq $v.Trim()) { return }
    Log "欄位 $fld 沒有留住（畫面值 '$now'），改用清單方式重填" 'Yellow'
    $script:ForceStrategy = 'list'
    Set-FieldValue $scope $fld $v
}

# 加測第二頁 APPLY 之後右側的「NPW MONITOR ITEM INFO」表格（欄：REMOVE | MONITOR ITEM NAME | … | SUBEQPID | …）。
# 設定檔 ITEM_GRID 有 automationId 就直接用；沒有就在畫面上找標題同時含 SUBEQPID 與 REMOVE（或 MONITOR ITEM）的表格
function Find-ItemGrid($scope) {
    $g = $null
    try { $g = Find-Control $scope 'ITEM_GRID' } catch { $g = $null }
    if ($g) { return $g }
    $ig = $App.itemGrid
    $subCol = $(if ($ig -and $ig.subEqpColumn) { [string]$ig.subEqpColumn } else { 'SUBEQPID' })
    $rmCol = $(if ($ig -and $ig.removeColumn) { [string]$ig.removeColumn } else { 'REMOVE' })
    $actDef = Get-ControlDef 'ACTION_GRID'
    foreach ($e in $scope.FindAll($TS::Descendants, [System.Windows.Automation.Condition]::TrueCondition)) {
        try {
            if ($e.Current.IsOffscreen) { continue }
            if ($actDef -and $actDef.by -eq 'automationId' -and $e.Current.AutomationId -eq $actDef.value) { continue }
            $tp = $null
            if (-not $e.TryGetCurrentPattern([System.Windows.Automation.TablePattern]::Pattern, [ref]$tp)) { continue }
            $hs = @(Get-GridHeaders $e | ForEach-Object { ([string]$_).Trim().ToUpper() })
            if (($hs -contains $subCol.ToUpper()) -and (($hs -contains $rmCol.ToUpper()) -or (($hs | Where-Object { $_ -match 'MONITOR ITEM' }).Count -gt 0))) { return $e }
        } catch { }
    }
    return $null
}
# 找表格附近畫面上的 DEL 按鈕（同名多個時取看得到的那一個）
function Find-ItemDelButton($scope) {
    $def = Get-ControlDef 'BTN_ITEM_DEL'
    $nm = 'DEL'
    if ($def) {
        if ($def.by -eq 'name' -and $def.value) { $nm = [string]$def.value } elseif ($def.by2 -eq 'name' -and $def.value2) { $nm = [string]$def.value2 }
        $b = $null; try { $b = Find-Control $scope 'BTN_ITEM_DEL' } catch { $b = $null }
        if ($b) { return $b }
    }
    $c = New-Object System.Windows.Automation.PropertyCondition($AE::NameProperty, $nm, [System.Windows.Automation.PropertyConditionFlags]::IgnoreCase)
    $first = $null
    foreach ($b in $scope.FindAll($TS::Descendants, $c)) {
        try { if (-not $first) { $first = $b }; if (-not $b.Current.IsOffscreen -and $b.Current.ControlType.ProgrammaticName -eq 'ControlType.Button') { return $b } } catch { }
    }
    return $first
}
# 由 SUBEQPID 取 chamber 字母：NISACVD-B03A → A；和 EQPID 相同（沒有尾碼）就回 ''
function Get-ChamberOf([string]$sub, [string]$eqp) {
    $s = ([string]$sub).Trim()
    if (-not $s) { return '' }
    if ($eqp -and $s.ToUpper().StartsWith($eqp.Trim().ToUpper())) { $s = $s.Substring($eqp.Trim().Length) }
    elseif ($s -match '^(.*?)([A-Za-z]+)$' -and $s -match '-B\d+') { $s = $Matches[2] }
    $s = $s.Trim(' ', '_', '-')
    if ($s -match '^[A-Za-z]{1,3}$') { return $s.ToUpper() }
    return ''
}
# 勾一個 REMOVE 格：先找格子裡的 CheckBox（TogglePattern），沒有就點格子中心；回傳 $true / $false / $null（讀不到狀態）
function Tick-RemoveCell($cell) {
    if (-not $cell) { return $null }
    $targets = @($cell)
    try { foreach ($cb in $cell.FindAll($TS::Descendants, (New-Object System.Windows.Automation.PropertyCondition($AE::ControlTypeProperty, [System.Windows.Automation.ControlType]::CheckBox)))) { $targets = @($cb) + $targets } } catch { }
    foreach ($t in $targets) {
        $tp = $null
        try {
            if ($t.TryGetCurrentPattern([System.Windows.Automation.TogglePattern]::Pattern, [ref]$tp)) {
                if ($tp.Current.ToggleState.ToString() -ne 'On') { $tp.Toggle(); Start-Sleep -Milliseconds 250 }
                if ($tp.Current.ToggleState.ToString() -eq 'On') { return $true }
                # Toggle 沒生效：改用滑鼠點
                $pt = Get-Center $t; if ($pt) { Click-Point $pt $t; Start-Sleep -Milliseconds 300 }
                return ($tp.Current.ToggleState.ToString() -eq 'On')
            }
        } catch { }
    }
    $pt = Get-Center $cell
    if (-not $pt) { return $false }
    Click-Point $pt $cell; Start-Sleep -Milliseconds 300
    return $null
}
# KEEP_CHAMBERS（例如 'A'）：APPLY 之後把 NPW MONITOR ITEM INFO 表格裡 chamber 不在名單的列 REMOVE 打勾 → DEL，再核對剩下的列
function Remove-UnwantedItems($scope, $a, [string]$mode = 'del') {
    $keep = ([string]$a['KEEP_CHAMBERS']).Trim().ToUpper()
    if (-not $keep) { return }
    $keepList = @($keep.ToCharArray() | ForEach-Object { [string]$_ })
    $eqp = [string]$a['EQPID']
    $ig = $App.itemGrid
    $subCol = $(if ($ig -and $ig.subEqpColumn) { [string]$ig.subEqpColumn } else { 'SUBEQPID' })
    $rmCol = $(if ($ig -and $ig.removeColumn) { [string]$ig.removeColumn } else { 'REMOVE' })
    $waitSec = $(if ($ig -and $ig.waitSeconds) { [int]$ig.waitSeconds } else { 10 })
    Log ("只保留 chamber " + ($keepList -join '/') + "：在 NPW MONITOR ITEM INFO 把其他 chamber 的列" + $(if ($mode -eq 'tick') { ' REMOVE 打勾（延測細項頁，不按 DEL）' } else { ' DEL 掉' }))
    $grid = $null
    $until = (Get-Date).AddSeconds($waitSec)
    while (-not $grid -and (Get-Date) -lt $until) { $grid = Find-ItemGrid $scope; if (-not $grid) { Start-Sleep -Milliseconds 500 } }
    if (-not $grid) { throw "APPLY 之後找不到 NPW MONITOR ITEM INFO 表格（標題要含 $subCol 與 $rmCol），無法只留 chamber $keep；請把第二頁截圖與 Inspect 的 AutomationId 給我" }
    # Get-GridHeaders / Get-GridRows 用 ,$x 回傳整個陣列，外面不能再包 @()（會變成巢狀陣列、所有列黏成一列）
    $headers = Get-GridHeaders $grid; if ($null -eq $headers) { $headers = @() }
    $si = -1; $ri = -1
    for ($i = 0; $i -lt $headers.Count; $i++) {
        $h = ([string]$headers[$i]).Trim().ToUpper()
        if ($si -lt 0 -and $h -eq $subCol.ToUpper()) { $si = $i }
        if ($ri -lt 0 -and $h -eq $rmCol.ToUpper()) { $ri = $i }
    }
    # 表格有 44 欄、逐格讀很慢：標題找得到 SUBEQPID 就只讀到那一欄的下一欄
    $readCols = 0; if ($si -ge 0) { $readCols = [Math]::Max($si, $ri) + 2 }
    $rows = Get-GridRows $grid $readCols; if ($null -eq $rows) { $rows = @() }
    $gp0 = Get-GridPattern $grid
    $colCount = $(if ($gp0) { [int]$gp0.Current.ColumnCount } else { 0 })
    Log ("MONITOR ITEM 共 " + $rows.Count + " 列、" + $colCount + " 欄（標題 " + $headers.Count + " 個）；欄位：" + ($headers -join ' | '))
    if ($rows.Count -eq 0) { Log 'MONITOR ITEM 表格沒有任何列，略過' 'Yellow'; return }
    # 標題數和欄數可能差一（第 0 欄 SYSID 是隱藏欄、沒有標題），所以用第一列的內容核對：
    # SUBEQPID 欄 = 內容以 EQPID 開頭（NISACVD-B03A）；REMOVE 欄 = 格子裡有 CheckBox
    $r0 = $rows[0]
    $isSub = { param($t) $t = ([string]$t).Trim(); ($eqp -and $t.ToUpper().StartsWith($eqp.Trim().ToUpper())) -or ($t -match '^[A-Z0-9]+-B\d+[A-Z]{0,3}$') }
    if ($si -lt 0 -or -not (& $isSub $r0.Cells[$si])) {
        $found = -1
        for ($c = 0; $c -lt $r0.Cells.Count; $c++) { if (& $isSub $r0.Cells[$c]) { $found = $c; break } }
        if ($found -ge 0) { Log ("  $subCol 欄依標題是第 " + $si + " 欄，但內容不符；改用第一列內容判定為第 " + $found + " 欄") 'Yellow'; $si = $found }
        elseif ($si -lt 0) { throw ("NPW MONITOR ITEM INFO 表格找不到 $subCol 欄（欄位：" + ($headers -join ' | ') + "；第一列：" + ($r0.Cells -join ' | ') + "）") }
        else { Log ("  $subCol 欄（第 " + $si + " 欄）內容「" + $r0.Cells[$si] + "」不像 SUBEQPID，仍照標題位置處理") 'Yellow' }
    }
    $hasCheck = { param($cell) if (-not $cell) { return $false }; try { return ($cell.FindAll($TS::Descendants, (New-Object System.Windows.Automation.PropertyCondition($AE::ControlTypeProperty, [System.Windows.Automation.ControlType]::CheckBox))).Count -gt 0) } catch { return $false } }
    $riOk = $false
    if ($ri -ge 0 -and $gp0) { $c0 = $null; try { $c0 = $gp0.GetItem($r0.Index, $ri) } catch { }; $riOk = (& $hasCheck $c0) }
    if (-not $riOk -and $gp0) {
        for ($c = 0; $c -lt $colCount -and $c -lt 6; $c++) { $cc = $null; try { $cc = $gp0.GetItem($r0.Index, $c) } catch { }; if (& $hasCheck $cc) { if ($c -ne $ri) { Log ("  $rmCol 欄改用第一列有勾選框的第 " + $c + " 欄") 'Yellow' }; $ri = $c; $riOk = $true; break } }
    }
    if ($ri -lt 0) { Log "表格沒有 $rmCol 欄，改點每列第一格" 'Yellow'; $ri = 0 }
    Log ("  $subCol = 第 " + $si + " 欄、" + $rmCol + " = 第 " + $ri + " 欄" + $(if ($riOk) { '（有勾選框）' } else { '（格子裡沒看到勾選框，會點格子）' }))
    $drop = @(); $stay = @()
    foreach ($r in $rows) {
        $ch = Get-ChamberOf ([string]$r.Cells[$si]) $eqp
        Log ("  第 " + ($r.Index + 1) + " 列：" + ($r.Cells -join ' | ') + "  → chamber " + $(if ($ch) { $ch } else { '（無）' }))
        if ($ch -and -not ($keepList -contains $ch)) { $drop += $r } else { $stay += $r }
    }
    if ($drop.Count -eq 0) { Log '沒有要移除的列' 'Yellow'; return }
    if ($stay.Count -eq 0) { throw "表格裡沒有任何 chamber $keep 的列（全部都會被移除），停止；請確認測項名稱 / SUBEQPID" }
    if ($DryRun) { Log ("[DryRun] 會移除 " + $drop.Count + " 列：" + (($drop | ForEach-Object { $_.Cells[$si] }) -join ' / ')) 'Yellow'; return }
    $del = $null
    if ($mode -ne 'tick') { $del = Find-ItemDelButton $scope; if (-not $del) { throw '找不到 NPW MONITOR ITEM INFO 的 DEL 按鈕' } }
    $gp = Get-GridPattern $grid
    foreach ($r in $drop) {
        $cell = $null
        try { if ($gp) { $cell = $gp.GetItem($r.Index, $ri) } } catch { }
        if (-not $cell) { $cell = $r.First }
        $ok = Tick-RemoveCell $cell
        $msg = "  REMOVE 第 " + ($r.Index + 1) + " 列（" + $r.Cells[$si] + "）"
        if ($ok -eq $true) { Log ($msg + ' 已勾') } elseif ($ok -eq $false) { throw ($msg + ' 勾不起來（REMOVE 格不在畫面上或不接受點選）') } else { Log ($msg + ' 已點，讀不到勾選狀態' + $(if ($mode -eq 'tick') { '' } else { '，DEL 後核對列數' })) 'Yellow' }
    }
    if ($mode -eq 'tick') { Log ("  已把 " + $drop.Count + " 列 REMOVE 打勾，留下 " + $stay.Count + " 列（由 CONFIRM 生效）"); return }   # 延測細項頁：只打勾，呼叫端按 CONFIRM
    $before = $rows.Count
    Log "DEL（目前 $before 列，預計移除 $($drop.Count) 列）"
    Invoke-Element $del
    Start-Sleep -Milliseconds 700
    $dlg = Wait-ResultDialog $scope 2
    if (-not $dlg.None) { Log "DEL 後訊息：$($dlg.Message)"; if (-not $dlg.Ok) { throw "DEL 失敗：$($dlg.Message)" } }
    $want = $before - $drop.Count
    $until = (Get-Date).AddSeconds($waitSec)
    while ((Get-Date) -lt $until) { $grid2 = Find-ItemGrid $scope; if ($grid2 -and (Get-GridRowCount $grid2) -le $want) { $grid = $grid2; break }; Start-Sleep -Milliseconds 400 }
    $after = Get-GridRows $grid $readCols; if ($null -eq $after) { $after = @() }
    $left = @(); $bad = @()
    foreach ($r in $after) { $ch = Get-ChamberOf ([string]$r.Cells[$si]) $eqp; $left += $r.Cells[$si]; if ($ch -and -not ($keepList -contains $ch)) { $bad += $r.Cells[$si] } }
    Log ("DEL 之後剩 " + $after.Count + " 列：" + ($left -join ' / '))
    if ($after.Count -eq 0) { throw 'DEL 之後 MONITOR ITEM 表格變成 0 列（要留的列也被移掉了），停止；請在 iAUTO 取消這一頁' }
    if ($bad.Count -gt 0) { throw ("DEL 之後仍有不該留的 chamber：" + ($bad -join ' / ') + "，停止；請在 iAUTO 取消這一頁並把畫面截圖給我") }
    $missing = @($keepList | Where-Object { $k = $_; -not (@($after | Where-Object { (Get-ChamberOf ([string]$_.Cells[$si]) $eqp) -eq $k }).Count -gt 0) })
    if ($missing.Count -gt 0) { Log ("要留的 chamber " + ($missing -join '/') + " 在表格裡找不到對應列（可能本來就沒有）") 'Yellow' }
}
# 依 MONITOR ITEM NAME 在 NPW MONITOR ITEM INFO 表格把指定的列 REMOVE 打勾（$names 以 , 分隔，可用 * 萬用字元；大小寫不分）。
# mode = 'del'：打勾後按 DEL 並核對列數（加測第二頁，例如 USG50 把 THICKNESS 刪掉）；
# mode = 'tick'：只打勾、不按 DEL，由呼叫端按 CONFIRM（延測細項頁，例如 USG50 把 PARTICLE 的 REMOVE 勾起來）
function Remove-ItemsByName($scope, [string]$names, [string]$mode) {
    $pats = @(([string]$names).Split(',') | ForEach-Object { $_.Trim().ToUpper() } | Where-Object { $_ })
    if ($pats.Count -eq 0) { return }
    $ig = $App.itemGrid
    $rmCol = $(if ($ig -and $ig.removeColumn) { [string]$ig.removeColumn } else { 'REMOVE' })
    $nmCol = $(if ($ig -and $ig.nameColumn) { [string]$ig.nameColumn } else { 'MONITOR ITEM NAME' })
    $waitSec = $(if ($ig -and $ig.waitSeconds) { [int]$ig.waitSeconds } else { 10 })
    Log ("MONITOR ITEM " + $(if ($mode -eq 'del') { 'DEL' } else { 'REMOVE 打勾' }) + "：" + ($pats -join ' / '))
    $grid = $null
    $until = (Get-Date).AddSeconds($waitSec)
    while (-not $grid -and (Get-Date) -lt $until) { $grid = Find-ItemGrid $scope; if (-not $grid) { Start-Sleep -Milliseconds 500 } }
    if (-not $grid) { throw "找不到 NPW MONITOR ITEM INFO 表格（標題要含 $nmCol 與 $rmCol），無法處理 MONITOR ITEM $names；請把畫面截圖與 Inspect 結果給我" }
    $headers = Get-GridHeaders $grid; if ($null -eq $headers) { $headers = @() }
    $gp = Get-GridPattern $grid
    $colCount = $(if ($gp) { [int]$gp.Current.ColumnCount } else { 0 })
    # 名稱欄：先依標題找，標題數和欄數可能差一（第 0 欄 SYSID 隱藏、沒有標題），所以在該欄和下一欄之間挑「有列符合名單」的那一欄
    $hi = -1; $ri = -1
    for ($i = 0; $i -lt $headers.Count; $i++) {
        $h = ([string]$headers[$i]).Trim().ToUpper()
        if ($hi -lt 0 -and $h -eq $nmCol.ToUpper()) { $hi = $i }
        if ($ri -lt 0 -and $h -eq $rmCol.ToUpper()) { $ri = $i }
    }
    # 表格有 44 欄、逐格讀要 20 秒：標題找得到就只讀到名稱欄的下一欄（含 REMOVE 欄），找不到才整列讀
    $readCols = 0; if ($hi -ge 0) { $readCols = [Math]::Max($hi, $ri) + 2 }
    $rows = Get-GridRows $grid $readCols; if ($null -eq $rows) { $rows = @() }
    Log ("MONITOR ITEM 共 " + $rows.Count + " 列、" + $colCount + " 欄（標題 " + $headers.Count + " 個" + $(if ($readCols -gt 0) { "，只讀前 $readCols 欄" } else { '' }) + "）；欄位：" + ($headers -join ' | '))
    if ($rows.Count -eq 0) { throw 'NPW MONITOR ITEM INFO 表格沒有任何列' }
    foreach ($r in $rows) { Log ("  第 " + ($r.Index + 1) + " 列：" + ($r.Cells -join ' | ')) }
    $match = { param($t) $t = ([string]$t).Trim().ToUpper(); foreach ($p in $pats) { if ($t -eq $p) { return $true }; if ($p -match '\*' -and $t -like $p) { return $true } }; return $false }
    $ni = -1
    $cands = @(); if ($hi -ge 0) { $cands += $hi; $cands += ($hi + 1) }
    $cands += (0..([Math]::Max($rows[0].Cells.Count - 1, 0)))
    foreach ($c in $cands) {
        if ($c -lt 0 -or $c -ge $rows[0].Cells.Count) { continue }
        $hit = $false; foreach ($r in $rows) { if (& $match $r.Cells[$c]) { $hit = $true; break } }
        if ($hit) { $ni = $c; break }
    }
    if ($ni -lt 0) { throw ("NPW MONITOR ITEM INFO 沒有任何列的 $nmCol 符合「$names」（列內容見上方紀錄），停止；請確認網頁對照設定") }
    if ($hi -ge 0 -and $ni -ne $hi) { Log ("  $nmCol 欄依標題是第 $hi 欄，依內容判定為第 $ni 欄") 'Yellow' }
    $hasCheck = { param($cell) if (-not $cell) { return $false }; try { return ($cell.FindAll($TS::Descendants, (New-Object System.Windows.Automation.PropertyCondition($AE::ControlTypeProperty, [System.Windows.Automation.ControlType]::CheckBox))).Count -gt 0) } catch { return $false } }
    $riOk = $false
    if ($ri -ge 0 -and $gp) { $c0 = $null; try { $c0 = $gp.GetItem($rows[0].Index, $ri) } catch { }; $riOk = (& $hasCheck $c0) }
    if (-not $riOk -and $gp) {
        for ($c = 0; $c -lt $colCount -and $c -lt 6; $c++) { $cc = $null; try { $cc = $gp.GetItem($rows[0].Index, $c) } catch { }; if (& $hasCheck $cc) { if ($c -ne $ri) { Log ("  $rmCol 欄改用第一列有勾選框的第 " + $c + " 欄") 'Yellow' }; $ri = $c; $riOk = $true; break } }
    }
    if ($ri -lt 0) { Log "表格沒有 $rmCol 欄，改點每列第一格" 'Yellow'; $ri = 0 }
    $drop = @(); $stay = @()
    foreach ($r in $rows) { if (& $match $r.Cells[$ni]) { $drop += $r } else { $stay += $r } }
    Log ("  要處理 " + $drop.Count + " 列：" + (($drop | ForEach-Object { $_.Cells[$ni] }) -join ' / ') + "；留下 " + $stay.Count + " 列：" + (($stay | ForEach-Object { $_.Cells[$ni] }) -join ' / '))
    if ($stay.Count -eq 0) { throw "表格裡每一列都符合「$names」（全部都會被移除），停止；請確認網頁對照設定" }
    if ($DryRun) { Log ("[DryRun] 會" + $(if ($mode -eq 'del') { 'DEL' } else { 'REMOVE 打勾' }) + " " + $drop.Count + " 列") 'Yellow'; return }
    foreach ($r in $drop) {
        $cell = $null
        try { if ($gp) { $cell = $gp.GetItem($r.Index, $ri) } } catch { }
        if (-not $cell) { $cell = $r.First }
        $ok = Tick-RemoveCell $cell
        $msg = "  REMOVE 第 " + ($r.Index + 1) + " 列（" + $r.Cells[$ni] + "）"
        if ($ok -eq $true) { Log ($msg + ' 已勾') } elseif ($ok -eq $false) { throw ($msg + ' 勾不起來（REMOVE 格不在畫面上或不接受點選）') } else { Log ($msg + ' 已點，讀不到勾選狀態') 'Yellow' }
    }
    if ($mode -ne 'del') { return }
    $del = Find-ItemDelButton $scope
    if (-not $del) { throw '找不到 NPW MONITOR ITEM INFO 的 DEL 按鈕' }
    $before = $rows.Count
    Log "DEL（目前 $before 列，預計移除 $($drop.Count) 列）"
    Invoke-Element $del
    Start-Sleep -Milliseconds 700
    $dlg = Wait-ResultDialog $scope 2
    if (-not $dlg.None) { Log "DEL 後訊息：$($dlg.Message)"; if (-not $dlg.Ok) { throw "DEL 失敗：$($dlg.Message)" } }
    $want = $before - $drop.Count
    $until = (Get-Date).AddSeconds($waitSec)
    while ((Get-Date) -lt $until) { $grid2 = Find-ItemGrid $scope; if ($grid2 -and (Get-GridRowCount $grid2) -le $want) { $grid = $grid2; break }; Start-Sleep -Milliseconds 400 }
    $after = Get-GridRows $grid $readCols; if ($null -eq $after) { $after = @() }
    $bad = @($after | Where-Object { & $match $_.Cells[$ni] } | ForEach-Object { $_.Cells[$ni] })
    Log ("DEL 之後剩 " + $after.Count + " 列：" + (($after | ForEach-Object { $_.Cells[$ni] }) -join ' / '))
    if ($after.Count -eq 0) { throw 'DEL 之後 MONITOR ITEM 表格變成 0 列（要留的列也被移掉了），停止；請在 iAUTO 取消這一頁' }
    if ($bad.Count -gt 0) { throw ("DEL 之後仍有該移除的列：" + ($bad -join ' / ') + "，停止；請在 iAUTO 取消這一頁並把畫面截圖給我") }
}
# 延測：在 Create NC Action 表格雙擊剛加入的那一列開細項頁（和加測第二頁同一個畫面），把 REMOVE_ITEMS 的 MONITOR ITEM 列 REMOVE 打勾，再 CONFIRM 回第一頁
function Edit-ActionRowItems($scope, $grid, $row, [int]$col, [string]$key, [string]$names, $a = $null) {
    $wait = [int]$App.subForm.waitSeconds; if ($wait -le 0) { $wait = 15 }
    Log "雙擊 Create NC Action 第 $($row.Index + 1) 列（$key）開細項頁"
    $opened = $false
    for ($try = 1; $try -le 2 -and -not $opened; $try++) {
        $cell = Get-GridCell $grid $row $col
        try { $sp = $null; if ($cell -and $cell.TryGetCurrentPattern([System.Windows.Automation.ScrollItemPattern]::Pattern, [ref]$sp)) { $sp.ScrollIntoView(); Start-Sleep -Milliseconds 200 } } catch { }
        $pt = $null; if ($cell) { $pt = Get-Center $cell }
        if (-not $pt -and $row.First) { $pt = Get-Center $row.First }
        if (-not $pt) { throw "Create NC Action 第 $($row.Index + 1) 列不在畫面上，無法雙擊" }
        Check-Cancel
        DoubleClick-Point $pt $cell
        $opened = [bool](Wait-Control $scope 'BTN_CONFIRM' $wait)
        if (-not $opened) { Log "  雙擊後沒開出細項頁（找不到 CONFIRM），再試一次" 'Yellow'; $col = 0 }
    }
    if (-not $opened) { throw '雙擊 Create NC Action 的列之後沒有開出細項頁（找不到 CONFIRM 按鈕）' }
    Log '細項頁已開啟'
    try {
        if ($names) { Remove-ItemsByName $scope $names 'tick' }
        if ($a -and [string]$a['KEEP_CHAMBERS']) { Remove-UnwantedItems $scope $a 'tick' }
        $confirm = Find-Control $scope 'BTN_CONFIRM'
        if (-not $confirm) { throw '找不到細項頁 CONFIRM 按鈕' }
        Check-Cancel
        Log 'CONFIRM'
        Invoke-Element $confirm
        Start-Sleep -Milliseconds 600
        $dlg = Wait-ResultDialog $scope 2
        if (-not $dlg.None) { Log "CONFIRM 後訊息：$($dlg.Message)"; if (-not $dlg.Ok) { throw "細項頁 CONFIRM 失敗：$($dlg.Message)" } }
        $back = Wait-Control $scope 'BTN_ADD_ACTION' $wait
        if (-not $back) { throw 'CONFIRM 之後沒有回到第一頁（找不到 ADD ACTION 按鈕）' }
        Log '已回到第一頁'
    } catch {
        # 細項頁出錯：先按 CANCEL 關掉，不然下一筆工作會卡在這一頁
        try { $cancel = Find-Control $scope 'BTN_SF_CANCEL'; if ($cancel -and -not $cancel.Current.IsOffscreen) { Log '細項頁出錯，按 CANCEL 關掉' 'Yellow'; Invoke-Element $cancel; Start-Sleep -Milliseconds 600 } } catch { }
        throw
    }
}

# 第一頁 RESET（確認視窗按 YES），並等 Create NC Action 清空
function Invoke-Reset($scope) {
    $rst = Find-Control $scope 'BTN_RESET'
    if (-not $rst) { throw '找不到 RESET 按鈕' }
    Log 'RESET（確認視窗按 YES）'
    Invoke-Element $rst; Start-Sleep -Milliseconds 800
    $d = Wait-ResultDialog $scope 2
    if (-not $d.None) { Log "RESET 後訊息：$($d.Message)" }
    $g = Find-Control $scope 'ACTION_GRID'
    if ($g) {
        $until = (Get-Date).AddSeconds(5)
        while ((Get-Date) -lt $until -and (Get-GridRowCount $g) -gt 0) { Start-Sleep -Milliseconds 300 }
        $n = Get-GridRowCount $g
        if ($n -gt 0) { throw "RESET 之後 Create NC Action 仍有 $n 列，請先手動清除再送" }
    }
}
# 第二頁出錯之後回到第一頁：第二頁還開著就按 CANCEL，回到第一頁後 RESET
function Recover-ToFirstPage($scope) {
    $apply = $null
    try { $apply = Find-Control $scope 'BTN_APPLY'; if ($apply -and $apply.Current.IsOffscreen) { $apply = $null } } catch { $apply = $null }
    if ($apply) {
        $cancel = Find-Control $scope 'BTN_SF_CANCEL'
        if ($cancel) {
            Log '第二頁 CANCEL'
            Invoke-Element $cancel; Start-Sleep -Milliseconds 600
            $d = Wait-ResultDialog $scope 1
            if (-not $d.None) { Log "CANCEL 後訊息：$($d.Message)" }
        } else { Log '找不到第二頁 CANCEL 按鈕' 'Yellow' }
    }
    $back = Wait-Control $scope 'BTN_ADD_ACTION' 10
    if (-not $back) { throw '回不到第一頁（找不到 ADD ACTION 按鈕），請手動關掉第二頁' }
    Invoke-Reset $scope
}

# 加測第二頁：ADD → EQPID / MONITOR NAME … → APPLY → ScheduleTask / COMMENT … → CONFIRM
function Fill-SubForm($scope, $a) {
    $sf = $App.subForm
    $wait = [int]$sf.waitSeconds
    $dlg0 = Wait-ResultDialog $scope 1
    if (-not $dlg0.None) { Log "ADD ACTION 後訊息：$($dlg0.Message)"; if (-not $dlg0.Ok) { throw "ADD ACTION 失敗：$($dlg0.Message)" } }
    $ready = Wait-Control $scope 'BTN_APPLY' $wait
    if (-not $ready) { throw 'ADD ACTION 之後等不到第二頁（找不到 APPLY 按鈕）' }
    Log '第二頁已開啟'
    if ($sf.radio) { Log "選取第二頁模式 = $($sf.radio)"; if (-not $DryRun) { Select-Radio $scope $sf.radio } }
    foreach ($fld in $sf.beforeApply.Split(',')) { $fld = $fld.Trim(); if ($fld) { Set-FieldValue $scope $fld ([string]$a[$fld]) } }
    $apply = Find-Control $scope 'BTN_APPLY'
    if (-not $apply) { throw '找不到 APPLY 按鈕' }
    if ($DryRun) {
        foreach ($fld in $sf.afterApply.Split(',')) { $fld = $fld.Trim(); if (-not $fld -or -not $a[$fld]) { continue }; $el = Find-Control $scope $fld; Log ("[DryRun] 欄位 $fld = $($a[$fld]) → " + $(if ($el) { '找到控制項' } else { '找不到控制項' })) $(if ($el) { 'Gray' } else { 'Yellow' }) }
        if ([string]$a['KEEP_CHAMBERS']) { Log "[DryRun] KEEP_CHAMBERS = $($a['KEEP_CHAMBERS'])：APPLY 後會把其他 chamber 的 MONITOR ITEM 列 DEL 掉（DryRun 不按 APPLY，略過）" 'Yellow' }
        if ([string]$a['DEL_ITEMS']) { Log "[DryRun] DEL_ITEMS = $($a['DEL_ITEMS'])：APPLY 後會把這些 MONITOR ITEM 列 DEL 掉（DryRun 不按 APPLY，略過）" 'Yellow' }
        $cancel = Find-Control $scope 'BTN_SF_CANCEL'
        if ($cancel) { Log '[DryRun] 第二頁 CANCEL' 'Yellow'; Invoke-Element $cancel; Start-Sleep -Milliseconds 600 } else { Log '[DryRun] 找不到第二頁 CANCEL，請手動關閉' 'Yellow' }
        return
    }
    Check-Cancel
    Log 'APPLY'
    Invoke-Element $apply
    Start-Sleep -Milliseconds ([int]$sf.applyWaitMs)
    $dlg = Wait-ResultDialog $scope 1
    if (-not $dlg.None) { Log "APPLY 後訊息：$($dlg.Message)"; if (-not $dlg.Ok) { throw "APPLY 失敗：$($dlg.Message)" } }
    # 組合測項（例如 DAILY_AB_PA）只要其中一個 chamber：把其他 chamber 的 MONITOR ITEM 列 DEL 掉
    Remove-UnwantedItems $scope $a
    # DEL_ITEMS（例如 USG50 加測把 THICKNESS 拿掉）：依 MONITOR ITEM NAME 把指定的列 REMOVE 打勾 → DEL
    if ([string]$a['DEL_ITEMS']) { Remove-ItemsByName $scope ([string]$a['DEL_ITEMS']) 'del' }
    # 設定檔 <set field= value=>：APPLY 之後固定要填的值（例如 Monitor Grace Period = 120）；網頁有送同名欄位時以網頁為準
    if ($sf.set) { foreach ($x in @($sf.set)) { if ($x -and $x.field -and -not [string]$a[[string]$x.field]) { $a[[string]$x.field] = [string]$x.value } } }
    foreach ($fld in $sf.afterApply.Split(',')) { $fld = $fld.Trim(); if ($fld) { Set-FieldValue $scope $fld ([string]$a[$fld]) } }
    # CONFIRM 前再讀一次文字欄位（NEW MONITOR NAME / COMMENT…）：後面的欄位可能讓 iAUTO 把前面的值重算回去；不對就重填一次
    foreach ($fld in $sf.afterApply.Split(',')) {
        $fld = $fld.Trim(); if (-not $fld) { continue }
        $v = [string]$a[$fld]
        if ($v -eq '{clear}') { continue }
        if ($v -match '^\{(after|append)') { $v = [string]$script:ResolvedValues[$fld] }   # {after:…} 展開後的實際文字（Set-FieldValue 記下來的）
        $def = Get-ControlDef $fld; if (-not $def -or $def.type -in @('combo', 'date', 'time', 'check', 'button', 'radio') -or $def.by -eq 'radio') { continue }
        $el = Find-Control $scope $fld; if (-not $el) { continue }
        $now = [string](Get-ElementValue $el)
        if ($v) { if ($now.Trim() -eq $v.Trim()) { Log "  CONFIRM 前 $fld = $now" } else { Log "  CONFIRM 前 $fld 變成「$now」（應為 $v），重填一次" 'Yellow'; Set-EditValue $el $v; Log ("  重填後畫面值 = " + [string](Get-ElementValue $el)) } }
        else { Log "  CONFIRM 前 $fld = $now" }
    }
    # CONFIRM；被 iAUTO 擋下時，若訊息符合設定檔 <confirmFix regex= field= value=>，就把那個欄位改成指定值再 CONFIRM 一次
    # （例如「Monitor Grace Period=300,設定必須為下拉資料!!」→ Monitor Grace Period (mins) 改成 120）
    $fixes = @(); if ($sf.confirmFix) { $fixes = @($sf.confirmFix) }
    $applied = @{}
    for ($ci = 0; $ci -le $fixes.Count; $ci++) {
        $confirm = Find-Control $scope 'BTN_CONFIRM'
        if (-not $confirm) { throw '找不到第二頁 CONFIRM 按鈕' }
        Check-Cancel
        Log 'CONFIRM'
        Invoke-Element $confirm
        Start-Sleep -Milliseconds 600
        $dlg = Wait-ResultDialog $scope 2
        if ($dlg.None) { break }
        Log "CONFIRM 後訊息：$($dlg.Message)"
        if ($dlg.Ok) { break }
        $fx = $null
        foreach ($x in $fixes) { if ($x -and $x.regex -and -not $applied[[string]$x.field] -and $dlg.Message -match [string]$x.regex) { $fx = $x; break } }
        if (-not $fx) { throw "CONFIRM 失敗：$($dlg.Message)" }
        $applied[[string]$fx.field] = $true
        Log ("iAUTO 拒絕 CONFIRM → 把 " + $fx.field + " 改成 " + $fx.value + " 再 CONFIRM 一次") 'Yellow'
        Set-FieldValue $scope ([string]$fx.field) ([string]$fx.value)
        $el = Find-Control $scope ([string]$fx.field)
        if ($el -and [string]$fx.value -ne '{clear}') { $now = [string](Get-ElementValue $el); if ($now.Trim() -ne ([string]$fx.value).Trim()) { Log "  $($fx.field) 畫面值仍是「$now」，改用清單方式重填" 'Yellow'; $script:ForceStrategy = 'list'; Set-FieldValue $scope ([string]$fx.field) ([string]$fx.value) } }
    }
    $back = Wait-Control $scope 'BTN_ADD_ACTION' $wait
    if (-not $back) { throw 'CONFIRM 之後沒有回到第一頁（找不到 ADD ACTION 按鈕）' }
    Log '已回到第一頁'
}

# ---------- XFER 加測的 PORT 依 EQ 機況挑選 ----------
# NISACVD 的 XFER 測項是每個 load port 一個（…_DAILY_XFER-PORT1～4）。控片只能上非 DOWN 的 port，所以加測前向網站拿
# EQ 機況（?op=iautoportstatus，來源 GPTDB_EAS vw_eqstatus，和 EQ_status 看板同一份）：延測選到的 port 不是 DOWN 就照用；
# 是 DOWN 就改用 FREE 的（號碼小的優先），沒有 FREE 就用其他非 DOWN 的；全部 DOWN 就失敗。機況讀不到算暫時性失敗（會重排一次）
function Get-PortStates([string]$eqp) {
    $r = Web-Get 'iautoportstatus' @{ tool = $eqp }
    if (-not $r -or -not $r.ok) { throw ('網站回應不正確' + $(if ($r -and $r.error) { '：' + $r.error } else { '' })) }
    $h = @{}   # 一般 hashtable（[ordered] 的 [int] 索引是位置不是 key）
    foreach ($p in @($r.ports)) { $h[[int]$p.port] = [string]$p.state }
    return $h
}
function Select-AdhocPort([string]$eqp, [string]$mon) {
    # 回傳 @{ Name = 實際要用的 MONITOR NAME; Note = 寫進結果的說明 }
    $m = [regex]::Match($mon, '^(.*[-_]PORT)(\d+)$', 'IgnoreCase')   # ULKCVD-B01_WEEKLY_XFERX5-PA-PORT1
    if (-not $m.Success) { return @{ Name = $mon; Note = '' } }
    $cur = [int]$m.Groups[2].Value
    $states = $null
    try { $states = Get-PortStates $eqp } catch { throw "讀不到 $eqp 的 port 機況（EQ status），無法確認 PORT$cur 是否 DOWN：" + (Web-ErrorText $_) }
    $desc = (($states.Keys | Sort-Object | ForEach-Object { "PORT$_ " + $states[$_] }) -join '、')
    if ($states.Count -eq 0) { Log "機況裡沒有 $eqp 的 port 資料，照延測的 PORT$cur" 'Yellow'; return @{ Name = $mon; Note = "　PORT 機況：無資料，照用 PORT$cur" } }
    Log "port 機況：$desc"
    $curState = $(if ($states.ContainsKey($cur)) { [string]$states[$cur] } else { '' })
    if ($curState -ne 'DOWN') { return @{ Name = $mon; Note = "　PORT 機況：PORT$cur $curState（$desc）" } }
    $pick = 0
    foreach ($k in ($states.Keys | Sort-Object)) { if ([string]$states[$k] -eq 'FREE') { $pick = [int]$k; break } }
    if ($pick -eq 0) { foreach ($k in ($states.Keys | Sort-Object)) { if ([string]$states[$k] -ne 'DOWN') { $pick = [int]$k; break } } }
    if ($pick -eq 0) { throw "$eqp 的 port 全部 DOWN（$desc），控片無法上機，這筆 XFER 加測不執行；port 恢復後請在網頁重送" }
    $new = $m.Groups[1].Value + $pick
    Log "延測的 PORT$cur 是 DOWN，加測改用 PORT$pick（$($states[$pick])）：$new" 'Yellow'
    return @{ Name = $new; Note = "　PORT 機況：PORT$cur DOWN → 改用 PORT$pick $($states[$pick])（$desc）" }
}

# ---------- 執行一筆工作 ----------
function Run-Job($claim) {
    $id = $claim.Id; $job = $claim.Xml.job
    $script:LogJobId = $id; [void]$script:LogBuf.Clear()
    $script:CurrentJobId = $id
    $script:JobStart = Get-Date; $script:SubmitStarted = $false
    $data = Get-JobFields $claim.Xml
    $F = $data.Fields; $acts = $data.Actions
    $action = $job.action
    $script:HbJob = @{ id = $id; desc = ($(if ($action -eq 'adhoc') { '加測' } else { '延測' }) + " $($job.machine) / $($job.item) / $($job.date)"); since = [DateTime]::UtcNow.ToString('o') }
    Write-Heartbeat 'busy'
    $retryNo = 0; try { $retryNo = [int][string]$job.retryCount } catch { }
    Log ("開始工作 $id：$action $($job.machine) / $($job.item) / $($job.date)" + $(if ($retryNo -gt 0) { "（第 $retryNo 次自動重試）" } else { '' })) 'Cyan'
    if ($JobTimeout -gt 0) { Log "逾時上限 $JobTimeout 秒（SUBMIT 之前）" 'Gray' }
    $script:PickedNames = @()
    # 先把網頁送來的欄位印出來，缺必要欄位就直接失敗（不要按 NEW 之後才被 iAUTO 擋「Area不可為空值」）
    Log ('工作欄位：' + (($F.Keys | Sort-Object | ForEach-Object { "$_=$($F[$_])" }) -join ' | '))
    $missing = @()
    foreach ($req in @('AREA', 'EQPTYPE', 'START_DATE', 'END_DATE', 'NC_TYPE')) { if (-not [string]$F[$req]) { $missing += $req } }
    if ($missing.Count -gt 0) { throw ('這筆工作缺少必要欄位：' + ($missing -join ' / ') + '（網頁送出的內容不完整；請確認網站的 TF2_EQ2 NPW.aspx 是最新版，並把 jobs\' + $id + '.xml 的內容給我）') }
    if (-not $acts -or $acts.Count -eq 0) { throw '這筆工作沒有任何 action（機台 / 測項），不執行' }
    # 「延測 + 加測」一起送出時，加測的 MONITOR NAME 可能還是萬用字元（XFER 的 PORT 要跟延測一樣）：
    # 網頁會在加測 action 放 PORT_FROM_EXTEND = 延測工作的 id，這裡讀那筆工作的結果（延測項目：…）取實際名稱
    # 沒帶 PORT_FROM_EXTEND（例如加測是另外送的）就自己在佇列裡找同一格（機台 / 測項 / 日期）最近一筆已完成的延測。
    # 下拉清單是虛擬化的（UIA 只看得到畫面上的 20 筆左右），萬用字元在清單裡找不可靠，所以找不到延測結果就直接失敗
    $baseItem = ([string]$job.item) -replace '#.*$', ''
    foreach ($a in $acts) {
        if ($action -ne 'adhoc') { continue }
        # REQUIRE_EXTEND = 同時送出的延測工作 id（網頁「延測 + 加測」）：那筆延測完成才做加測；失敗 / 取消就不做這筆加測。
        # 還在排隊 / 執行中（延測被自動重排）→ 這筆加測當暫時性失敗重排，等延測做完
        $req = [string]$a['REQUIRE_EXTEND']
        if ($req) {
            $rq = $null
            try { $rq = Web-Get 'iautostatus' @{ id = $req } } catch { }
            if (-not $rq -or -not $rq.job) { throw "找不到對應的延測工作 $req，這筆加測不執行" }
            $rst = [string]$rq.job.state
            if ($rst -eq 'queued' -or $rst -eq 'running') { throw "延測工作 $req 還在排隊 / 執行中，等它完成後再做加測" }
            if ($rst -ne 'completed') { throw "延測工作 $req 狀態為 $rst（$($rq.job.phase) $($rq.job.error)），這筆加測不執行；延測成功後請在網頁重送加測" }
            Log "延測工作 $req 已完成，繼續做加測"
        }
        $mon = [string]$a['MONITOR_NAME']
        if ($mon -notmatch '[%*]') {
            # MONITOR NAME 已是實際名稱（例如網頁重送時帶回上次選到的 PORT），但 NEW MONITOR NAME 的 {after:…} anchor 還是萬用字元 → 換成實際名稱
            $nm0 = [string]$a['NEW_MONITOR_NAME']
            if ($nm0 -match '^\{after:(.*?)\}(.*)$' -and $Matches[1] -match '[%*]') { $a['NEW_MONITOR_NAME'] = '{after:' + $mon + '}' + $Matches[2]; Log "  NEW MONITOR NAME 規則 $nm0 的 anchor 含萬用字元，改為 $($a['NEW_MONITOR_NAME'])" }
            continue
        }
        $ref = [string]$a['PORT_FROM_EXTEND']
        $refJob = $null
        if ($ref) {
            # 向網站查那筆延測工作（iautostatus 與網頁徽章用的是同一個端點）
            try { $rr = Web-Get 'iautostatus' @{ id = $ref }; if ($rr -and $rr.job) { $refJob = [pscustomobject]@{ job = $rr.job } } } catch { }
            if (-not $refJob) { throw "找不到對應的延測工作 $ref，無法決定加測的 PORT（MONITOR NAME $mon）" }
            $st = [string]$refJob.job.state
            # 延測被自動重排（還在排隊 / 執行中）→ 這筆加測也當暫時性失敗重排，等延測重試完再做
            if ($st -eq 'queued' -or $st -eq 'running') { throw "延測工作 $ref 還在排隊 / 執行中（$st：$($refJob.job.phase)），等它完成後再做加測" }
            if ($st -ne 'completed') { throw "延測工作 $ref 狀態為 $st（$($refJob.job.phase) $($refJob.job.error)），加測的 PORT 無法決定，這筆加測不執行；延測成功後請在網頁重送加測" }
        } else {
            $best = $null; $bestT = [DateTime]::MinValue
            # 向網站要最近 21 天的工作清單（沒有 fields / actions，但有機台 / 測項 / 日期 / 狀態 / phase，夠用）
            $recent = @()
            try { $rr = Web-Get 'iautojobs' @{ days = 21 }; if ($rr -and $rr.jobs) { $recent = @($rr.jobs) } } catch { Log ('讀取工作清單失敗：' + (Web-ErrorText $_)) 'Yellow' }
            # NOTE: PowerShell variable names are case-insensitive: never use $f here, it would overwrite $F (the job fields)
            foreach ($j0 in $recent) {
                try {
                    if ([string]$j0.action -ne 'extend' -or [string]$j0.state -ne 'completed') { continue }
                    if ([string]$j0.machine -ne [string]$job.machine -or [string]$j0.date -ne [string]$job.date) { continue }
                    if ((([string]$j0.item) -replace '#.*$', '') -ne $baseItem) { continue }
                    if ([string]$j0.phase -notmatch '延測項目：') { continue }
                    $t = [DateTime]::MinValue; try { $t = [DateTime]::Parse([string]$j0.updatedUtc) } catch { }
                    if ($t -gt $bestT) { $bestT = $t; $best = [pscustomobject]@{ job = $j0 }; $ref = [string]$j0.id }
                } catch { }
            }
            if (-not $best) { throw "加測 MONITOR NAME「$mon」含萬用字元（PORT 要跟延測一樣），但佇列裡找不到這一格（$($job.machine) / $baseItem / $($job.date)）已完成的延測工作；請先做延測，或在網頁選「延測 + 加測」一起送" }
            $refJob = $best
            Log "沒帶 PORT_FROM_EXTEND，自動找到同一格的延測工作 $ref（$bestT）"
        }
        $ph = [string]$refJob.job.phase
        $m = [regex]::Match($ph, '延測項目：([^\s　]+)')
        if (-not $m.Success) { throw "延測工作 $ref 已完成，但結果裡沒有「延測項目」，加測的 PORT 無法決定（$ph）" }
        $picked = $m.Groups[1].Value.Split('/')[0].Trim()
        Log "加測 MONITOR NAME「$mon」→ 取延測工作 $ref 選到的「$picked」"
        $a['MONITOR_NAME'] = $picked
        # NEW MONITOR NAME 的 {after:測項} anchor 也還是萬用字元 → 換成實際名稱（例如 {after:%_DAILY_XFER-PORT%}A → {after:NISACVD-B02_DAILY_XFER-PORT1}A）
        $nm = [string]$a['NEW_MONITOR_NAME']
        if ($nm -and $nm.Contains('{after:' + $mon + '}')) { $a['NEW_MONITOR_NAME'] = $nm.Replace('{after:' + $mon + '}', '{after:' + $picked + '}'); Log "  NEW MONITOR NAME 規則改為 $($a['NEW_MONITOR_NAME'])" }
    }
    # XFER 加測（…_XFER-PORTn）：依 EQ 機況確認 port 不是 DOWN，是的話換 port（見 Select-AdhocPort）
    $script:PortNote = ''
    if ($action -eq 'adhoc' -and -not $DryRun) {
        foreach ($a in $acts) {
            $mon0 = [string]$a['MONITOR_NAME']
            if ($mon0 -notmatch '[-_]PORT\d+$') { continue }
            Update-Job $id 'running' '讀取 port 機況（EQ status）' ''
            $sel = Select-AdhocPort ([string]$a['EQPID']) $mon0
            $script:PortNote = [string]$sel.Note
            if ($sel.Name -ne $mon0) {
                $a['MONITOR_NAME'] = [string]$sel.Name
                $nm2 = [string]$a['NEW_MONITOR_NAME']
                if ($nm2 -and $nm2.Contains('{after:' + $mon0 + '}')) { $a['NEW_MONITOR_NAME'] = $nm2.Replace('{after:' + $mon0 + '}', '{after:' + [string]$sel.Name + '}'); Log "  NEW MONITOR NAME 規則改為 $($a['NEW_MONITOR_NAME'])" }
            }
        }
    }
    Update-Job $id 'running' '背景工具已接手，尋找 iAUTO 視窗' ''

    $win = Find-MainWindow
    if (-not $win -and $App.exePath) { Log "啟動 iAUTO：$($App.exePath)"; Start-Process $App.exePath | Out-Null; $until = (Get-Date).AddSeconds(60); while (-not $win -and (Get-Date) -lt $until) { Start-Sleep 2; $win = Find-MainWindow } }
    if (-not $win) { throw '找不到 iAUTO User Interface 視窗，請先開啟並登入 iAUTO' }
    $script:MainWin = $win
    # 使用者還在操作電腦時先不要動（會點歪、鍵盤會打到別的視窗）：等閒置 3 秒再開始，最多等 60 秒（背景模式不用）
    if (-not $Background -and (Get-UserIdleMs) -lt 3000) { Log '使用者正在操作電腦，等停下 3 秒再開始（最多等 60 秒）…' 'Yellow'; Wait-UserIdle 3000 60 }
    if ($Background) { Log '背景模式：用視窗訊息操作 iAUTO，不搶前景、不動滑鼠鍵盤' 'Gray'; $script:BgFocus = $null }
    Bring-ToFront $win
    # Caps Lock 開著時 SendKeys 打出來的字母大小寫會反過來（COMMENT 變成 dOWN MONITOR）：先關掉，工作結束再還原（背景模式送的是字元本身，不受影響）
    try {
        if (-not $Background -and [System.Console]::CapsLock) {
            $script:CapsLockRestore = $true
            if (Set-CapsLock $false) { Log 'Caps Lock 是開的，先關掉（工作結束會還原）' 'Yellow' }
            else { Log 'Caps Lock 是開的，但關不掉（打出來的字母大小寫會反過來）' 'Yellow' }
        }
    } catch { }

    # stage 可以整體一個值（<stage>full</stage>）或分別設定（<stage extend="full" adhoc="firstPage" />）
    $stageNode = $App.stage
    $stage = ''
    if ($stageNode -is [string]) { $stage = $stageNode } elseif ($stageNode) { $stage = [string]$stageNode.$action; if (-not $stage) { $stage = [string]$stageNode.InnerText } }
    $stage = $stage.Trim(); if (-not $stage) { $stage = 'full' }
    Log "階段設定：$stage" 'Gray'
    $menuPath = if ($action -eq 'adhoc') { $App.menu.adhoc } else { $App.menu.extend }
    $formRx = if ($action -eq 'adhoc') { $App.formTitleRegex.adhoc } else { $App.formTitleRegex.extend }
    # 上一筆失敗 / 中止可能把第二頁留在畫面上：先 CANCEL 回第一頁（含 RESET）再開功能表，不然功能表切不過去、欄位也填不進
    if (-not $DryRun) {
        $stale = $null
        try { $stale = Find-Control $win 'BTN_APPLY'; if ($stale -and $stale.Current.IsOffscreen) { $stale = $null } } catch { $stale = $null }
        if ($stale) {
            Log '畫面上還留著上一筆的第二頁，先 CANCEL 回第一頁' 'Yellow'
            Update-Job $id 'running' '清掉上一筆殘留的畫面（第二頁 CANCEL / RESET）' ''
            Recover-ToFirstPage $win
        }
    }
    Update-Job $id 'running' "開啟功能表 $menuPath" ''
    Open-Menu $win $menuPath
    $form = Wait-Form $win $formRx 15
    Log "表單已開啟：$($form.Current.Name)"
    $scope = $win

    # 上一次沒送出的內容可能還留在畫面上（Create NC Action 有列）：先按 RESET 清掉
    if (-not $DryRun) {
        $g0 = Find-Control $scope 'ACTION_GRID'
        $n0 = -1; if ($g0) { $n0 = Get-GridRowCount $g0 }
        if ($n0 -gt 0) {
            Log "Create NC Action 還有 $n0 列（上次殘留），按 RESET 清除" 'Yellow'
            Invoke-Reset $scope
        }
    }

    $newWhen = if ($action -eq 'adhoc') { $App.newButton.adhoc } else { $App.newButton.extend }
    function Read-HeadValues([string]$label) {
        $parts = @()
        foreach ($fld in @('AREA', 'EQPTYPE', 'ADHOC_TYPE', 'PURPOSE', 'START_DATE', 'END_DATE')) {
            try { $el = Find-Control $scope $fld; if ($el) { $parts += ($fld + '=' + (Get-ElementValue $el)) } } catch { }
        }
        Log ("$label：" + ($parts -join ' | '))
    }
    function Click-New {
        $btn = Find-Control $scope 'BTN_NEW'
        if (-not $btn) { Log '找不到 NEW 按鈕，略過' 'Yellow'; return }
        Read-HeadValues '按 NEW 前'
        Check-Cancel
        Log 'NEW'
        if (-not $DryRun) {
            Invoke-Element $btn; Start-Sleep -Milliseconds 1000
            # NEW 之後 iAUTO 可能跳錯誤（例如 Area不可為空值!）：有就關掉並直接失敗
            $dn = Wait-ResultDialog $scope 1
            if (-not $dn.None) { Log "NEW 後訊息：$($dn.Message)"; Read-HeadValues '按 NEW 後'; if (-not $dn.Ok) { throw "NEW 失敗：$($dn.Message)" } }
        }
    }
    if ($newWhen -eq 'first') { Click-New }

    # 加測的 Life Time（今天 13 筆實測整理出來的規則）：
    #  1. 一次性測機的 Life Time 只能一天（END = START + 1，給兩天會被擋「一次性測機限制只可設定一天」）
    #  2. iAUTO 拿測項的排程「時刻」（例如 12-15 19:05）比對 NC 的有效區間，而有效區間是 START 日 / END 日各加上「送單當下的時刻」：
    #     12-14 ~ 12-15 在 17:22 送：06:50 的測項過、19:05 / 21:36 的被擋；12-15 ~ 12-16 在 17:21 送：06:50 的被擋。
    #     所以：排程時刻晚於現在時刻 → START = 排程日；早於 → START = 排程日 - 1。
    #  排程時刻從延測 QUERY 結果記下的 sched_cache.json 查（延測 + 加測一起送時延測先跑，一定有）；沒有資料就先用 排程日-1，
    #  被擋「超過NC單有效時間」就 RESET 換成另一天（只有兩種可能）再做一次
    $lifeRx = [string]$App.subForm.lifeTimeErrorRegex; if (-not $lifeRx) { $lifeRx = '超過NC單有效時間' }
    $script:RetryNote = ''
    $lifeDay0 = $null
    if ($action -eq 'adhoc' -and -not $DryRun) {
        try {
            $lifeDay0 = [DateTime]::ParseExact([string]$job.date, 'yyyy-MM-dd', $null)
            $sd = [DateTime]::ParseExact([string]$F['START_DATE'], 'yyyy-MM-dd', $null)
            $ed = [DateTime]::ParseExact([string]$F['END_DATE'], 'yyyy-MM-dd', $null)
            $eqp = [string]$acts[0]['EQPID']; if (-not $eqp) { $eqp = [string]$job.machine }
            $monName = [string]$acts[0]['MONITOR_NAME']
            $schedAt = Get-SchedTime $eqp $monName
            $want = $null
            if ($schedAt) {
                $lifeDay0 = $schedAt.Date
                $nowT = (Get-Date).TimeOfDay
                if ($schedAt.TimeOfDay -gt $nowT) { $want = $schedAt.Date; $why = '晚於現在時刻 → Life Time 從排程日當天起' }
                else { $want = $schedAt.Date.AddDays(-1); $why = '早於現在時刻 → Life Time 從排程日前一天起' }
                Log ("測項 $monName 的排程時刻 " + $schedAt.ToString('yyyy-MM-dd HH:mm') + "（延測查詢結果）$why")
            } elseif ($ed -ne $sd.AddDays(1) -or ($sd -ne $lifeDay0 -and $sd -ne $lifeDay0.AddDays(-1))) {
                $want = $lifeDay0.AddDays(-1)
                Log "沒有這個測項的排程時刻資料（還沒做過延測查詢），Life Time 先用排程日前一天起；被擋再換排程日當天" 'Yellow'
            } else {
                Log ("沒有這個測項的排程時刻資料（還沒做過延測查詢），Life Time 照網頁送的 " + $F['START_DATE'] + " ~ " + $F['END_DATE'] + "；被擋再換另一天")
            }
            if ($want -and ($sd -ne $want -or $ed -ne $want.AddDays(1))) {
                $rs0 = $want.ToString('yyyy-MM-dd'); $re0 = $want.AddDays(1).ToString('yyyy-MM-dd')
                Log ("Life Time " + $F['START_DATE'] + " ~ " + $F['END_DATE'] + " 改成 $rs0 ~ $re0（一次性測機只能一天）") 'Yellow'
                $F['START_DATE'] = $rs0; $F['END_DATE'] = $re0
                $script:RetryNote = "　（Life Time 改用 $rs0 ~ $re0）"
            } elseif ($want) {
                Log ("Life Time 維持 " + $F['START_DATE'] + " ~ " + $F['END_DATE'])
            }
        } catch { Log "Life Time 事前判斷出錯：$($_.Exception.Message)" 'Yellow' }
    }
    for ($attempt = 1; $attempt -le 2; $attempt++) {
      try {
        Update-Job $id 'running' '填寫表單欄位' ''
        $head = if ($action -eq 'adhoc') { @('ADHOC_TYPE', 'AREA', 'EQPTYPE', 'PURPOSE', 'START_DATE', 'END_DATE', 'NC_TYPE', 'OPERATION_MODE') } else { @('AREA', 'EQPTYPE', 'PURPOSE', 'START_DATE', 'END_DATE', 'NC_TYPE') }
        foreach ($fld in $head) { Set-FieldValue $scope $fld ([string]$F[$fld]) }

        # 再驗一次可編輯下拉：純寫文字可能事後被控制項還原，沒留住的強制改用清單方式重填
        if (-not $DryRun) {
            foreach ($fld in $head) {
                $v = [string]$F[$fld]; if (-not $v) { continue }
                $def = Get-ControlDef $fld; if (-not $def -or $def.type -ne 'combo') { continue }
                $el = Find-Control $scope $fld; if (-not $el) { continue }
                $now = [string](Get-ElementValue $el)
                if ($now.Trim() -eq $v.Trim()) { continue }
                Log "欄位 $fld 沒有留住（畫面值 '$now'），改用清單方式重填" 'Yellow'
                $script:ForceStrategy = 'list'
                Set-FieldValue $scope $fld $v
            }
        }

        if ($newWhen -eq 'afterHead') { Click-New }

        # 階段性測試：stage = firstPage 時只做到第一頁（不 ADD ACTION、不 SUBMIT）
        if ($stage -eq 'firstPage') {
            $shot = Get-ShotPath $id
            Start-Sleep -Milliseconds 500
            Save-Screenshot $win $shot
            $modeFp = if ($action -eq 'adhoc') { $App.actionMode.adhoc } else { $App.actionMode.extend }
            if ($modeFp -eq 'subForm' -and -not $DryRun) {
                # 加測：第一頁填完後按 ADD ACTION 看第二頁有沒有開（截圖），再按第二頁的取消回來，不填任何東西
                $add = Find-Control $scope 'BTN_ADD_ACTION'
                if (-not $add) { throw '找不到 ADD ACTION 按鈕' }
                Log 'ADD ACTION（只開第二頁看看，不填）'
                Invoke-Element $add; Start-Sleep -Milliseconds 700
                $ready = Wait-Control $scope 'BTN_APPLY' ([int]$App.subForm.waitSeconds)
                if ($ready) {
                    Log '第二頁已開啟' 'Green'
                    Start-Sleep -Milliseconds 500
                    Save-Screenshot $win $shot
                    $cancel = Find-Control $scope 'BTN_SF_CANCEL'
                    if ($cancel) { Log '按第二頁的取消回到第一頁'; Invoke-Element $cancel; Start-Sleep -Milliseconds 500 } else { Log '找不到第二頁的取消按鈕，第二頁留在畫面上' 'Yellow' }
                    return @{ Ok = $true; Message = '階段 firstPage：第一頁已填完並按 NEW，ADD ACTION 已開出第二頁（已取消，未填、未 SUBMIT），請看截圖' }
                }
                Log '按 ADD ACTION 之後等不到第二頁（找不到 APPLY 按鈕）' 'Yellow'
                return @{ Ok = $true; Message = '階段 firstPage：第一頁已填完並按 NEW，但 ADD ACTION 之後沒偵測到第二頁，請看截圖' }
            }
            Log '階段 firstPage：第一頁已填完，停在這裡（未 ADD ACTION / 未 SUBMIT）' 'Yellow'
            return @{ Ok = $true; Message = '階段 firstPage：第一頁已填完（未 ADD ACTION、未 SUBMIT），請看截圖確認欄位' }
        }

        # Create NC Action：延測 = 直接在表格新增一列；加測 = ADD ACTION 開第二頁
        $mode = if ($action -eq 'adhoc') { $App.actionMode.adhoc } else { $App.actionMode.extend }
        $cols = $(if ($action -eq 'adhoc') { $App.actionGrid.adhoc } else { $App.actionGrid.extend }).Split(',')
        foreach ($a in $acts) {
            Check-Cancel
            Update-Job $id 'running' 'ADD ACTION 並填入機台 / 測項' ''
            $add = $null
            if ($mode -ne 'query') { $add = Find-Control $scope 'BTN_ADD_ACTION'; if (-not $add) { throw '找不到 ADD ACTION 按鈕' } }
            if ($mode -eq 'query') {
                Update-Job $id 'running' 'Query NPW Monitor → 選測項 → ADD' ''
                Log ('Query / ADD：' + (($a.Keys | ForEach-Object { "$_=$($a[$_])" }) -join ' | '))
                Fill-QueryAdd $scope $a
                continue
            }
            if ($mode -eq 'subForm') {
                Log ('ADD ACTION（第二頁）：' + (($a.Keys | ForEach-Object { "$_=$($a[$_])" }) -join ' | '))
                Invoke-Element $add; Start-Sleep -Milliseconds 700
                Fill-SubForm $scope $a
                continue
            }
            $vals = @(); foreach ($c in $cols) { $vals += [string]$a[$c.Trim()] }
            Log ('ADD ACTION：' + (($cols | ForEach-Object { $_ }) -join ',') + ' = ' + ($vals -join ' | '))
            if ($DryRun) { continue }
            Invoke-Element $add; Start-Sleep -Milliseconds 700
            if ($App.actionGrid.mode -eq 'cells') {
                $grid = Find-Control $scope 'ACTION_GRID'
                if (-not $grid) { throw '找不到 ACTION_GRID（請在設定檔填 automationId）' }
                $gp = $null
                if (-not $grid.TryGetCurrentPattern([System.Windows.Automation.GridPattern]::Pattern, [ref]$gp)) { throw 'ACTION_GRID 不支援 GridPattern，請改用 typeTab 模式' }
                $row = $gp.Current.RowCount - 1
                for ($ci = 0; $ci -lt $cols.Length -and $ci -lt $gp.Current.ColumnCount; $ci++) {
                    $cell = $gp.GetItem($row, $ci); if (-not $cell) { continue }
                    Focus-Element $cell; Send-Keys('{F2}'); Send-Text $vals[$ci]; Send-Keys('{ENTER}')
                }
            } else {
                # typeTab：新列的第一格通常已取得焦點；若沒有，點 ACTION_GRID 最後一列第一格
                $grid = Find-Control $scope 'ACTION_GRID'
                if ($grid) {
                    $gp = $null
                    if ($grid.TryGetCurrentPattern([System.Windows.Automation.GridPattern]::Pattern, [ref]$gp) -and $gp.Current.RowCount -gt 0) {
                        $cell = $gp.GetItem($gp.Current.RowCount - 1, 0); if ($cell) { Focus-Element $cell }
                    }
                }
                for ($ci = 0; $ci -lt $vals.Length; $ci++) {
                    Send-Keys('{F2}'); Start-Sleep -Milliseconds 80
                    Send-Keys('^a'); Send-Text $vals[$ci]
                    Send-Keys('{TAB}'); Start-Sleep -Milliseconds 150
                }
                Send-Keys('{ENTER}'); Start-Sleep -Milliseconds 200
            }
        }
        break
      } catch {
        $msg = $_.Exception.Message
        if ($msg -eq $script:CancelMsg -or $msg -eq $script:TimeoutMsg) { throw }
        # 被擋「超過NC單有效時間」：Life Time 只能一天，只有「排程日前一天起」和「排程日當天起」兩種可能，換成另一種再做一次
        $rs = ''; $re = ''
        if ($action -eq 'adhoc' -and $msg -match $lifeRx -and $lifeDay0) {
            try {
                $cs = [DateTime]::ParseExact([string]$F['START_DATE'], 'yyyy-MM-dd', $null)
                $ns = $(if ($cs -eq $lifeDay0.AddDays(-1)) { $lifeDay0 } else { $lifeDay0.AddDays(-1) })
                $rs = $ns.ToString('yyyy-MM-dd'); $re = $ns.AddDays(1).ToString('yyyy-MM-dd')
            } catch { }
        }
        $canRetry = ($attempt -eq 1 -and $action -eq 'adhoc' -and -not $DryRun -and $msg -match $lifeRx -and $rs -and $re)
        if (-not $canRetry) { throw }
        Log "iAUTO 拒絕：$msg → 回第一頁 RESET，Life Time 改成 $rs ~ $re 重做一次" 'Yellow'
        Update-Job $id 'running' "Life Time 超過有效時間，RESET 後改成 $rs ~ $re 重做" ''
        Recover-ToFirstPage $scope
        $F['START_DATE'] = $rs; $F['END_DATE'] = $re
        $script:RetryNote = "　（第一次 CONFIRM 被拒：超過NC單有效時間；已把 Life Time 改成 $rs ~ $re 重做）"
      }
    }

    $shot = Get-ShotPath $id
    if ($DryRun) { Save-Screenshot $win $shot; Log '[DryRun] 不按 SUBMIT' 'Yellow'; return @{ Ok = $true; Message = 'DryRun：已填表（未送出）' } }
    if ($stage -eq 'noSubmit') {
        Start-Sleep -Milliseconds 500
        Save-Screenshot $win $shot
        Log '階段 noSubmit：已加入 action，停在這裡（未 SUBMIT）' 'Yellow'
        # 測試階段也要帶「延測項目」：同一格的加測（XFER 的 PORT 跟延測走）要從這裡取實際名稱
        $msg0 = '階段 noSubmit：已填表並加入 action（未 SUBMIT），請看截圖確認 Create NC Action 的列'
        if ($script:PickedNames -and $script:PickedNames.Count -gt 0) { $msg0 = $msg0 + '　延測項目：' + ($script:PickedNames -join ' / ') }
        return @{ Ok = $true; Message = $msg0 }
    }

    Check-Cancel
    Update-Job $id 'running' 'SUBMIT' ''
    $submit = Find-Control $scope 'BTN_SUBMIT'
    if (-not $submit) { throw '找不到 SUBMIT 按鈕' }
    Log 'SUBMIT'
    $script:ShotPath = $shot      # 結果視窗關掉前先截圖到這裡
    # 從這裡起不再逾時、也不自動重排：NC 可能已建立，重做會變成 Duplicate 或重複建單
    $script:SubmitStarted = $true
    Invoke-Element $submit
    Start-Sleep -Milliseconds 800
    $result = Wait-ResultDialog $win
    $script:ShotPath = $null
    # SUBMIT 後等不到結果視窗：以前當成功（依截圖判斷），結果 iAUTO 當掉時也被報成「完成」。改判失敗，請使用者到 iAUTO 確認
    if ($result.None) {
        Start-Sleep -Milliseconds 400; Save-Screenshot $win $shot
        $result.Ok = $false
        $result.Message = ('SUBMIT 後等了 ' + [int]$App.result.waitSeconds + ' 秒沒有出現結果視窗，無法確認 NC 是否已建立。請到 iAUTO 查詢這筆 NC 有沒有建立（有就不用重送），並看截圖；若 iAUTO 畫面沒反應請重開')
    }
    # 只按到確認框、之後沒有結果視窗：和「完全沒視窗」一樣無法確認有沒有建單，判失敗請使用者到 iAUTO 查
    elseif ($result.Confirm) {
        Start-Sleep -Milliseconds 400; Save-Screenshot $win $shot
        $result.Ok = $false
        $result.Message = ('SUBMIT 後只出現確認框（已按確定），之後沒有出現結果視窗，無法確認 NC 是否已建立。請到 iAUTO 查詢這筆 NC 有沒有建立（有就不用重送），並看截圖。確認框內容：' + $result.Message)
    }
    # 結果視窗文字例如「NC No:NCE000478292612112255416,儲存成功!」→ 抽出單號放最前面
    if ($result.Message -match 'NC\s*No\s*[:：]\s*([A-Za-z0-9_-]+)') { $result.NcNo = $Matches[1]; $result.Message = ('NC No ' + $Matches[1] + '　' + $result.Message) }
    # 延測選到的測項名稱也記進結果（之後加測 XFER 要用同一個 PORT）
    if ($script:PickedNames -and $script:PickedNames.Count -gt 0) { $result.Message = $result.Message + '　延測項目：' + ($script:PickedNames -join ' / ') }
    if ($script:PortNote) { $result.Message = $result.Message + $script:PortNote }
    if ($script:RetryNote) { $result.Message = $result.Message + $script:RetryNote }
    Log ("SUBMIT 結果：" + $(if ($result.Ok) { '成功' } else { '失敗' }) + ' ' + $result.Message) $(if ($result.Ok) { 'Green' } else { 'Red' })
    return $result
}

# ---------- 主迴圈 ----------
Log "NPW iAUTO 背景工具 $ToolVersion 啟動：使用者 $UserName；網頁 $WebUrl" 'Green'
Log ("逾時 " + $(if ($JobTimeout -gt 0) { "$JobTimeout 秒" } else { '不限' }) + "；暫時性失敗最多做 $RetryMax 次（間隔 $RetryDelay 秒）；iAUTO 沒有回應" + $(if ($HungWait -gt 0) { "最多等 $HungWait 秒" } else { '不偵測' }) + "；保留 $KeepDays 天；領工作間隔 $PollSeconds 秒，閒置 5 分鐘後 $IdlePollSeconds 秒") 'Gray'
Log ("輸入方式：" + $(if ($Background) { 'background（視窗訊息，不搶前景、不動滑鼠鍵盤）' } else { 'foreground（真實滑鼠鍵盤，執行中請勿操作電腦）' })) $(if ($Background) { 'Green' } else { 'Yellow' })
if ($DryRun) { Log 'DryRun 模式：只找控制項與填表，不按 SUBMIT' 'Yellow' }
# 向網站報到：建自己的佇列資料夾；上次中斷留下的 running ticket 由網站標記失敗
# （中斷在 SUBMIT 前後不得而知，NC 可能已建立，所以不自動重跑，請在網頁重送）
try {
    $st = Web-Post 'iautostart' @{ machine = $env:COMPUTERNAME; toolVersion = $ToolVersion
        crashPhase = '上次執行中斷'; crashError = '背景工具重新啟動，未自動重跑（無法確認上次是否已 SUBMIT）；請在網頁確認 iAUTO 後重送' }
    if ([string]$st.user -and [string]$st.user -ne $UserName) { Log "網站認定的使用者是「$($st.user)」（設定檔 / Windows 帳號是「$UserName」），工作以網站認定的為準" 'Yellow' }
    if ([int]$st.failedRunning -gt 0) { Log "上次中斷時還有 $($st.failedRunning) 筆執行中的工作，已標記失敗（請在網頁確認 iAUTO 後重送）" 'Yellow' }
    Log "已向網站報到（佇列 $($st.userRoot)）" 'Gray'
    # 佇列裡還有排隊中的工作（上次 Ctrl+C / 關掉工具時留下的，或工具沒開時送的）：先問要不要做，不要一啟動就自己動 iAUTO
    # DryRun / -Once 是刻意來跑一筆的，不問；設定檔 <askQueuedOnStart>false</askQueuedOnStart> 可關掉
    $queued = @($st.queued | Where-Object { $_ })
    if ($queued.Count -gt 0 -and $AskQueued -and -not $DryRun -and -not $Once) {
        Log "佇列裡有 $($queued.Count) 筆排隊中的工作：" 'Yellow'
        $qi = 0
        foreach ($q in $queued) {
            $qi++
            $qa = if ([string]$q.action -eq 'extend') { '延測' } elseif ([string]$q.action) { '加測' } else { '' }
            Log ("  $qi. $qa $($q.machine) / $($q.item) / $($q.date)") 'Yellow'
        }
        $ans = ''
        while ($ans -notmatch '^[YyNn]$') { $ans = ([string](Read-Host '要繼續執行這些工作嗎？輸入 Y = 繼續執行，N = 全部取消')).Trim() }
        if ($ans -match '^[Nn]$') {
            $cq = Web-Post 'iautocancelqueued' @{}
            Log "已取消 $([int]$cq.cancelled) 筆排隊中的工作（網頁徽章會顯示失敗「已由使用者取消」，需要的請在網頁重送）" 'Yellow'
        } else { Log '繼續執行排隊中的工作' 'Gray' }
    }
    # 網站上的工具比這份新：提醒重新下載（比不出來就不提醒）
    try {
        $latest = [string]$st.latestToolVersion
        if ($latest -and ([version]$latest) -gt ([version]$ToolVersion)) { Log "網站上的背景工具是 $latest，這份是 $ToolVersion：請到網頁「下載背景工具」換新版（至少換 NpwIautoWorker.ps1）" 'Yellow' }
    } catch { }
} catch {
    Log ('連不上網頁 API：' + (Web-ErrorText $_)) 'Red'
    Log "請確認設定檔 webUrl（$WebUrl）正確、瀏覽器開得了這個網址，且網站已更新到支援背景工具 2.0 的版本（TF2_EQ2 NPW.aspx.cs）" 'Red'
    exit 3
}
Load-FieldStrategy
if ($script:FieldStrategy.Count -gt 0) { Log ('已記住的欄位填法：' + (($script:FieldStrategy.Keys | Sort-Object | ForEach-Object { "$_=$($script:FieldStrategy[$_])" }) -join ' | ')) 'Gray' }
try {
    while ($true) {
        $claim = Claim-Job   # 閒置心跳併在裡面
        if ($claim) {
            $ok = $false; $msg = ''; $cancelled = $false; $requeueNo = 0
            try {
                $res = Run-Job $claim
                $ok = $res.Ok; $msg = $res.Message
            } catch {
                $msg = $_.Exception.Message
                # 逾時 / 中止 / 清畫面都不要再被 Check-Timeout、Check-Cancel 打斷
                $script:JobStart = $null
                if ($msg -eq $script:CancelMsg) {
                    # 網頁按了「中止」：把 iAUTO 畫面清回第一頁（第二頁 CANCEL → RESET），不送出任何東西
                    $cancelled = $true
                    # 先把旗標拿掉，清畫面時才不會又被 Check-Cancel 打斷
                    Clear-CancelFlag $claim.Id; $script:CurrentJobId = ''
                    Log '使用者從網頁中止這筆工作，清掉 iAUTO 畫面（第二頁 CANCEL / 第一頁 RESET）' 'Yellow'
                    $ce = Clear-IautoScreen '使用者中止'
                    if ($ce) { $msg = $msg + '；' + $ce }
                } else {
                    Log "工作失敗：$msg" 'Red'
                    $timedOut = ($msg -eq $script:TimeoutMsg)
                    # 暫時性失敗且還沒按 SUBMIT → 清畫面後放回佇列，$RetryDelay 秒後再做（最多 $RetryMax 次）
                    if (-not $script:SubmitStarted -and (Test-TransientError $msg)) {
                        $prev = 0; try { $prev = [int][string]$claim.Xml.job.retryCount } catch { }
                        if ($prev + 1 -lt $RetryMax) { $requeueNo = $prev + 1 }
                        elseif ($RetryMax -gt 1) { Log "已自動重試 $prev 次仍失敗，不再重排" 'Yellow'; $msg = $msg + "（已自動重試 $prev 次）" }
                    }
                    if ($timedOut -or $requeueNo -gt 0) {
                        $script:CurrentJobId = ''
                        $ce = Clear-IautoScreen $(if ($timedOut) { '逾時' } else { '自動重排前' })
                        if ($ce -and $requeueNo -gt 0) { Log '畫面清不乾淨，不自動重排（下一筆開始前會再清一次）' 'Yellow'; $msg = $msg + '；' + $ce; $requeueNo = 0 }
                        elseif ($ce) { $msg = $msg + '；' + $ce }
                    }
                }
                try { $w = Find-MainWindow; if ($w) { Save-Screenshot $w (Get-ShotPath $claim.Id) } } catch { }
            }
            try {
                if ($ok) { Update-Job $claim.Id 'completed' ('完成：' + $msg) '' ; Log "工作完成 $($claim.Id)" 'Green' }
                elseif ($cancelled) { Update-Job $claim.Id 'failed' '已由使用者中止' $msg; Log "工作已中止 $($claim.Id)" 'Yellow' }
                elseif ($requeueNo -gt 0) { Requeue-Job $claim.Id $requeueNo $msg; Log "暫時性失敗，$RetryDelay 秒後自動重試（第 $requeueNo 次）$($claim.Id)" 'Yellow' }
                else { Update-Job $claim.Id 'failed' '執行失敗' $msg }
            } catch { Log "回寫狀態失敗：$($_.Exception.Message)" 'Red' }
            Clear-CancelFlag $claim.Id
            $script:CurrentJobId = ''; $script:JobStart = $null; $script:SubmitStarted = $false; $script:HbJob = $null
            if ($script:CapsLockRestore) { try { if (Set-CapsLock $true) { Log 'Caps Lock 還原為開啟' } } catch { }; $script:CapsLockRestore = $false }
            Release-Job $claim.Id
            Flush-Log; $script:LogJobId = ''
            Write-Heartbeat 'idle'
            $script:LastActive = Get-Date
            if ($Once) { break }
        } else {
            Watch-IautoIdle
            Remove-OldFiles
            Start-Sleep -Seconds (Get-PollDelay)
        }
    }
} finally {
    # Ctrl+C / 關閉視窗時手上還有工作：先把那筆標失敗並釋放 ticket，網頁徽章立刻變 ✗（不自動重跑：不確定是否已 SUBMIT）
    if ($script:CurrentJobId) {
        $jid = $script:CurrentJobId; $script:CurrentJobId = ''
        try {
            Log "背景工具被手動停止，工作 $jid 標記失敗" 'Yellow'
            Update-Job $jid 'failed' '背景工具被手動停止（Ctrl+C / 關閉視窗）' '工作做到一半被停止，不確定是否已 SUBMIT；請到 iAUTO 確認 NC 有沒有建立，再視情況在網頁重送（iAUTO 畫面若停在第二頁請手動 CANCEL / RESET）'
            Release-Job $jid
        } catch { Log ('回報失敗狀態時出錯（忽略）：' + $_.Exception.Message) 'Yellow' }
        try { Flush-Log } catch { }
        $script:LogJobId = ''; $script:HbJob = $null
    }
    Write-Heartbeat 'stopped'
    Log '背景工具已停止' 'Yellow'
}
