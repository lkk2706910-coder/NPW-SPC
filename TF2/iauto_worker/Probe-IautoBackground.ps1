#   背景輸入實驗：測試「iAUTO 視窗不在最前面」時，哪些操作方式還能把值填進去 / 選到列 / 開細項，
#   用來決定背景工具哪些步驟可以不碰滑鼠鍵盤（完全背景作業的可行性）。
#
#   準備：在 iAUTO 開到「Full Auto → NPW Customization 延測」，按 NEW 讓下方 Query NPW Monitor 區可以用，
#         Create NC Action 表格是空的。然後執行 Probe-IautoBackground.cmd（本視窗會自己跳到最前面，iAUTO 留在後面）。
#         執行中不用動滑鼠鍵盤，約 1 分鐘；結束後把 iauto_bg_probe.txt 的內容貼給我。
#
#   用法：
#     powershell -STA -ExecutionPolicy Bypass -File Probe-IautoBackground.ps1 -Eqpid NISACVD-B01 -Keyword _DAILY_
#     -AllowAdd   也測 ADD（把選到的列加進 Create NC Action）和「雙擊開細項頁」，做完會自己按細項頁 CANCEL，
#                 但 Create NC Action 會留一列，請事後手動 RESET（不會 SUBMIT）
#
#   每個測試都是：先把本視窗切到最前面（iAUTO 在背景）→ 用某種方式操作 → 讀 iAUTO 畫面驗證。
#   方式：uia      = UI Automation 的 pattern（ValuePattern.SetValue / InvokePattern / SelectionItemPattern / ExpandCollapse）
#         postkey  = 用 PostMessage 直接對 iAUTO 的視窗送 WM_KEYDOWN / WM_CHAR（不經過鍵盤焦點、不需要在最前面）
#         postmouse= 用 PostMessage 對座標下的子視窗送 WM_LBUTTONDOWN / UP / DBLCLK（不動游標）
param(
    [string]$ConfigPath = '',
    [string]$Eqpid = 'NISACVD-B01',
    [string]$Keyword = '_DAILY_',
    [switch]$AllowAdd,
    [string]$Out = ''
)
$ErrorActionPreference = 'Stop'
$ScriptDir = $PSScriptRoot
if (-not $ScriptDir -and $PSCommandPath) { $ScriptDir = Split-Path -Parent $PSCommandPath }
if (-not $ScriptDir -and $MyInvocation.MyCommand.Path) { $ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path }
if (-not $ScriptDir) { $ScriptDir = (Get-Location).Path }
if (-not $ConfigPath) { $ConfigPath = Join-Path $ScriptDir 'iauto.config.xml' }
if (-not $Out) { $Out = Join-Path $ScriptDir 'iauto_bg_probe.txt' }
if (-not (Test-Path $ConfigPath)) { Write-Host "找不到設定檔 $ConfigPath" -ForegroundColor Red; exit 2 }
if ([System.Threading.Thread]::CurrentThread.GetApartmentState() -ne 'STA') { Write-Host '請用 powershell -STA 執行（用 Probe-IautoBackground.cmd）' -ForegroundColor Red; exit 2 }

