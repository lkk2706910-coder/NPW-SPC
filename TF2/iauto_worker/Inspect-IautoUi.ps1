#   列出 iAUTO User Interface 視窗內所有控制項（ControlType / Name / AutomationId / ClassName / 位置 / 支援的 Pattern），
#   輸出到 iauto_ui_dump.txt，用來填 iauto.config.xml 的 controls 對應。
#
#   用法：先在 iAUTO 開到要對應的畫面（例如 Full Auto → NPW Customization 延測），再執行
#     powershell -STA -ExecutionPolicy Bypass -File Inspect-IautoUi.ps1
#     powershell -STA -ExecutionPolicy Bypass -File Inspect-IautoUi.ps1 -TitleRegex "^iAUTO" -Out C:\temp\dump.txt
param(
    [string]$TitleRegex = '^iAUTO User Interface',
    [string]$Out = '',
    [int]$DelaySeconds = 0
)
$ErrorActionPreference = 'Stop'
if ($DelaySeconds -gt 0) {
    Write-Host "$DelaySeconds 秒後開始列出控制項，請在這段時間切到 iAUTO 並把要看的下拉清單打開（不要關掉）…" -ForegroundColor Yellow
    for ($i = $DelaySeconds; $i -gt 0; $i--) { Write-Host "  $i" -NoNewline; Start-Sleep 1 }
    Write-Host ''
}
$ScriptDir = $PSScriptRoot
if (-not $ScriptDir -and $PSCommandPath) { $ScriptDir = Split-Path -Parent $PSCommandPath }
if (-not $ScriptDir -and $MyInvocation.MyCommand.Path) { $ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path }
if (-not $ScriptDir) { $ScriptDir = (Get-Location).Path }
if (-not $Out) { $Out = Join-Path $ScriptDir 'iauto_ui_dump.txt' }
if ([System.Threading.Thread]::CurrentThread.GetApartmentState() -ne 'STA') { Write-Host '請用 powershell -STA 執行' -ForegroundColor Red; exit 2 }
Add-Type -AssemblyName UIAutomationClient
Add-Type -AssemblyName UIAutomationTypes
$AE = [System.Windows.Automation.AutomationElement]
$TS = [System.Windows.Automation.TreeScope]

$win = $null
foreach ($w in $AE::RootElement.FindAll($TS::Children, [System.Windows.Automation.Condition]::TrueCondition)) {
    try { if ($w.Current.Name -match $TitleRegex) { $win = $w; break } } catch { }
}
if (-not $win) { Write-Host "找不到標題符合 $TitleRegex 的視窗；目前的頂層視窗：" -ForegroundColor Red
    foreach ($w in $AE::RootElement.FindAll($TS::Children, [System.Windows.Automation.Condition]::TrueCondition)) { try { if ($w.Current.Name) { Write-Host ('  ' + $w.Current.Name) } } catch { } }
    exit 1 }

$sb = New-Object System.Text.StringBuilder
[void]$sb.AppendLine("視窗：$($win.Current.Name)  pid=$($win.Current.ProcessId)  $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')")
[void]$sb.AppendLine('depth | ControlType | Name | AutomationId | ClassName | Left,Top,W,H | Patterns')
$walker = [System.Windows.Automation.TreeWalker]::ControlViewWalker
function Dump($el, [int]$depth) {
    try {
        $c = $el.Current
        $pats = @(); foreach ($p in $el.GetSupportedPatterns()) { $pats += $p.ProgrammaticName.Replace('PatternIdentifiers.Pattern', '') }
        $b = $c.BoundingRectangle
        $line = ('{0} | {1} | {2} | {3} | {4} | {5},{6},{7},{8} | {9}' -f ('  ' * $depth), $c.ControlType.ProgrammaticName.Replace('ControlType.', ''), $c.Name, $c.AutomationId, $c.ClassName, [int]$b.Left, [int]$b.Top, [int]$b.Width, [int]$b.Height, ($pats -join ','))
        [void]$sb.AppendLine($line)
        Write-Host $line
    } catch { }
    $child = $walker.GetFirstChild($el)
    while ($child) { Dump $child ($depth + 1); $child = $walker.GetNextSibling($child) }
}
Dump $win 0
# 同一程序的其他頂層視窗（彈出的訊息框、下拉清單），包含沒有標題的
foreach ($w in $AE::RootElement.FindAll($TS::Children, [System.Windows.Automation.Condition]::TrueCondition)) {
    try { if ($w.Current.ProcessId -eq $win.Current.ProcessId -and $w -ne $win) { [void]$sb.AppendLine("--- 同程序視窗：$($w.Current.Name)"); Dump $w 0 } } catch { }
}
[System.IO.File]::WriteAllText($Out, $sb.ToString(), (New-Object System.Text.UTF8Encoding($false)))
Write-Host "已輸出 $Out" -ForegroundColor Green
