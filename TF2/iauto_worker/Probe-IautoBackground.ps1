#   背景輸入實驗：測試「iAUTO 視窗不在最前面」時，哪些操作方式還能把值填進去 / 選到列 / 開細項，
#   用來決定背景工具哪些步驟可以不碰滑鼠鍵盤（完全背景作業的可行性）。
#
#   準備：在 iAUTO 開到「Full Auto → NPW Customization 延測」，按 NEW 讓下方 Query NPW Monitor 區可以用，
#         Create NC Action 表格是空的。然後執行 Probe-IautoBackground.cmd（本視窗會自己跳到最前面，iAUTO 留在後面）。
#         執行中不用動滑鼠鍵盤，約 1 分鐘；結束後把 iauto_bg_probe.txt 的內容貼給我。
#
#   用法：
#     powershell -STA -ExecutionPolicy Bypass -File Probe-IautoBackground.ps1 -Eqpid NISACVD-B01 -Keyword _DAILY_ -Eqpid2 NISACVD-B02 -Keyword2 _XFER
#     （方式 A 用 Eqpid / Keyword，方式 B 用 Eqpid2 / Keyword2，兩組要不一樣，查詢結果才分得出是哪次填的）
#     -AllowAdd   也測 ADD（把選到的列加進 Create NC Action）和「雙擊開細項頁」，做完會自己按細項頁 CANCEL，
#                 但 Create NC Action 會留一列，請事後手動 RESET（不會 SUBMIT）
#
#   第四版：開始前、每次 QUERY 後、結束前都會自動找 iAUTO 的訊息視窗（ERROR INFORMATION…）記下文字並按 OK 關掉；
#           EQPID 填之前先在背景把下拉清單開一次（下拉鈕 InvokePattern / PostMessage 點擊 / Alt+Down），
#           RESET → NEW 之後清單沒載入時直接填會被清掉。可以直接按 RESET → NEW 後執行，不必先手動填 EQPID。
#   第五版：第四版三種背景開清單都沒開出來，所以加診斷：印 EQPID 文字框的祖先（是不是 ComboBox）、每次操作後同程序視窗 /
#           主視窗內的清單容器；開清單再多試 F4、祖先 ExpandCollapse，最後對照組「真的點一下下拉鈕」（游標會動約 0.2 秒再移回）。
#           取焦點改用 PostMessage 點文字框（SetFocus 可能把 iAUTO 叫到前面），失敗再退回 SetFocus，並記錄前景變化。
#   第六版：-ManualOpen（Probe-IautoBackground-Manual.cmd）：倒數 10 秒請使用者自己點開 EQPID 清單，然後把同程序視窗和
#           文字框下方所有元素整棵印出來、存截圖，看清單在 UIA 裡到底長什麼樣；每次開清單嘗試後也會把 EQPID 附近畫面存到
#           probe_shots\*.png（請連同 iauto_bg_probe.txt 一起貼）。
#
#   每個測試都是：先把本視窗切到最前面（iAUTO 在背景）→ 用某種方式操作 → 讀 iAUTO 畫面驗證。
#   方式：uia      = UI Automation 的 pattern（ValuePattern.SetValue / InvokePattern / SelectionItemPattern / ExpandCollapse）
#         postkey  = 用 PostMessage 直接對 iAUTO 的視窗送 WM_KEYDOWN / WM_CHAR（不經過鍵盤焦點、不需要在最前面）
#         postmouse= 用 PostMessage 對座標下的子視窗送 WM_LBUTTONDOWN / UP / DBLCLK（不動游標）
param(
    [string]$ConfigPath = '',
    [string]$Eqpid = 'NISACVD-B01',
    [string]$Keyword = '_DAILY_',
    [string]$Eqpid2 = 'NISACVD-B02',
    [string]$Keyword2 = '_XFER',
    [switch]$AllowAdd,
    [switch]$ManualOpen,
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
    [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
    [DllImport("user32.dll")] public static extern void mouse_event(uint flags, int dx, int dy, uint data, UIntPtr extra);
    public static IntPtr MakeLParam(int x, int y) { return (IntPtr)((y << 16) | (x & 0xFFFF)); }
    // 真的點一下（對照組）：游標移過去按一下再移回原位，前後約 0.2 秒
    public static void RealClick(int x, int y) {
        POINT old; GetCursorPos(out old);
        SetCursorPos(x, y); System.Threading.Thread.Sleep(60);
        mouse_event(0x02, 0, 0, 0, UIntPtr.Zero); System.Threading.Thread.Sleep(40); mouse_event(0x04, 0, 0, 0, UIntPtr.Zero);
        System.Threading.Thread.Sleep(80); SetCursorPos(old.X, old.Y);
    }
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
    // 文字只送 WM_CHAR：WPF 的訊息迴圈會對 WM_KEYDOWN 再做 TranslateMessage，多送 KEYDOWN 每個字會被打兩次
    public static void PostChar(IntPtr h, char ch) {
        PostMessage(h, 0x102, (IntPtr)((int)ch), (IntPtr)1);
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
    // 雙擊的各種送法（WPF 自己算兩次按下的間隔；背景視窗 SetCapture 會失敗，可能影響計數）
    //   two      = 兩次完整單擊（DOWN/UP, 120ms, DOWN/UP），不送 DBLCLK
    //   fast     = DOWN/UP/DBLCLK/UP 一次全部送出不等待
    //   send     = 和 fast 一樣但用 SendMessage（同步）
    //   nomove   = DOWN, DBLCLK, UP（沒有 MOUSEMOVE、中間沒有 UP）
    public static IntPtr PostDbl(IntPtr top, int sx, int sy, string mode) {
        IntPtr h = ChildAt(top, sx, sy);
        POINT p; p.X = sx; p.Y = sy; ScreenToClient(h, ref p);
        IntPtr lp = MakeLParam(p.X, p.Y);
        if (mode == "two") {
            PostMessage(h, 0x200, IntPtr.Zero, lp); PostMessage(h, 0x201, (IntPtr)1, lp); PostMessage(h, 0x202, IntPtr.Zero, lp);
            System.Threading.Thread.Sleep(120);
            PostMessage(h, 0x200, IntPtr.Zero, lp); PostMessage(h, 0x201, (IntPtr)1, lp); PostMessage(h, 0x202, IntPtr.Zero, lp);
        } else if (mode == "fast") {
            PostMessage(h, 0x200, IntPtr.Zero, lp); PostMessage(h, 0x201, (IntPtr)1, lp); PostMessage(h, 0x202, IntPtr.Zero, lp);
            PostMessage(h, 0x203, (IntPtr)1, lp); PostMessage(h, 0x202, IntPtr.Zero, lp);
        } else if (mode == "send") {
            SendMessage(h, 0x200, IntPtr.Zero, lp); SendMessage(h, 0x201, (IntPtr)1, lp); SendMessage(h, 0x202, IntPtr.Zero, lp);
            SendMessage(h, 0x203, (IntPtr)1, lp); SendMessage(h, 0x202, IntPtr.Zero, lp);
        } else {
            PostMessage(h, 0x201, (IntPtr)1, lp); PostMessage(h, 0x203, (IntPtr)1, lp); PostMessage(h, 0x202, IntPtr.Zero, lp);
        }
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
# 用 ValuePattern 把文字框清空（Ctrl+A 這種組合鍵用 PostMessage 送不進 WPF：它看的是真實鍵盤狀態）
function Clear-Edit($el) {
    $vp = $null
    if ($el.TryGetCurrentPattern([System.Windows.Automation.ValuePattern]::Pattern, [ref]$vp)) { $vp.SetValue(''); Start-Sleep -Milliseconds 150 }
}
# 讓文字框取得焦點：$script:FocusMode = 'post'（PostMessage 點一下文字框，不會把 iAUTO 叫到前面）或 'uia'（AutomationElement.SetFocus，
# 第五版實驗發現它可能會把 iAUTO 叫到前面）。每次都記下操作後 iAUTO 是否變前景
function Focus-Probe($el) {
    $fgBefore = ([NpwProbe]::GetForegroundWindow() -eq $script:MainHwnd)
    if ($script:FocusMode -eq 'uia') { try { $el.SetFocus() } catch { } }
    else { $pt = Get-Center $el; if ($pt) { [void][NpwProbe]::PostClick($script:MainHwnd, $pt.X, $pt.Y, $false) } else { try { $el.SetFocus() } catch { } } }
    Start-Sleep -Milliseconds 200
    $fgAfter = ([NpwProbe]::GetForegroundWindow() -eq $script:MainHwnd)
    if ($fgAfter -ne $fgBefore) { Log ("    焦點方式 $($script:FocusMode)：iAUTO 前景 $fgBefore → $fgAfter") 'Yellow' }
}
$script:FocusMode = 'post'
# 方式 A：取得焦點 → ValuePattern.SetValue → PostMessage Tab 離開
function Set-ValueAndTab($el, [IntPtr]$h, [string]$v) {
    Focus-Probe $el
    $vp = $null
    if (-not $el.TryGetCurrentPattern([System.Windows.Automation.ValuePattern]::Pattern, [ref]$vp)) { throw '沒有 ValuePattern' }
    $vp.SetValue($v); Start-Sleep -Milliseconds 400
    Post-Key $h 0x09; Start-Sleep -Milliseconds 800
}
# 方式 B：取得焦點 → SetValue('') 清空 → PostMessage 只送 WM_CHAR 逐字打 → Tab 離開
function Type-ValueAndTab($el, [IntPtr]$h, [string]$v) {
    Focus-Probe $el
    Clear-Edit $el
    Post-Text $h $v; Start-Sleep -Milliseconds 600
    Post-Key $h 0x09; Start-Sleep -Milliseconds 800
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
# 找 iAUTO 的訊息視窗（ERROR INFORMATION / Dialog…）：同程序的其他頂層視窗，或主視窗內有 OK / YES 按鈕且沒有輸入欄位的小面板
# 回傳 @{ Title; Texts; Button }
function Find-ProbeDialogs($win) {
    $btnRx = '^\s*_?(yes|ok|確定|是|確認|close|關閉)\s*$'
    $found = @()
    foreach ($w in (Get-ProcessPopups $win)) {
        try {
            if ($w.Current.ControlType.ProgrammaticName -ne 'ControlType.Window') { continue }
            $d = Read-ProbeDialog $w ([string]$w.Current.Name) $btnRx
            if ($d) { $found += $d }
        } catch { }
    }
    $wb = $null; try { $wb = $win.Current.BoundingRectangle } catch { }
    $walker = [System.Windows.Automation.TreeWalker]::ControlViewWalker
    $seen = @{}
    foreach ($b in $win.FindAll($TS::Descendants, (New-Object System.Windows.Automation.PropertyCondition($AE::ControlTypeProperty, [System.Windows.Automation.ControlType]::Button)))) {
        try {
            if ($b.Current.IsOffscreen -or ([string]$b.Current.Name) -notmatch $btnRx) { continue }
            # 往上找到一個「不到主視窗 6 成大」而且名字像訊息視窗的容器
            $node = $walker.GetParent($b); $hit = $null
            for ($i = 0; $i -lt 8 -and $node; $i++) {
                if ($node -eq $win) { break }
                $nb = $node.Current.BoundingRectangle
                if ($wb -and -not $wb.IsEmpty -and $nb.Width * $nb.Height -gt 0.6 * $wb.Width * $wb.Height) { break }
                if (([string]$node.Current.Name) -match 'ERROR|INFORMATION|DIALOG|Message|訊息|錯誤|警告|Warning|Confirm|確認') { $hit = $node; break }
                $node = $walker.GetParent($node)
            }
            if (-not $hit) { continue }
            $k = [string]$hit.GetHashCode(); if ($seen.ContainsKey($k)) { continue }; $seen[$k] = $true
            $d = Read-ProbeDialog $hit ([string]$hit.Current.Name) $btnRx
            if ($d) { $found += $d }
        } catch { }
    }
    return ,$found
}
function Read-ProbeDialog($root, [string]$title, [string]$btnRx) {
    $texts = @(); $btn = $null; $hasInput = $false; $nBtn = 0
    foreach ($t in $root.FindAll($TS::Descendants, [System.Windows.Automation.Condition]::TrueCondition)) {
        try {
            $ct = $t.Current.ControlType.ProgrammaticName; $nm = [string]$t.Current.Name
            if ($ct -eq 'ControlType.Button') { if ($nm) { $nBtn++ }; if (-not $btn -and $nm -match $btnRx) { $btn = $t }; continue }
            if ($ct -match 'Edit|ComboBox|DataGrid|Table|Calendar') { $hasInput = $true }
            if ($ct -match 'Edit|Document|Text') {
                $vp = $null; $tp = $null
                try { if ($t.TryGetCurrentPattern([System.Windows.Automation.ValuePattern]::Pattern, [ref]$vp)) { $v = [string]$vp.Current.Value; if ($v.Trim()) { $texts += $v.Trim(); continue } } } catch { }
                try { if ($t.TryGetCurrentPattern([System.Windows.Automation.TextPattern]::Pattern, [ref]$tp)) { $v = [string]$tp.DocumentRange.GetText(500); if ($v.Trim()) { $texts += $v.Trim(); continue } } } catch { }
            }
            if ($nm -and $nm -ne $title -and $ct -match 'Text|Edit|Document|Pane|Custom|Group') { $texts += $nm }
        } catch { }
    }
    if (-not $btn -or $nBtn -gt 3 -or $hasInput) { return $null }
    return @{ Title = $title; Texts = @($texts | Select-Object -Unique); Button = $btn }
}
# 關掉所有訊息視窗：先用按鈕的 InvokePattern，沒有就送 PostMessage 點擊；回傳關掉幾個
function Close-ProbeDialogs($win, [string]$label) {
    $n = 0
    for ($round = 0; $round -lt 4; $round++) {
        $ds = Find-ProbeDialogs $win
        if ($ds.Count -eq 0) { break }
        foreach ($d in $ds) {
            $bn = [string]$d.Button.Current.Name
            Log ("  $label 訊息視窗「" + $d.Title + "」：" + (($d.Texts | Where-Object { $_ -notmatch '^\s*_?(OK|YES|NO|CANCEL|確定|取消|是|否)\s*$' }) -join ' | ') + "  → 按「$bn」") 'Yellow'
            $how = ''
            try { $ip = $null; if ($d.Button.TryGetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern, [ref]$ip)) { $ip.Invoke(); $how = 'InvokePattern' } } catch { }
            if (-not $how) { $pt = Get-Center $d.Button; if ($pt) { [void][NpwProbe]::PostClick((Get-TopHwnd $d.Button), $pt.X, $pt.Y, $false); $how = 'PostMessage 點擊' } }
            Log ("    關閉方式：$how")
            $n++
        }
        Start-Sleep -Milliseconds 700
    }
    return $n
}
function Get-TopHwnd($el) {
    $h = [IntPtr]::Zero
    try { $h = [IntPtr]$el.Current.NativeWindowHandle } catch { }
    if ($h -eq [IntPtr]::Zero) { return $script:MainHwnd }
    return $h
}

# ---------- 開始 ----------
$win = $null
$rx = $App.windowTitleRegex
foreach ($w in $AE::RootElement.FindAll($TS::Children, [System.Windows.Automation.Condition]::TrueCondition)) { try { if ($w.Current.Name -match $rx) { $win = $w; break } } catch { } }
if (-not $win) { Write-Host "找不到 iAUTO 視窗（$rx），請先開啟並登入 iAUTO、開到延測畫面" -ForegroundColor Red; exit 1 }
$script:MainHwnd = [IntPtr]$win.Current.NativeWindowHandle
Log ("iAUTO 視窗：" + $win.Current.Name + "  hwnd=" + [NpwProbe]::Describe($script:MainHwnd) + "  pid=" + $win.Current.ProcessId) 'Cyan'
Log ("參數：方式 A 用 EQPID=$Eqpid 關鍵字=$Keyword；方式 B 用 EQPID=$Eqpid2 關鍵字=$Keyword2；AllowAdd=" + $AllowAdd.IsPresent)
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

# ===== T0a：開始前先把擋住的訊息視窗（ERROR INFORMATION 之類）關掉 =====
$closed0 = Close-ProbeDialogs $win 'T0a'
Log ("T0a 開始前關掉 $closed0 個訊息視窗" + $(if ($closed0 -eq 0) { '（沒有擋住的視窗）' } else { '' }))

function Test-Fg { return ([NpwProbe]::GetForegroundWindow() -eq $script:MainHwnd) }
# 把 EQPID 文字框附近（往下 420px、往右 350px）的螢幕畫面存成 PNG（probe_shots\<名稱>.png），看清單到底有沒有開
$script:ShotDir = Join-Path $ScriptDir 'probe_shots'
function Save-Region($el, [string]$name) {
    try {
        $b = $el.Current.BoundingRectangle
        if ($b.IsEmpty) { return }
        if (-not (Test-Path $script:ShotDir)) { New-Item -ItemType Directory -Path $script:ShotDir | Out-Null }
        $x = [int]($b.Left - 60); $y = [int]($b.Top - 40); $w = [int]($b.Width + 420); $h = [int]($b.Height + 460)
        $bmp = New-Object System.Drawing.Bitmap($w, $h)
        $g = [System.Drawing.Graphics]::FromImage($bmp)
        $g.CopyFromScreen($x, $y, 0, 0, (New-Object System.Drawing.Size($w, $h)))
        $g.Dispose()
        $safe = ($name -replace '[^\w\-]', '_')
        $p = Join-Path $script:ShotDir ("$safe.png")
        $bmp.Save($p, [System.Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()
        Log ("      截圖：$p")
    } catch { Log ("      截圖失敗：" + $_.Exception.Message) }
}
# 把一棵 UIA 子樹（最多 $max 行）印出來：類型 / name / id / class / 位置
function Dump-Tree($root, [int]$max, [string]$label) {
    $n = 0
    try {
        foreach ($e in $root.FindAll($TS::Descendants, [System.Windows.Automation.Condition]::TrueCondition)) {
            try {
                $b = $e.Current.BoundingRectangle
                Log ("        $label " + $e.Current.ControlType.ProgrammaticName.Replace('ControlType.', '') + " 「" + $e.Current.Name + "」 id=" + $e.Current.AutomationId + " class=" + $e.Current.ClassName + " at " + [int]$b.Left + "," + [int]$b.Top + "," + [int]$b.Width + "," + [int]$b.Height + $(if ($e.Current.IsOffscreen) { ' 隱藏' } else { '' }))
            } catch { }
            $n++; if ($n -ge $max) { Log "        $label …（只印前 $max 個）"; break }
        }
    } catch { }
}
# -ManualOpen：請使用者自己點一下 EQPID 下拉鈕把清單打開，然後把「同程序視窗」和「主視窗內文字框下方所有元素」整棵印出來，
# 看清單在 UIA 裡長什麼樣（第五版的對照組「真的點一下」也沒偵測到清單，要知道是沒開還是看不到）
function Manual-OpenDump($el, [IntPtr]$h) {
    Write-Host ''
    Write-Host '>>> 請在 10 秒內切到 iAUTO，用滑鼠點一下 Query 區 EQPID 右邊的下拉箭頭，讓清單開著不要關，然後不要再動 <<<' -ForegroundColor Yellow
    for ($i = 10; $i -gt 0; $i--) { Write-Host "  $i" -NoNewline -ForegroundColor Yellow; Start-Sleep 1 }
    Write-Host ''
    Log ("T0c 手動開清單後：iAUTO 在前景=" + (Test-Fg) + "，前景視窗=" + [NpwProbe]::Describe([NpwProbe]::GetForegroundWindow()))
    Save-Region $el 'T0c_manual_open'
    [void](Dump-Lists $win $el 'T0c' $true)
    foreach ($w in (Get-ProcessPopups $win)) {
        try { Log ("      T0c 同程序視窗樹：" + $w.Current.ControlType.ProgrammaticName.Replace('ControlType.', '') + " 「" + $w.Current.Name + "」 class=" + $w.Current.ClassName + " hwnd=" + [NpwProbe]::Describe([IntPtr]$w.Current.NativeWindowHandle)) } catch { }
        Dump-Tree $w 60 'T0c'
    }
    # 主視窗內、文字框下方 450px 內、在畫面上的所有元素
    $ar = $el.Current.BoundingRectangle; $n = 0
    foreach ($e in $win.FindAll($TS::Descendants, [System.Windows.Automation.Condition]::TrueCondition)) {
        try {
            if ($e.Current.IsOffscreen) { continue }
            $b = $e.Current.BoundingRectangle
            if ($b.Top -lt $ar.Top -or $b.Top -gt $ar.Bottom + 450 -or $b.Right -lt $ar.Left - 50 -or $b.Left -gt $ar.Right + 350) { continue }
            if ($b.Width -gt 1200) { continue }
            Log ("        T0c 主視窗內 " + $e.Current.ControlType.ProgrammaticName.Replace('ControlType.', '') + " 「" + $e.Current.Name + "」 id=" + $e.Current.AutomationId + " class=" + $e.Current.ClassName + " at " + [int]$b.Left + "," + [int]$b.Top + "," + [int]$b.Width + "," + [int]$b.Height)
            $n++; if ($n -ge 80) { Log '        T0c …（只印前 80 個）'; break }
        } catch { }
    }
    # 清單開著時直接 SetValue + Tab 看留不留得住
    try {
        $vp = $null
        if ($el.TryGetCurrentPattern([System.Windows.Automation.ValuePattern]::Pattern, [ref]$vp)) { $vp.SetValue($Eqpid); Start-Sleep -Milliseconds 400; Post-Key $h 0x09; Start-Sleep -Milliseconds 800 }
        $now = Get-ElementValue $el
        Result 'T0c 清單手動開著時 SetValue + PostMessage Tab' (($now.Trim()) -eq $Eqpid) "畫面值「$now」"
        Save-Region $el 'T0c_after_setvalue'
    } catch { Result 'T0c 清單手動開著時 SetValue + PostMessage Tab' $false $_.Exception.Message }
    Log ("T0c 之後：清單項目=" + (Dump-Lists $win $el 'T0c' $false) + "，iAUTO 在前景=" + (Test-Fg))
    [void](Ensure-Background)
}
function Pats($el) { return ((@($el.GetSupportedPatterns()) | ForEach-Object { $_.ProgrammaticName.Replace('PatternIdentifiers.Pattern', '') }) -join ',') }
# 現在看得到的清單：同程序的其他頂層視窗（Popup）裡的項目數，加上主視窗內「文字框下方 400px 內」的 ListItem / DataItem；
# $verbose = 把每個同程序視窗和主視窗內的 List 類容器印出來（看清單到底長在哪）
function Dump-Lists($win, $el, [string]$label, [bool]$verbose) {
    $ar = $null; try { $ar = $el.Current.BoundingRectangle } catch { }
    $n = 0
    foreach ($w in (Get-ProcessPopups $win)) {
        $cnt = 0
        try { foreach ($e in $w.FindAll($TS::Descendants, [System.Windows.Automation.Condition]::TrueCondition)) { try { if ($e.Current.ControlType.ProgrammaticName -match 'ListItem|DataItem|MenuItem') { $cnt++ } } catch { } } } catch { }
        if ($verbose) { try { $b = $w.Current.BoundingRectangle; Log ("      $label 同程序視窗：" + $w.Current.ControlType.ProgrammaticName.Replace('ControlType.', '') + " name=「" + $w.Current.Name + "」 class=" + $w.Current.ClassName + " at " + [int]$b.Left + "," + [int]$b.Top + "," + [int]$b.Width + "," + [int]$b.Height + " 項目=$cnt 隱藏=" + $w.Current.IsOffscreen) } catch { } }
        $n += $cnt
    }
    $m = 0; $shown = 0
    foreach ($e in $win.FindAll($TS::Descendants, [System.Windows.Automation.Condition]::TrueCondition)) {
        try {
            $ct = $e.Current.ControlType.ProgrammaticName
            if ($ct -notmatch 'ListItem|DataItem|List$|Custom|Pane|Group') { continue }
            if ($e.Current.IsOffscreen) { continue }
            $b = $e.Current.BoundingRectangle
            if ($ar -and ($b.Top -lt $ar.Bottom - 5 -or $b.Top -gt $ar.Bottom + 400 -or $b.Right -lt $ar.Left - 50 -or $b.Left -gt $ar.Right + 300)) { continue }
            if ($ct -match 'ListItem|DataItem') { $m++ }
            elseif ($verbose -and $shown -lt 8 -and ($e.Current.ClassName -match 'Popup|List|Drop|Complete|Combo|Scroll' -or $ct -match 'List$')) { $shown++; Log ("      $label 主視窗內容器：" + $ct.Replace('ControlType.', '') + " name=「" + $e.Current.Name + "」 id=" + $e.Current.AutomationId + " class=" + $e.Current.ClassName + " at " + [int]$b.Left + "," + [int]$b.Top + "," + [int]$b.Width + "," + [int]$b.Height) }
        } catch { }
    }
    if ($verbose) { Log "      $label 同程序視窗項目合計=$n，主視窗內文字框下方項目=$m" }
    return ($n + $m)
}
# EQPID 文字框往上 5 層祖先：類型 / class / id / patterns（看它是不是 ComboBox、有沒有 ExpandCollapse）；回傳有 ExpandCollapsePattern 的元素
function Dump-Ancestors($el, [string]$label) {
    $walker = [System.Windows.Automation.TreeWalker]::ControlViewWalker
    $node = $el; $found = @()
    for ($i = 0; $i -lt 5; $i++) {
        try { $node = $walker.GetParent($node) } catch { break }
        if (-not $node -or $node -eq $win) { break }
        try {
            $b = $node.Current.BoundingRectangle
            Log ("    $label 祖先$($i + 1)：" + $node.Current.ControlType.ProgrammaticName.Replace('ControlType.', '') + " name=「" + $node.Current.Name + "」 id=" + $node.Current.AutomationId + " class=" + $node.Current.ClassName + " size=" + [int]$b.Width + "x" + [int]$b.Height + " patterns=" + (Pats $node))
            $p = $null; if ($node.TryGetCurrentPattern([System.Windows.Automation.ExpandCollapsePattern]::Pattern, [ref]$p)) { $found += $node }
        } catch { }
    }
    return ,$found
}
# 在背景把 EQPID 下拉清單開一次（RESET → NEW 之後清單還沒載入，直接填會被清掉）
# 依序試：下拉鈕 InvokePattern / 下拉鈕 PostMessage 點擊 / F4 / Alt+Down / 祖先 ExpandCollapse / 最後對照組：真的點一下下拉鈕（游標會動 0.2 秒）
# 開了就送 Esc 關掉，回傳用到的方式；$script:ListOpenedBy 記最後一次成功方式
function Open-EqpidList($el, [IntPtr]$h, [string]$label) {
    $btn = $null; try { $btn = Find-RowButton $win $el } catch { }
    Log ("  $label EQPID 下拉鈕：" + $(if ($btn) { '找到 ' + $btn.Current.ControlType.ProgrammaticName.Replace('ControlType.', '') + ' 「' + $btn.Current.Name + '」 id=' + $btn.Current.AutomationId + ' class=' + $btn.Current.ClassName + ' patterns=' + (Pats $btn) } else { '找不到' }))
    $expanders = Dump-Ancestors $el $label
    [void](Dump-Lists $win $el "$label 開始前" $true)
    $ways = @()
    if ($btn) { $ways += 'invoke'; $ways += 'click' }
    $ways += 'f4'; $ways += 'altdown'
    if ($expanders.Count -gt 0) { $ways += 'expand' }
    if ($btn) { $ways += 'real' }
    foreach ($way in $ways) {
        $before = Dump-Lists $win $el $label $false
        # 先讓文字框有焦點：送一下 PostMessage 點擊（不會把視窗叫到前面）
        $pt0 = Get-Center $el
        if ($pt0) { [void][NpwProbe]::PostClick($script:MainHwnd, $pt0.X, $pt0.Y, $false); Start-Sleep -Milliseconds 200 }
        $fg0 = Test-Fg
        $how = ''
        if ($way -eq 'invoke') { $how = Invoke-Pattern $btn; if ($how) { $how = "下拉鈕 $how" } else { Log "    $label 下拉鈕沒有 InvokePattern / SelectionItemPattern" } }
        elseif ($way -eq 'click') { $pt = Get-Center $btn; if ($pt) { [void][NpwProbe]::PostClick($script:MainHwnd, $pt.X, $pt.Y, $false); $how = 'PostMessage 點下拉鈕' } }
        elseif ($way -eq 'f4') { Post-Key $h 0x73 $false; $how = 'PostMessage F4' }
        elseif ($way -eq 'altdown') { Post-Key $h 0x28 $true; $how = 'PostMessage Alt+Down' }
        elseif ($way -eq 'expand') { foreach ($x in $expanders) { try { $p = $null; if ($x.TryGetCurrentPattern([System.Windows.Automation.ExpandCollapsePattern]::Pattern, [ref]$p)) { $p.Expand(); $how = '祖先 ExpandCollapsePattern.Expand' } } catch { Log "    $label Expand 失敗：$($_.Exception.Message)" } } }
        elseif ($way -eq 'real') { $pt = Get-Center $btn; if ($pt) { [NpwProbe]::RealClick($pt.X, $pt.Y); $how = '真的點下拉鈕（對照組，游標動了 0.2 秒）' } }
        if (-not $how) { continue }
        $opened = Wait-Until { (Dump-Lists $win $el $label $false) -gt $before } 4
        Save-Region $el "$label`_$way"
        $items = Dump-Lists $win $el "$label $way 之後" $true
        $exp = $false; foreach ($x in $expanders) { try { $p = $null; if ($x.TryGetCurrentPattern([System.Windows.Automation.ExpandCollapsePattern]::Pattern, [ref]$p)) { if ($p.Current.ExpandCollapseState -eq [System.Windows.Automation.ExpandCollapseState]::Expanded) { $exp = $true } } } catch { } }
        Log ("    $label $how → 清單項目 $before → $items，Expanded=$exp，iAUTO 在前景：操作前=$fg0 操作後=" + (Test-Fg))
        if ($opened -or $exp) {
            $script:ListOpenedBy = $how
            Post-Key $h 0x1B; Start-Sleep -Milliseconds 500
            Log ("    $label 已送 Esc 關清單，項目數=" + (Dump-Lists $win $el $label $false))
            return $how
        }
        Start-Sleep -Milliseconds 300
    }
    return ''
}

# 按 QUERY（InvokePattern）等結果，回傳 @{ Rows; Names }（MONITOR NAME 欄前 30 列）
function Run-Query([string]$label) {
    $before = Get-GridRowCount $qGrid
    $how = Invoke-Pattern $qBtn
    if (-not $how) { Result "$label QUERY 按鈕 InvokePattern" $false '按鈕沒有 InvokePattern'; return @{ Rows = 0; Names = @() } }
    # 結果可能跟上一次一樣多列：等 1.5 秒讓畫面刷新，再最多等 20 秒有資料
    Start-Sleep -Milliseconds 1500
    [void](Wait-Until { (Get-GridRowCount $qGrid) -gt 0 } 20)
    Start-Sleep -Milliseconds 800
    $n = Get-GridRowCount $qGrid
    $gp = Get-GridPattern $qGrid
    $nameCol = -1; $names = @()
    try {
        $tp = $null
        if ($qGrid.TryGetCurrentPattern([System.Windows.Automation.TablePattern]::Pattern, [ref]$tp)) { $hs = $tp.Current.GetColumnHeaders(); for ($i = 0; $i -lt $hs.Length; $i++) { if (([string]$hs[$i].Current.Name).Trim().ToUpper() -eq 'MONITOR NAME') { $nameCol = $i } } }
    } catch { }
    if ($gp -and $nameCol -ge 0) { for ($r = 0; $r -lt [Math]::Min($n, 30); $r++) { try { $names += (Get-CellText $gp.GetItem($r, $nameCol)) } catch { } } }
    Log ("  $label QUERY（$how）：之前 $before 列 → $n 列；MONITOR NAME 前幾列：" + (($names | Select-Object -First 8) -join ' / '))
    # QUERY 可能跳出 ERROR INFORMATION（例如 EQPID 空白）：記下文字並關掉，不然後面全部被擋住
    $dc = Close-ProbeDialogs $win $label
    if ($dc -gt 0) { Log ("  $label QUERY 後關掉 $dc 個訊息視窗（這次 QUERY 其實沒成功）") 'Yellow' }
    return @{ Rows = $n; Names = $names; Dialogs = $dc }
}
function Test-AllMatch($names, [string]$rx) { if (-not $names -or $names.Count -eq 0) { return $false }; return (@($names | Where-Object { $_ -notmatch $rx }).Count -eq 0) }

# ===== T1 + T2 + T3：Query 區 EQPID / MONITOR NAME 用兩種背景方式填，各 QUERY 一次，由結果驗證 iAUTO 有沒有真的認 =====
#   方式 A：ValuePattern.SetValue + PostMessage Tab（第一版實驗 EQPID 用這個成功）
#   方式 B：SetValue('') 清空 + PostMessage 只送 WM_CHAR 打字 + Tab（第一版送 KEYDOWN 會被 WPF 再翻譯一次而打兩遍，這版只送 WM_CHAR）
$rows = 0
if ($qEdit -and $qEqp -and $qBtn -and $qGrid) {
    $hE = Get-KeyTarget $qEqp; $hM = Get-KeyTarget $qEdit
    Log ("  鍵盤目標 hwnd=" + [NpwProbe]::Describe($hM))
    # ---- T0b：先在背景把 EQPID 清單開一次（RESET → NEW 後清單沒載入，填了會被清掉）----
    [void](Ensure-Background)
    $script:ListOpenedBy = ''
    if ($ManualOpen) { Manual-OpenDump $qEqp $hE } else { Log 'T0c（手動開清單傾印）未執行：要看清單在 UIA 裡長什麼樣請用 Probe-IautoBackground-Manual.cmd' }
    $openHow = Open-EqpidList $qEqp $hE 'T0b'
    $bgOpen = ($openHow -ne '' -and $openHow -notmatch '^真的點')
    Result 'T0b EQPID 下拉清單用背景方式開得起來' $bgOpen $(if ($bgOpen) { "用 $openHow" } elseif ($openHow) { "背景方式都沒開出清單，只有「真的點下拉鈕」開得出來" } else { '所有方式（含真的點一下）都沒偵測到清單，可能清單 UIA 看不到；看上面的「同程序視窗 / 主視窗內容器」診斷' })
    # ---- 方式 A（焦點用 PostMessage 點擊）----
    [void](Ensure-Background)
    $okA1 = $false; $okA2 = $false
    $script:FocusMode = 'post'
    try { Set-ValueAndTab $qEqp $hE $Eqpid; $now = Get-ElementValue $qEqp; $okA1 = ($now.Trim() -eq $Eqpid); Result 'T1a EQPID：SetValue + PostMessage Tab（焦點用 PostMessage 點擊）' $okA1 "畫面值「$now」（之前開清單：$(if ($openHow) { $openHow } else { '無' })）" } catch { Result 'T1a EQPID：SetValue + PostMessage Tab' $false $_.Exception.Message }
    # 沒填進去：改用 SetFocus 取焦點再試（第三次實驗成功的做法）
    if (-not $okA1) {
        $script:FocusMode = 'uia'
        try { Set-ValueAndTab $qEqp $hE $Eqpid; $now = Get-ElementValue $qEqp; $okA1 = ($now.Trim() -eq $Eqpid); Result 'T1a2 EQPID：SetValue + Tab（焦點用 SetFocus）' $okA1 "畫面值「$now」" } catch { Result 'T1a2 EQPID：SetValue + Tab（焦點用 SetFocus）' $false $_.Exception.Message }
    }
    # 還是沒有：再開一次清單（含真的點一下）後重填，驗證「清單有沒有載入」是不是關鍵
    if (-not $okA1) {
        $openHow2 = Open-EqpidList $qEqp $hE 'T1a3'
        try { Set-ValueAndTab $qEqp $hE $Eqpid; $now = Get-ElementValue $qEqp; $okA1 = ($now.Trim() -eq $Eqpid); Result 'T1a3 EQPID：開清單後再 SetValue + Tab' $okA1 "畫面值「$now」（開清單方式：$(if ($openHow2) { $openHow2 } else { '沒開出來' })）" } catch { Result 'T1a3 EQPID：開清單後再 SetValue + Tab' $false $_.Exception.Message }
    }
    Save-Region $qEqp 'T1a_after'
    if ($okA1) { Log ("  → EQPID 填得進去時的條件：焦點方式=$($script:FocusMode)，最後一次開清單方式=" + $(if ($script:ListOpenedBy) { $script:ListOpenedBy } else { '無' })) 'Green' }
    try { Set-ValueAndTab $qEdit $hM $Keyword; $now = Get-ElementValue $qEdit; $okA2 = ($now.Trim() -eq $Keyword); Result 'T1b MONITOR NAME 關鍵字：SetValue + PostMessage Tab' $okA2 "畫面值「$now」" } catch { Result 'T1b MONITOR NAME 關鍵字：SetValue + PostMessage Tab' $false $_.Exception.Message }
    $qa = Run-Query 'T1c'
    Result 'T1c 方式 A 後 QUERY：結果全是這台機台（iAUTO 認了 EQPID）' (Test-AllMatch $qa.Names ('^' + [regex]::Escape($Eqpid))) "$($qa.Rows) 列，EQPID「$Eqpid」"
    Result 'T1d 方式 A 後 QUERY：結果全含關鍵字（iAUTO 認了 MONITOR NAME）' (Test-AllMatch $qa.Names ([regex]::Escape($Keyword))) "$($qa.Rows) 列，關鍵字「$Keyword」"
    # ---- 方式 B（換另一台機台 / 另一個關鍵字，結果才分得出是不是這次填的）----
    [void](Ensure-Background)
    $okB1 = $false; $okB2 = $false
    try { Type-ValueAndTab $qEqp $hE $Eqpid2; $now = Get-ElementValue $qEqp; $okB1 = ($now.Trim() -eq $Eqpid2); Result 'T2a EQPID：清空 + PostMessage WM_CHAR 打字 + Tab' $okB1 "畫面值「$now」" } catch { Result 'T2a EQPID：清空 + PostMessage WM_CHAR 打字 + Tab' $false $_.Exception.Message }
    if (-not $okB1) {
        $openHow3 = Open-EqpidList $qEqp $hE 'T2a2'
        try { Type-ValueAndTab $qEqp $hE $Eqpid2; $now = Get-ElementValue $qEqp; $okB1 = ($now.Trim() -eq $Eqpid2); Result 'T2a2 EQPID：開清單後再 WM_CHAR 打字 + Tab' $okB1 "畫面值「$now」（開清單方式：$openHow3）" } catch { Result 'T2a2 EQPID：開清單後再 WM_CHAR 打字 + Tab' $false $_.Exception.Message }
    }
    try { Type-ValueAndTab $qEdit $hM $Keyword2; $now = Get-ElementValue $qEdit; $okB2 = ($now.Trim() -eq $Keyword2); Result 'T2b MONITOR NAME 關鍵字：清空 + PostMessage WM_CHAR 打字 + Tab' $okB2 "畫面值「$now」" } catch { Result 'T2b MONITOR NAME 關鍵字：清空 + PostMessage WM_CHAR 打字 + Tab' $false $_.Exception.Message }
    $qb = Run-Query 'T2c'
    Result 'T2c 方式 B 後 QUERY：結果全是這台機台（iAUTO 認了 EQPID）' (Test-AllMatch $qb.Names ('^' + [regex]::Escape($Eqpid2))) "$($qb.Rows) 列，EQPID「$Eqpid2」"
    Result 'T2d 方式 B 後 QUERY：結果全含關鍵字（iAUTO 認了 MONITOR NAME）' (Test-AllMatch $qb.Names ([regex]::Escape($Keyword2))) "$($qb.Rows) 列，關鍵字「$Keyword2」"
    # ---- 方式 C：關鍵字只用 SetValue 不送 Tab（對照組；第一版看起來不被認）----
    [void](Ensure-Background)
    try { $vp = $null; if ($qEdit.TryGetCurrentPattern([System.Windows.Automation.ValuePattern]::Pattern, [ref]$vp)) { $vp.SetValue($Keyword); Start-Sleep -Milliseconds 400 } } catch { }
    $qc = Run-Query 'T3'
    Result 'T3 對照：關鍵字只 SetValue 不送 Tab → QUERY 結果全含關鍵字' (Test-AllMatch $qc.Names ([regex]::Escape($Keyword))) "$($qc.Rows) 列，關鍵字「$Keyword」（EQPID 仍是 $Eqpid2）"
    $rows = $qc.Rows
} else { Log 'Query 區控制項不齊，T1–T3 略過' 'Yellow' }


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
                # 細項頁開了就按 CANCEL 回第一頁；回傳 $true = 有開
                $isOpen = { $c = Find-Control $win 'BTN_CONFIRM'; $c -and -not $c.Current.IsOffscreen }
                function Close-Detail([string]$label) {
                    Start-Sleep -Milliseconds 800
                    $cancel = Find-Control $win 'BTN_SF_CANCEL'
                    if ($cancel) { $how2 = Invoke-Pattern $cancel; $back = Wait-Until { $a = Find-Control $win 'BTN_ADD_ACTION'; $a -and -not $a.Current.IsOffscreen } 10; Result "$label 細項頁 CANCEL（InvokePattern）回第一頁" $back "（$how2）" }
                    else { Log '  找不到細項頁 CANCEL 按鈕，請手動關閉' 'Yellow' }
                }
                $opened = $false
                # 5b-1 原本的送法（DOWN/UP + 80ms + DBLCLK/UP）
                $bg3 = Ensure-Background
                $hc = [NpwProbe]::PostClick($script:MainHwnd, $pt.X, $pt.Y, $true)
                $opened = Wait-Until $isOpen 6
                Result 'T5b-1 雙擊：PostMessage DOWN/UP + DBLCLK/UP' $opened ("送到 " + [NpwProbe]::Describe($hc) + "，iAUTO 在背景=$bg3")
                if ($opened) { Close-Detail 'T5c' }
                # 5b-2 ~ 5b-5 其他送法，開了就停
                foreach ($mode in @('two', 'fast', 'send', 'nomove')) {
                    if ($opened) { break }
                    [void](Ensure-Background)
                    # 每次換送法前重新取列的座標（表格可能重繪）
                    try { $rc = $gpA.GetItem($n1 - 1, 0); $p2 = Get-Center $rc; if ($p2) { $pt = $p2 } } catch { }
                    $hc = [NpwProbe]::PostDbl($script:MainHwnd, $pt.X, $pt.Y, $mode)
                    $opened = Wait-Until $isOpen 6
                    Result "T5b-$mode 雙擊：$mode" $opened ("送到 " + [NpwProbe]::Describe($hc))
                    if ($opened) { Close-Detail 'T5c' }
                }
                # 5b-6 鍵盤：先用 UIA 選到這一列，再送 Enter（有些畫面 Enter = 開啟）
                if (-not $opened) {
                    [void](Ensure-Background)
                    try { $rc = $gpA.GetItem($n1 - 1, 0); $item = Get-RowItem $rc; $si = $null; if ($item -and $item.TryGetCurrentPattern([System.Windows.Automation.SelectionItemPattern]::Pattern, [ref]$si)) { $si.Select() }; try { $rc.SetFocus() } catch { } } catch { }
                    Start-Sleep -Milliseconds 300
                    Post-Key $script:MainHwnd 0x0D
                    $opened = Wait-Until $isOpen 6
                    Result 'T5b-enter 選列後 PostMessage Enter' $opened ''
                    if ($opened) { Close-Detail 'T5c' }
                }
                # 5b-7 UIA：儲存格 / 列的 InvokePattern
                if (-not $opened) {
                    [void](Ensure-Background)
                    $did = ''
                    try { $rc = $gpA.GetItem($n1 - 1, 0); $item = Get-RowItem $rc; foreach ($e in @($rc, $item)) { if ($e -and -not $did) { $ip = $null; if ($e.TryGetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern, [ref]$ip)) { $ip.Invoke(); $did = $e.Current.ControlType.ProgrammaticName } } } } catch { }
                    $opened = Wait-Until $isOpen 6
                    Result 'T5b-invoke 儲存格 / 列 InvokePattern' $opened $(if ($did) { "用在 $did" } else { '（儲存格和列都沒有 InvokePattern）' })
                    if ($opened) { Close-Detail 'T5c' }
                }
            }
            Log '  Create NC Action 留了一列，請手動按 RESET（本實驗不會 SUBMIT）' 'Yellow'
        }
    }
} elseif (-not $AllowAdd) { Log 'T5（ADD / 雙擊開細項頁）未執行：要測請加 -AllowAdd' }

$closedEnd = Close-ProbeDialogs $win 'END'
if ($closedEnd -gt 0) { Log "結束前又關掉 $closedEnd 個訊息視窗" 'Yellow' }
$cur1 = Cursor-Pos
Log ("游標位置 開始 $cur0 → 結束 $cur1（本工具全程不動游標；不同只代表你自己有在用滑鼠，不算失敗）")
[System.IO.File]::WriteAllText($Out, $sb.ToString(), (New-Object System.Text.UTF8Encoding($false)))
Write-Host "已輸出 $Out，請把內容貼給我" -ForegroundColor Green