Add-Type -AssemblyName UIAutomationClient
Add-Type -AssemblyName UIAutomationTypes
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
Add-Type @"
using System;
using System.Runtime.InteropServices;
public static class NpwProbe {
    [StructLayout(LayoutKind.Sequential)] public struct POINT { public int X; public int Y; }
    [DllImport("user32.dll")] public static extern bool PostMessage(IntPtr hWnd, uint msg, IntPtr wParam, IntPtr lParam);
    [DllImport("user32.dll")] public static extern IntPtr SendMessage(IntPtr hWnd, uint msg, IntPtr wParam, IntPtr lParam);
    [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr hWnd);
    [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);
    [DllImport("user32.dll")] public static extern bool ScreenToClient(IntPtr hWnd, ref POINT pt);
    [DllImport("user32.dll")] public static extern IntPtr RealChildWindowFromPoint(IntPtr hwndParent, POINT pt);
    [DllImport("user32.dll")] public static extern bool GetCursorPos(out POINT pt);
    [DllImport("user32.dll")] public static extern short VkKeyScan(char ch);
    [DllImport("user32.dll")] public static extern uint MapVirtualKey(uint uCode, uint uMapType);
    [DllImport("user32.dll")] public static extern IntPtr GetFocus();
    [DllImport("user32.dll")] public static extern int GetWindowText(IntPtr hWnd, System.Text.StringBuilder s, int n);
    [DllImport("user32.dll")] public static extern int GetClassName(IntPtr hWnd, System.Text.StringBuilder s, int n);
    [DllImport("kernel32.dll")] public static extern IntPtr GetConsoleWindow();
    public static IntPtr MakeLParam(int x, int y) { return (IntPtr)((y << 16) | (x & 0xFFFF)); }
    // 從頂層視窗往下找座標（螢幕座標）所在的最深子視窗；不管別的程式有沒有蓋在上面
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
    public static string Describe(IntPtr h) {
        var c = new System.Text.StringBuilder(128); GetClassName(h, c, 128);
        var t = new System.Text.StringBuilder(128); GetWindowText(h, t, 128);
        return "0x" + h.ToString("X") + " class=" + c + (t.Length > 0 ? " text=" + t : "");
    }
    // 鍵盤：WM_KEYDOWN / WM_CHAR / WM_KEYUP，lParam 帶 scan code
    public static void PostKey(IntPtr h, int vk, bool alt) {
        long sc = (long)MapVirtualKey((uint)vk, 0);
        long down = 1L | (sc << 16); if (alt) down |= (1L << 29);
        long up = down | (1L << 30) | (1L << 31);
        PostMessage(h, alt ? 0x104u : 0x100u, (IntPtr)vk, (IntPtr)down);
        PostMessage(h, alt ? 0x105u : 0x101u, (IntPtr)vk, (IntPtr)up);
    }
    public static void PostChar(IntPtr h, char ch) {
        short vks = VkKeyScan(ch); int vk = vks & 0xFF; bool shift = (vks & 0x100) != 0;
        long sc = (long)MapVirtualKey((uint)vk, 0);
        long down = 1L | (sc << 16); long up = down | (1L << 30) | (1L << 31);
        long shDown = 1L | ((long)MapVirtualKey(0x10, 0) << 16); long shUp = shDown | (1L << 30) | (1L << 31);
        if (shift) PostMessage(h, 0x100, (IntPtr)0x10, (IntPtr)shDown);
        PostMessage(h, 0x100, (IntPtr)vk, (IntPtr)down);
        PostMessage(h, 0x102, (IntPtr)((int)ch), (IntPtr)down);
        PostMessage(h, 0x101, (IntPtr)vk, (IntPtr)up);
        if (shift) PostMessage(h, 0x101, (IntPtr)0x10, (IntPtr)shUp);
    }
    // 滑鼠：對座標下的子視窗送 MOUSEMOVE → LBUTTONDOWN → LBUTTONUP（dbl = 再加 LBUTTONDBLCLK + UP）
    public static IntPtr PostClick(IntPtr top, int sx, int sy, bool dbl) {
        IntPtr h = ChildAt(top, sx, sy);
        POINT p; p.X = sx; p.Y = sy; ScreenToClient(h, ref p);
        IntPtr lp = MakeLParam(p.X, p.Y);
        PostMessage(h, 0x200, IntPtr.Zero, lp);
        PostMessage(h, 0x201, (IntPtr)1, lp); PostMessage(h, 0x202, IntPtr.Zero, lp);
        if (dbl) { System.Threading.Thread.Sleep(80); PostMessage(h, 0x203, (IntPtr)1, lp); PostMessage(h, 0x202, IntPtr.Zero, lp); }
        return h;
    }
}
"@

[xml]$Cfg = Get-Content -Path $ConfigPath -Encoding UTF8
$App = $Cfg.config.app
$AE = [System.Windows.Automation.AutomationElement]
$TS = [System.Windows.Automation.TreeScope]

$sb = New-Object System.Text.StringBuilder
function Log([string]$msg, [string]$color = 'Gray') {
    $line = '[' + (Get-Date -Format 'HH:mm:ss') + '] ' + $msg
    Write-Host $line -ForegroundColor $color
    [void]$sb.AppendLine($line)
}
function Result([string]$name, [bool]$ok, [string]$detail) {
    $line = ('【' + $(if ($ok) { 'PASS' } else { 'FAIL' }) + '】' + $name + '　' + $detail)
    Write-Host $line -ForegroundColor $(if ($ok) { 'Green' } else { 'Red' })
    [void]$sb.AppendLine($line)
}

# ---------- 找控制項（從背景工具抄最小集合） ----------
function Find-ById($root, [string]$id) {
    $c = New-Object System.Windows.Automation.PropertyCondition($AE::AutomationIdProperty, $id)
    $first = $null
    foreach ($e in $root.FindAll($TS::Descendants, $c)) { try { if (-not $first) { $first = $e }; if (-not $e.Current.IsOffscreen) { return $e } } catch { } }
    return $first
}
function Find-ByName($root, [string]$name) {
    $c = New-Object System.Windows.Automation.PropertyCondition($AE::NameProperty, $name, [System.Windows.Automation.PropertyConditionFlags]::IgnoreCase)
    return $root.FindFirst($TS::Descendants, $c)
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
function Find-LabelRel($root, [string]$label, [string]$dir = 'right') {
    foreach ($e in $root.FindAll($TS::Descendants, [System.Windows.Automation.Condition]::TrueCondition)) {
        try {
            if ($e.Current.IsOffscreen) { continue }
            $n = $e.Current.Name
            if ($n -eq $label -or $n -eq ($label.TrimEnd(':')) -or $n -eq ($label + ':') -or $n -eq ($label.TrimEnd(':') + ' :')) {
                if ($e.Current.ControlType.ProgrammaticName -match 'Text|Label|Edit|Group|Pane') { $f = Find-InputNearLabel $root $e $dir; if ($f) { return $f } }
            }
        } catch { }
    }
    return $null
}
function Get-ControlDef([string]$field) { foreach ($c in $App.controls.control) { if ($c.field -eq $field) { return $c } }; return $null }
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
    $r = $root
    if ($def.scope) { $c = Find-ById $root $def.scope; if ($c) { $r = $c } }
    $el = Find-ByMethod $r $def.by $def.value
    if (-not $el -and $def.by2) { $el = Find-ByMethod $r $def.by2 $def.value2 }
    return $el
}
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
    try { $sp = $null; if ($el.TryGetCurrentPattern([System.Windows.Automation.SelectionPattern]::Pattern, [ref]$sp)) { $sel = $sp.Current.GetSelection(); if ($sel.Length -gt 0) { return [string]$sel[0].Current.Name } } } catch { }
    try { $child = $el.FindFirst($TS::Children, (New-Object System.Windows.Automation.PropertyCondition($AE::ControlTypeProperty, [System.Windows.Automation.ControlType]::Edit))); if ($child) { return Get-ElementValue $child } } catch { }
    return ''
}
function Get-Center($el) {
    try {
        $b = $el.Current.BoundingRectangle
        if ($b.IsEmpty -or [double]::IsNaN($b.Left) -or $b.Width -le 0 -or $b.Height -le 0) { return $null }
        return New-Object System.Drawing.Point([int]($b.Left + $b.Width / 2), [int]($b.Top + $b.Height / 2))
    } catch { return $null }
}
function Get-GridPattern($grid) { $gp = $null; if ($grid -and $grid.TryGetCurrentPattern([System.Windows.Automation.GridPattern]::Pattern, [ref]$gp)) { return $gp }; return $null }
function Get-GridRowCount($grid) { $gp = Get-GridPattern $grid; if ($gp) { return [int]$gp.Current.RowCount }; return -1 }
function Get-CellText($cell) {
    if (-not $cell) { return '' }
    $p = $null
    try { if ($cell.TryGetCurrentPattern([System.Windows.Automation.ValuePattern]::Pattern, [ref]$p)) { $v = [string]$p.Current.Value; if ($v) { return $v } } } catch { }
    try { $n = [string]$cell.Current.Name; if ($n -and $n -notmatch '^System\.|System\.Data\.DataRowView') { return $n } } catch { }
    $texts = @()
    try { foreach ($t in $cell.FindAll($TS::Descendants, [System.Windows.Automation.Condition]::TrueCondition)) { try { $tn = [string]$t.Current.Name; if ($tn -and $tn -notmatch '^System\.|System\.Data\.DataRowView') { $texts += $tn } } catch { } } } catch { }
    return ($texts -join ' ')
}
function Get-RowItem($cell) {
    $walker = [System.Windows.Automation.TreeWalker]::ControlViewWalker
    $node = $cell
    for ($i = 0; $i -lt 4 -and $node; $i++) {
        try { if ($node.Current.ControlType.ProgrammaticName -eq 'ControlType.DataItem') { return $node } } catch { }
        try { $node = $walker.GetParent($node) } catch { return $null }
    }
    return $null
}
# 這一列是不是選取中：$true / $false / $null（讀不到）
function Test-RowSelected($grid, $cell) {
    $known = $false
    $item = Get-RowItem $cell
    foreach ($e in @($item, $cell)) {
        if (-not $e) { continue }
        $si = $null
        try { if ($e.TryGetCurrentPattern([System.Windows.Automation.SelectionItemPattern]::Pattern, [ref]$si)) { $known = $true; if ($si.Current.IsSelected) { return $true } } } catch { }
    }
    try {
        $sp = $null
        if ($grid.TryGetCurrentPattern([System.Windows.Automation.SelectionPattern]::Pattern, [ref]$sp)) {
            $known = $true
            $want = Get-CellText $cell
            foreach ($s in $sp.Current.GetSelection()) { $t = Get-CellText $s; if ($want -and $t -and ($t -eq $want -or $t -match [regex]::Escape($want))) { return $true } }
        }
    } catch { }
    if ($known) { return $false }
    return $null
}
function Get-ProcessPopups($win) {
    $list = @()
    $procId = $win.Current.ProcessId
    foreach ($w in $AE::RootElement.FindAll($TS::Children, [System.Windows.Automation.Condition]::TrueCondition)) { try { if ($w.Current.ProcessId -eq $procId -and $w -ne $win) { $list += $w } } catch { } }
    return ,$list
}
# 目前看得到的下拉清單項目數（同程序 Popup 視窗裡的 ListItem / DataItem）
function Count-PopupItems($win) {
    $n = 0
    foreach ($w in (Get-ProcessPopups $win)) {
        try { foreach ($e in $w.FindAll($TS::Descendants, [System.Windows.Automation.Condition]::TrueCondition)) { try { if ($e.Current.ControlType.ProgrammaticName -match 'ListItem|DataItem') { $n++ } } catch { } } } catch { }
    }
    return $n
}
function Wait-Until([scriptblock]$cond, [int]$seconds) {
    $until = (Get-Date).AddSeconds($seconds)
    while ((Get-Date) -lt $until) { try { if (& $cond) { return $true } } catch { }; Start-Sleep -Milliseconds 400 }
    return $false
}
function Invoke-Pattern($el) {
    $p = $null
    if ($el.TryGetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern, [ref]$p)) { $p.Invoke(); return 'InvokePattern' }
    if ($el.TryGetCurrentPattern([System.Windows.Automation.SelectionItemPattern]::Pattern, [ref]$p)) { $p.Select(); return 'SelectionItemPattern' }
    return ''
}
# 鍵盤要送到哪個 hwnd：元素自己有 hwnd（WinForms 控制項）就送它，否則送主視窗
function Get-KeyTarget($el) {
    $h = [IntPtr]::Zero
    try { $h = [IntPtr]$el.Current.NativeWindowHandle } catch { }
    if ($h -eq [IntPtr]::Zero) { $h = $script:MainHwnd }
    return $h
}
function Post-Text([IntPtr]$h, [string]$text) { foreach ($ch in $text.ToCharArray()) { [NpwProbe]::PostChar($h, $ch); Start-Sleep -Milliseconds 30 } }
function Post-Key([IntPtr]$h, [int]$vk, [bool]$alt = $false) { [NpwProbe]::PostKey($h, $vk, $alt) }
function Post-SelectAllDelete([IntPtr]$h) {
    # Ctrl+A 再 Delete（Ctrl 用 KEYDOWN/KEYUP 包住）
    $upBits = [long]1 -bor ([long]1 -shl 30) -bor ([long]1 -shl 31)
    [NpwProbe]::PostMessage($h, 0x100, [IntPtr]0x11, [IntPtr]1) | Out-Null
    Post-Key $h 0x41; Start-Sleep -Milliseconds 50
    [NpwProbe]::PostMessage($h, 0x101, [IntPtr]0x11, [IntPtr]$upBits) | Out-Null
    Post-Key $h 0x2E; Start-Sleep -Milliseconds 100
}
# 把本視窗（PowerShell 主控台）拉到最前面，確認 iAUTO 真的在背景
function Ensure-Background {
    $con = [NpwProbe]::GetConsoleWindow()
    if ($con -ne [IntPtr]::Zero) { [NpwProbe]::ShowWindow($con, 9) | Out-Null; [NpwProbe]::SetForegroundWindow($con) | Out-Null; Start-Sleep -Milliseconds 400 }
    $fg = [NpwProbe]::GetForegroundWindow()
    $bg = ($fg -ne $script:MainHwnd)
    if (-not $bg) { Log '  注意：iAUTO 還在最前面（切不開），這個測試不能證明背景可行' 'Yellow' }
    return $bg
}
function Cursor-Pos { $p = New-Object NpwProbe+POINT; [NpwProbe]::GetCursorPos([ref]$p) | Out-Null; return "$($p.X),$($p.Y)" }

# ---------- 開始 ----------
$win = $null
$rx = $App.windowTitleRegex
foreach ($w in $AE::RootElement.FindAll($TS::Children, [System.Windows.Automation.Condition]::TrueCondition)) { try { if ($w.Current.Name -match $rx) { $win = $w; break } } catch { } }
if (-not $win) { Write-Host "找不到 iAUTO 視窗（$rx），請先開啟並登入 iAUTO、開到延測畫面" -ForegroundColor Red; exit 1 }
$script:MainHwnd = [IntPtr]$win.Current.NativeWindowHandle
Log ("iAUTO 視窗：" + $win.Current.Name + "  hwnd=" + [NpwProbe]::Describe($script:MainHwnd) + "  pid=" + $win.Current.ProcessId) 'Cyan'
Log ("參數：EQPID=$Eqpid  關鍵字=$Keyword  AllowAdd=" + $AllowAdd.IsPresent)
$cur0 = Cursor-Pos
$add0 = Find-Control $win 'BTN_ADD_ACTION'
if (-not $add0) { Log '找不到 ADD ACTION 按鈕：請先把 iAUTO 開到「NPW Customization 延測」畫面再執行' 'Red'; [System.IO.File]::WriteAllText($Out, $sb.ToString(), (New-Object System.Text.UTF8Encoding($false))); exit 1 }
$qEdit = Find-Control $win 'Q_MONITOR_NAME'
$qEqp = Find-Control $win 'Q_EQPID'
$qBtn = Find-Control $win 'BTN_QUERY'
$qGrid = Find-Control $win 'QUERY_GRID'
$aGrid = Find-Control $win 'ACTION_GRID'
Log ("控制項：Q_MONITOR_NAME=" + $(if ($qEdit) { 'ok' } else { '找不到' }) + " Q_EQPID=" + $(if ($qEqp) { 'ok' } else { '找不到' }) + " BTN_QUERY=" + $(if ($qBtn) { 'ok' } else { '找不到' }) + " QUERY_GRID=" + $(if ($qGrid) { 'ok' } else { '找不到' }) + " ACTION_GRID=" + $(if ($aGrid) { 'ok' } else { '找不到' }))
if (-not ($qEdit -and $qEqp -and $qBtn -and $qGrid)) { Log '必要控制項找不到，可能 NEW 還沒按（Query 區未啟用）或不在延測畫面' 'Red' }
foreach ($pair in @(@('Q_MONITOR_NAME', $qEdit), @('Q_EQPID', $qEqp), @('QUERY_GRID', $qGrid), @('ACTION_GRID', $aGrid))) {
    if ($pair[1]) {
        $pats = @(); foreach ($p in $pair[1].GetSupportedPatterns()) { $pats += $p.ProgrammaticName.Replace('PatternIdentifiers.Pattern', '') }
        Log ("  " + $pair[0] + ": " + $pair[1].Current.ControlType.ProgrammaticName.Replace('ControlType.', '') + " class=" + $pair[1].Current.ClassName + " hwnd=0x" + ([IntPtr]$pair[1].Current.NativeWindowHandle).ToString('X') + " patterns=" + ($pats -join ','))
    }
}
$bgOk = Ensure-Background
Log ("前景視窗：" + [NpwProbe]::Describe([NpwProbe]::GetForegroundWindow()) + "  iAUTO 在背景=" + $bgOk)

# ===== T1：Query 區 MONITOR NAME 文字框（type=edit）=====
if ($qEdit) {
    # 1a UIA ValuePattern.SetValue
    $vp = $null
    if ($qEdit.TryGetCurrentPattern([System.Windows.Automation.ValuePattern]::Pattern, [ref]$vp)) {
        try { $vp.SetValue('ZZPROBE'); Start-Sleep -Milliseconds 400; $now = Get-ElementValue $qEdit; Result 'T1a MONITOR NAME 用 ValuePattern.SetValue' ($now -eq 'ZZPROBE') "畫面值「$now」（已知畫面會顯示，但 iAUTO 可能不認；看 T3 的查詢結果）"; $vp.SetValue('') } catch { Result 'T1a MONITOR NAME 用 ValuePattern.SetValue' $false $_.Exception.Message }
    } else { Result 'T1a MONITOR NAME 用 ValuePattern.SetValue' $false '沒有 ValuePattern' }
    # 1b UIA SetFocus + PostMessage 打字
    $h = Get-KeyTarget $qEdit
    try { $qEdit.SetFocus() } catch { Log "  SetFocus 失敗：$($_.Exception.Message)" 'Yellow' }
    Start-Sleep -Milliseconds 200
    Log ("  鍵盤目標 hwnd=" + [NpwProbe]::Describe($h) + "  Win32 焦點=0x" + ([NpwProbe]::GetFocus()).ToString('X'))
    Post-SelectAllDelete $h
    Post-Text $h $Keyword
    Start-Sleep -Milliseconds 500
    $now = Get-ElementValue $qEdit
    Result 'T1b MONITOR NAME 用 PostMessage 打字（不需前景）' ($now.Trim() -eq $Keyword) "畫面值「$now」，期望「$Keyword」"
    if ($now.Trim() -ne $Keyword) { try { if ($vp) { $vp.SetValue($Keyword); Log '  改用 SetValue 把關鍵字放進去，T3 才能驗證' } } catch { } }
}

# ===== T2：Query 區 EQPID 可編輯下拉（type=combo）=====
if ($qEqp) {
    $btn = Find-RowButton $win $qEqp
    $walker = [System.Windows.Automation.TreeWalker]::ControlViewWalker
    $combo = $null; $node = $qEqp
    for ($i = 0; $i -lt 4 -and $node; $i++) { try { $ec = $null; if ($node.TryGetCurrentPattern([System.Windows.Automation.ExpandCollapsePattern]::Pattern, [ref]$ec)) { $combo = $node; break } } catch { }; try { $node = $walker.GetParent($node) } catch { break } }
    Log ("  下拉鈕=" + $(if ($btn) { 'ok' } else { '找不到' }) + "  有 ExpandCollapsePattern 的祖先=" + $(if ($combo) { $combo.Current.ControlType.ProgrammaticName } else { '無' }))
    $h = Get-KeyTarget $qEqp
    $got = $false
    # 2a：ExpandCollapse 開清單 → PostMessage 打字 → Tab
    if ($combo -and -not $got) {
        try {
            $ec = $null; $combo.TryGetCurrentPattern([System.Windows.Automation.ExpandCollapsePattern]::Pattern, [ref]$ec) | Out-Null
            $ec.Expand(); Start-Sleep -Milliseconds 600
            $n = Count-PopupItems $win
            Log "  ExpandCollapse.Expand 之後看得到的清單項目 $n 個"
            try { $qEqp.SetFocus() } catch { }
            Post-SelectAllDelete $h; Post-Text $h $Eqpid; Start-Sleep -Milliseconds 600; Post-Key $h 0x09; Start-Sleep -Milliseconds 800
            $now = Get-ElementValue $qEqp
            $got = ($now.Trim() -eq $Eqpid)
            Result 'T2a EQPID：ExpandCollapse 開清單 + PostMessage 打字 + Tab' $got "畫面值「$now」"
        } catch { Result 'T2a EQPID：ExpandCollapse 開清單 + PostMessage 打字 + Tab' $false $_.Exception.Message }
    }
    # 2b：下拉鈕 InvokePattern 開清單 → PostMessage 打字 → Tab
    if ($btn -and -not $got) {
        try {
            $how = Invoke-Pattern $btn
            Start-Sleep -Milliseconds 600
            $n = Count-PopupItems $win
            Log "  下拉鈕 $how 之後看得到的清單項目 $n 個"
            try { $qEqp.SetFocus() } catch { }
            Post-SelectAllDelete $h; Post-Text $h $Eqpid; Start-Sleep -Milliseconds 600; Post-Key $h 0x09; Start-Sleep -Milliseconds 800
            $now = Get-ElementValue $qEqp
            $got = ($now.Trim() -eq $Eqpid)
            Result 'T2b EQPID：下拉鈕 Invoke 開清單 + PostMessage 打字 + Tab' $got "畫面值「$now」（鈕用 $how）"
        } catch { Result 'T2b EQPID：下拉鈕 Invoke 開清單 + PostMessage 打字 + Tab' $false $_.Exception.Message }
    }
    # 2c：PostMessage Alt+Down 開清單 → 打字 → Tab
    if (-not $got) {
        try {
            try { $qEqp.SetFocus() } catch { }
            Post-Key $h 0x28 $true; Start-Sleep -Milliseconds 600
            $n = Count-PopupItems $win
            Log "  PostMessage Alt+Down 之後看得到的清單項目 $n 個"
            Post-SelectAllDelete $h; Post-Text $h $Eqpid; Start-Sleep -Milliseconds 600; Post-Key $h 0x09; Start-Sleep -Milliseconds 800
            $now = Get-ElementValue $qEqp
            $got = ($now.Trim() -eq $Eqpid)
            Result 'T2c EQPID：PostMessage Alt+Down 開清單 + 打字 + Tab' $got "畫面值「$now」"
        } catch { Result 'T2c EQPID：PostMessage Alt+Down 開清單 + 打字 + Tab' $false $_.Exception.Message }
    }
    # 2d：打字 + 方向鍵 Down + Enter（不開清單）
    if (-not $got) {
        try {
            try { $qEqp.SetFocus() } catch { }
            Post-SelectAllDelete $h; Post-Text $h $Eqpid; Start-Sleep -Milliseconds 800; Post-Key $h 0x28; Start-Sleep -Milliseconds 300; Post-Key $h 0x0D; Start-Sleep -Milliseconds 800
            $now = Get-ElementValue $qEqp
            $got = ($now.Trim() -eq $Eqpid)
            Result 'T2d EQPID：PostMessage 打字 + Down + Enter' $got "畫面值「$now」"
        } catch { Result 'T2d EQPID：PostMessage 打字 + Down + Enter' $false $_.Exception.Message }
    }
    # 2e：純 ValuePattern（已知畫面會顯示但常被還原）
    if (-not $got) {
        $vp = $null
        if ($qEqp.TryGetCurrentPattern([System.Windows.Automation.ValuePattern]::Pattern, [ref]$vp)) {
            try { $vp.SetValue($Eqpid); Start-Sleep -Milliseconds 300; Post-Key $h 0x09; Start-Sleep -Milliseconds 800; $now = Get-ElementValue $qEqp; $got = ($now.Trim() -eq $Eqpid); Result 'T2e EQPID：ValuePattern.SetValue + Tab' $got "畫面值「$now」" } catch { Result 'T2e EQPID：ValuePattern.SetValue + Tab' $false $_.Exception.Message }
        } else { Result 'T2e EQPID：ValuePattern.SetValue + Tab' $false '沒有 ValuePattern' }
    }
    if (-not $got) { Log '  EQPID 所有背景方式都填不進去；T3 的查詢結果會沒有資料（或是上一次留下的 EQPID）' 'Yellow' }
}

# ===== T3：QUERY（InvokePattern）→ 結果列數、MONITOR NAME 是否都含關鍵字 =====
$rows = 0
if ($qBtn -and $qGrid) {
    $before = Get-GridRowCount $qGrid
    $how = Invoke-Pattern $qBtn
    if (-not $how) { Result 'T3 QUERY 按鈕 InvokePattern' $false '按鈕沒有 InvokePattern' }
    else {
        $ok = Wait-Until { (Get-GridRowCount $qGrid) -gt 0 -and (Get-GridRowCount $qGrid) -ne $before } 20
        Start-Sleep -Milliseconds 800
        $rows = Get-GridRowCount $qGrid
        $gp = Get-GridPattern $qGrid
        $nameCol = -1; $names = @()
        try {
            $tp = $null
            if ($qGrid.TryGetCurrentPattern([System.Windows.Automation.TablePattern]::Pattern, [ref]$tp)) { $hs = $tp.Current.GetColumnHeaders(); for ($i = 0; $i -lt $hs.Length; $i++) { if (([string]$hs[$i].Current.Name).Trim().ToUpper() -eq 'MONITOR NAME') { $nameCol = $i } } }
        } catch { }
        if ($gp -and $nameCol -ge 0) { for ($r = 0; $r -lt [Math]::Min($rows, 30); $r++) { try { $names += (Get-CellText $gp.GetItem($r, $nameCol)) } catch { } } }
        $allKw = ($names.Count -gt 0) -and (@($names | Where-Object { $_ -notmatch [regex]::Escape($Keyword) }).Count -eq 0)
        $allEqp = ($names.Count -gt 0) -and (@($names | Where-Object { $_ -notmatch ('^' + [regex]::Escape($Eqpid)) }).Count -eq 0)
        Result 'T3 QUERY（InvokePattern，不需前景）' ($rows -gt 0) ("之前 $before 列 → 現在 $rows 列（$how）")
        Log ("  MONITOR NAME 前幾列：" + (($names | Select-Object -First 8) -join ' / '))
        Result 'T3 結果是否都含關鍵字（= iAUTO 有認 T1 填的字）' $allKw ("$($names.Count) 列檢查，關鍵字「$Keyword」")
        Result 'T3 結果是否都是這台機台（= iAUTO 有認 T2 填的 EQPID）' $allEqp ("EQPID「$Eqpid」")
    }
}

# ===== T4：Query 結果表格選列（不動游標）=====
if ($qGrid -and $rows -gt 0) {
    $gp = Get-GridPattern $qGrid
    $target = [Math]::Min(1, $rows - 1)   # 第二列（只有一列就第一列）
    $cell = $null; try { $cell = $gp.GetItem($target, 0) } catch { }
    if (-not $cell) { Result 'T4 取得結果表格儲存格' $false "GetItem($target,0) 失敗" }
    else {
        $txt = Get-CellText $cell
        Log ("  目標列 $($target + 1)：「$txt」 hwnd=0x" + ([IntPtr]$cell.Current.NativeWindowHandle).ToString('X'))
        # 4a SelectionItemPattern
        $item = Get-RowItem $cell; $si = $null; $did = ''
        foreach ($e in @($item, $cell)) { if ($e -and -not $did) { try { if ($e.TryGetCurrentPattern([System.Windows.Automation.SelectionItemPattern]::Pattern, [ref]$si)) { $si.Select(); $did = $e.Current.ControlType.ProgrammaticName } } catch { } } }
        Start-Sleep -Milliseconds 500
        $sel = Test-RowSelected $qGrid $cell
        Result 'T4a 結果列用 SelectionItemPattern.Select' ($sel -eq $true) ("用在 " + $(if ($did) { $did } else { '（沒有 SelectionItemPattern）' }) + "，選取狀態=" + $(if ($null -eq $sel) { '讀不到' } else { $sel }))
        # 4b PostMessage 滑鼠點（不動游標）：先選別列（第一列）讓狀態有變化
        if ($sel -ne $true -or $rows -gt 1) {
            $other = $(if ($target -eq 0 -and $rows -gt 1) { 1 } else { 0 })
            $oc = $null; try { $oc = $gp.GetItem($other, 0) } catch { }
            $pt = Get-Center $cell
            if (-not $pt) { Result 'T4b 結果列用 PostMessage 滑鼠訊息' $false '目標列不在畫面上（可能要捲動）' }
            else {
                $bg2 = Ensure-Background
                $hc = [NpwProbe]::PostClick($script:MainHwnd, $pt.X, $pt.Y, $false)
                Start-Sleep -Milliseconds 600
                $sel2 = Test-RowSelected $qGrid $cell
                Result 'T4b 結果列用 PostMessage 滑鼠訊息（不動游標、不需前景）' ($sel2 -eq $true) ("送到 " + [NpwProbe]::Describe($hc) + "，選取狀態=" + $(if ($null -eq $sel2) { '讀不到' } else { $sel2 }) + "，iAUTO 在背景=$bg2")
            }
        }
    }
}

# ===== T5（-AllowAdd）：ADD（InvokePattern）→ 雙擊 Create NC Action 列（PostMessage）開細項頁 → CANCEL =====
if ($AllowAdd -and $qGrid -and $aGrid -and $rows -gt 0) {
    $qAdd = Find-Control $win 'BTN_QADD'
    if (-not $qAdd) { Result 'T5 ADD 按鈕' $false '找不到 BTN_QADD' }
    else {
        $n0 = Get-GridRowCount $aGrid
        $how = Invoke-Pattern $qAdd
        $ok = Wait-Until { (Get-GridRowCount $aGrid) -gt $n0 } 15
        $n1 = Get-GridRowCount $aGrid
        Result 'T5a Query 區 ADD（InvokePattern）' $ok "Create NC Action $n0 → $n1 列（$how）"
        if ($ok) {
            $gpA = Get-GridPattern $aGrid
            $rc = $null; try { $rc = $gpA.GetItem($n1 - 1, 0) } catch { }
            $pt = $null; if ($rc) { $pt = Get-Center $rc }
            if (-not $pt) { Result 'T5b 雙擊 Create NC Action 列（PostMessage）' $false '新列不在畫面上' }
            else {
                $bg3 = Ensure-Background
                $hc = [NpwProbe]::PostClick($script:MainHwnd, $pt.X, $pt.Y, $true)
                $opened = Wait-Until { $c = Find-Control $win 'BTN_CONFIRM'; $c -and -not $c.Current.IsOffscreen } 10
                Result 'T5b 雙擊 Create NC Action 列（PostMessage，不動游標）開細項頁' $opened ("送到 " + [NpwProbe]::Describe($hc) + "，iAUTO 在背景=$bg3")
                if ($opened) {
                    Start-Sleep -Milliseconds 800
                    $cancel = Find-Control $win 'BTN_SF_CANCEL'
                    if ($cancel) { $how2 = Invoke-Pattern $cancel; $back = Wait-Until { $a = Find-Control $win 'BTN_ADD_ACTION'; $a -and -not $a.Current.IsOffscreen } 10; Result 'T5c 細項頁 CANCEL（InvokePattern）回第一頁' $back "（$how2）" }
                    else { Log '  找不到細項頁 CANCEL 按鈕，請手動關閉' 'Yellow' }
                }
            }
            Log '  Create NC Action 留了一列，請手動按 RESET（本實驗不會 SUBMIT）' 'Yellow'
        }
    }
} elseif (-not $AllowAdd) { Log 'T5（ADD / 雙擊開細項頁）未執行：要測請加 -AllowAdd' }

$cur1 = Cursor-Pos
Log ("游標位置 開始 $cur0 → 結束 $cur1（相同 = 全程沒動游標）")
[System.IO.File]::WriteAllText($Out, $sb.ToString(), (New-Object System.Text.UTF8Encoding($false)))
Write-Host "已輸出 $Out，請把內容貼給我" -ForegroundColor Green
