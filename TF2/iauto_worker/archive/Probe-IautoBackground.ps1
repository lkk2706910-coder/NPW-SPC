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
#   第七版：清單只有真的點開得出來（14 個項目長在主視窗內），所以改測「清單開著時」背景選項目的四種方式（PostMessage 點項目 /
#           SelectionItemPattern / SetValue + Tab / 打字 + Down + Enter），每種 QUERY 驗證；T2 測不開清單純打字 + Down + Enter；
#           T5 多了真的雙擊對照組；Probe-IautoBackground.cmd 現在預設就帶 -AllowAdd。
#   第八版：使用者發現焦點在 EQPID 時按 Space 會開清單 → T0s 用四種放焦點方式（PostMessage 點、WM_SETFOCUS、SetFocus、
#           AttachThreadInput+SetFocus）後送 Space；成功的話後面重開清單都用 Space，完全不需要真的點。T1f 測真的點過之後焦點留不留。
#   第九版：文字框本身 UIA SetFocus 會丟「無法接收焦點」，改把焦點放到下拉鈕再送 Space；真的點之前先檢查座標有沒有被別的視窗
#           蓋住，有就不搶焦點把 iAUTO 提到最上層再點（第八輪真的點沒開出清單，疑似被使用者的編輯器視窗蓋住）。
#   第十版：第十輪 Space 按到了 QUERY 按鈕（焦點被 T0k 的 Tab 移過去）跳出錯誤視窗擋住全部。所以 (1) 關鍵字只 SetValue 不送 Tab；
#           (2) T0s 改成「短暫啟用 iAUTO → 放焦點 → 驗證焦點真的在文字框 → 把焦點還給本視窗 → 才送 Space」三種放法，驗證沒過不送；
#           (3) T1a / T1b（點項目 / SelectionItem）兩輪都失敗，略過，清單開著直接 SetValue + Tab。
#   ※ 執行期間請不要操作電腦，也不要讓別的視窗蓋在 iAUTO 上。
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
    [DllImport("user32.dll")] public static extern IntPtr SetFocus(IntPtr hWnd);
    [DllImport("user32.dll")] public static extern IntPtr WindowFromPoint(POINT pt);
    [DllImport("user32.dll")] public static extern IntPtr GetAncestor(IntPtr h, uint flags);
    [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr after, int x, int y, int cx, int cy, uint flags);
    // 螢幕座標上最上層的頂層視窗（看 iAUTO 有沒有被別的視窗蓋住）
    public static IntPtr TopWindowAt(int x, int y) { POINT p; p.X = x; p.Y = y; IntPtr h = WindowFromPoint(p); return h == IntPtr.Zero ? h : GetAncestor(h, 2); }
    // 不搶焦點地把視窗提到最上層（SWP_NOMOVE | SWP_NOSIZE | SWP_NOACTIVATE）
    public static bool RaiseNoActivate(IntPtr h) { return SetWindowPos(h, IntPtr.Zero, 0, 0, 0, 0, 0x0013); }
    [DllImport("user32.dll")] public static extern bool AttachThreadInput(uint idAttach, uint idAttachTo, bool fAttach);
    [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr hWnd, IntPtr pid);
    [DllImport("kernel32.dll")] public static extern uint GetCurrentThreadId();
    // 把本執行緒的輸入佇列接到 iAUTO 的執行緒，直接 SetFocus 到它的視窗（不需要前景），回傳 SetFocus 前的焦點視窗
    public static IntPtr FocusViaAttach(IntPtr h) {
        uint tid = GetWindowThreadProcessId(h, IntPtr.Zero); uint me = GetCurrentThreadId();
        bool att = AttachThreadInput(me, tid, true);
        IntPtr prev = SetFocus(h);
        if (att) AttachThreadInput(me, tid, false);
        return prev;
    }
    [DllImport("user32.dll")] public static extern void mouse_event(uint flags, int dx, int dy, uint data, UIntPtr extra);
    public static IntPtr MakeLParam(int x, int y) { return (IntPtr)((y << 16) | (x & 0xFFFF)); }
    // 真的點一下（對照組）：游標移過去按一下再移回原位，前後約 0.2 秒
    public static void RealClick(int x, int y) {
        POINT old; GetCursorPos(out old);
        SetCursorPos(x, y); System.Threading.Thread.Sleep(60);
        mouse_event(0x02, 0, 0, 0, UIntPtr.Zero); System.Threading.Thread.Sleep(40); mouse_event(0x04, 0, 0, 0, UIntPtr.Zero);
        System.Threading.Thread.Sleep(80); SetCursorPos(old.X, old.Y);
    }
    // 真的雙擊一下（對照組）
    public static void RealDbl(int x, int y) {
        POINT old; GetCursorPos(out old);
        SetCursorPos(x, y); System.Threading.Thread.Sleep(60);
        mouse_event(0x02, 0, 0, 0, UIntPtr.Zero); System.Threading.Thread.Sleep(30); mouse_event(0x04, 0, 0, 0, UIntPtr.Zero);
        System.Threading.Thread.Sleep(90);
        mouse_event(0x02, 0, 0, 0, UIntPtr.Zero); System.Threading.Thread.Sleep(30); mouse_event(0x04, 0, 0, 0, UIntPtr.Zero);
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
    try {
        if (-not $el.Current.IsEnabled) { Log ("    按鈕「" + $el.Current.Name + "」目前是停用的（IsEnabled=False），不能 Invoke") 'Yellow'; return '' }
        if ($el.TryGetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern, [ref]$p)) { $p.Invoke(); return 'InvokePattern' }
        if ($el.TryGetCurrentPattern([System.Windows.Automation.SelectionItemPattern]::Pattern, [ref]$p)) { $p.Select(); return 'SelectionItemPattern' }
    } catch { Log ("    Invoke 失敗：" + $_.Exception.Message.Split("`n")[0]) 'Yellow' }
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
    $onIt = $null; try { $f = $AE::FocusedElement; if ($f) { $onIt = [System.Windows.Automation.Automation]::Compare($f, $el) } } catch { }
    Log ("    焦點方式 $($script:FocusMode)：iAUTO 前景 $fgBefore → $fgAfter，焦點在目標文字框=" + $(if ($null -eq $onIt) { '讀不到' } else { $onIt })) $(if ($fgAfter -ne $fgBefore) { 'Yellow' } else { 'Gray' })
}
$script:FocusMode = 'post'
$script:SpacePrep = ''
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
trap { Log ("未預期錯誤：" + $_.Exception.Message + "  位置：" + $_.InvocationInfo.PositionMessage.Split("`n")[0]) 'Red'; [System.IO.File]::WriteAllText($Out, $sb.ToString(), (New-Object System.Text.UTF8Encoding($false))); Write-Host "已輸出 $Out（中途出錯），請把內容貼給我" -ForegroundColor Yellow; break }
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
# 清單項目的文字：Name 不是 System.Data.DataRowView 之類就用 Name，否則把底下 Text / Edit 的文字串起來
function Get-ItemText($e) {
    $nm = ''; try { $nm = [string]$e.Current.Name } catch { }
    if ($nm -and $nm -notmatch '^System\.') { return $nm.Trim() }
    $parts = @()
    try { foreach ($t in $e.FindAll($TS::Descendants, [System.Windows.Automation.Condition]::TrueCondition)) { try { $ct = $t.Current.ControlType.ProgrammaticName; if ($ct -match 'Text|Edit') { $v = [string]$t.Current.Name; if (-not $v) { $vp = $null; if ($t.TryGetCurrentPattern([System.Windows.Automation.ValuePattern]::Pattern, [ref]$vp)) { $v = [string]$vp.Current.Value } }; if ($v.Trim()) { $parts += $v.Trim() } } } catch { } } } catch { }
    return ($parts -join ' | ')
}
# 現在開著的 EQPID 清單項目（主視窗內、文字框下方 400px 內的 ListItem / DataItem，或同程序 Popup 裡的）：回傳 @{ Text; El } 陣列
function Get-EqpidListItems($el) {
    $out = @()
    $ar = $null; try { $ar = $el.Current.BoundingRectangle } catch { }
    $roots = @(Get-ProcessPopups $win) + @($win)
    foreach ($r in $roots) {
        $inMain = ($r -eq $win)
        try {
            foreach ($e in $r.FindAll($TS::Descendants, [System.Windows.Automation.Condition]::TrueCondition)) {
                try {
                    if ($e.Current.ControlType.ProgrammaticName -notmatch 'ListItem|DataItem') { continue }
                    if ($e.Current.IsOffscreen) { continue }
                    if ($inMain -and $ar) {
                        $b = $e.Current.BoundingRectangle
                        if ($b.Top -lt $ar.Bottom - 5 -or $b.Top -gt $ar.Bottom + 400 -or $b.Right -lt $ar.Left - 50 -or $b.Left -gt $ar.Right + 300) { continue }
                    }
                    $out += @{ Text = (Get-ItemText $e); El = $e }
                } catch { }
            }
        } catch { }
    }
    return ,$out
}
# 在開著的清單裡選 $value：$how = 'post'（PostMessage 點項目中心）或 'uia'（SelectionItemPattern.Select，沒有就 InvokePattern）；回傳做了什麼
function Select-EqpidItem($el, [string]$value, [string]$how) {
    $items = Get-EqpidListItems $el
    $hit = $null
    foreach ($it in $items) { if ($it.Text -eq $value) { $hit = $it; break } }
    if (-not $hit) { foreach ($it in $items) { if ($it.Text -match ('(^|\|\s*)' + [regex]::Escape($value) + '(\s*\||$)')) { $hit = $it; break } } }
    if (-not $hit) { return ("清單 " + $items.Count + " 項裡沒有「$value」") }
    $e = $hit.El
    $desc = $e.Current.ControlType.ProgrammaticName.Replace('ControlType.', '') + ' class=' + $e.Current.ClassName + ' patterns=' + (Pats $e)
    if ($how -eq 'post') {
        $pt = Get-Center $e
        if (-not $pt) { return "項目「$value」不在畫面上" }
        $hc = [NpwProbe]::PostClick((Get-TopHwnd $e), $pt.X, $pt.Y, $false)
        return ("PostMessage 點「$value」（$desc）送到 " + [NpwProbe]::Describe($hc))
    }
    $si = $null; $ip = $null
    if ($e.TryGetCurrentPattern([System.Windows.Automation.SelectionItemPattern]::Pattern, [ref]$si)) { $si.Select(); Start-Sleep -Milliseconds 300; if ($e.TryGetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern, [ref]$ip)) { $ip.Invoke(); return "SelectionItemPattern.Select + InvokePattern（$desc）" }; return "SelectionItemPattern.Select（$desc）" }
    if ($e.TryGetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern, [ref]$ip)) { $ip.Invoke(); return "InvokePattern（$desc）" }
    return "項目沒有 SelectionItem / Invoke pattern（$desc）"
}
# 目前系統焦點元素（UIA FocusedElement）的描述
function Describe-Focused {
    try { $f = $AE::FocusedElement; if ($f) { return ($f.Current.ControlType.ProgrammaticName.Replace('ControlType.', '') + ' 「' + $f.Current.Name + '」 id=' + $f.Current.AutomationId + ' class=' + $f.Current.ClassName + ' pid=' + $f.Current.ProcessId) } } catch { }
    return '讀不到'
}
# Space 實驗（使用者說：焦點在 EQPID 時按 Space 會開清單）：用 $prep 指定的方式把焦點放進文字框，再 PostMessage 送 Space，看清單有沒有開
#   prep = click      PostMessage 點文字框
#          wmsetfocus SendMessage WM_SETFOCUS 給主視窗（讓 WPF 以為視窗拿到鍵盤焦點）再 PostMessage 點文字框
#          uia        AutomationElement.SetFocus
#          attach     AttachThreadInput 後直接 Win32 SetFocus 到主視窗，再 PostMessage 點文字框
#          none       什麼都不做（焦點可能還留在上一步）
function Test-FocusOn($el) { try { $f = $AE::FocusedElement; if ($f) { return [System.Windows.Automation.Automation]::Compare($f, $el) } } catch { }; return $false }
# 把 iAUTO 叫到前面（不開任何東西）：下拉鈕的 InvokePattern 會啟用視窗但清單不會開；回傳是否成功
function Activate-Iauto($el) {
    $b = $null; try { $b = Find-RowButton $win $el } catch { }
    if ($b) { try { $ip = $null; if ($b.TryGetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern, [ref]$ip)) { $ip.Invoke() } } catch { } }
    Start-Sleep -Milliseconds 300
    if (-not (Test-Fg)) { [void][NpwProbe]::SetForegroundWindow($script:MainHwnd); Start-Sleep -Milliseconds 300 }
    return (Test-Fg)
}
# 把焦點還給本視窗（模擬還給使用者）
function Deactivate-Iauto {
    $con = [NpwProbe]::GetConsoleWindow()
    $ok = $false; if ($con -ne [IntPtr]::Zero) { $ok = [NpwProbe]::SetForegroundWindow($con); Start-Sleep -Milliseconds 400 }
    return ($ok -and -not (Test-Fg))
}
function Test-SpaceOpen($el, [IntPtr]$h, [string]$label, [string]$prep) {
    $before = (Get-EqpidListItems $el).Count
    $pt = Get-Center $el
    $verified = $null   # $true / $false = 有驗證；$null = 這種方式沒辦法驗證
    switch ($prep) {
        'activateUia' {
            $act = Activate-Iauto $el
            try { $el.SetFocus() } catch { Log ("    $label SetFocus 失敗：" + $_.Exception.Message.Split("`n")[0]) }
            Start-Sleep -Milliseconds 200
            $verified = Test-FocusOn $el
            $back = Deactivate-Iauto
            Log ("    $label 啟用 iAUTO=$act → SetFocus → 焦點在文字框=$verified → 還回本視窗=$back（iAUTO 在前景=" + (Test-Fg) + "）")
        }
        'activateClick' {
            $act = Activate-Iauto $el
            if ($pt) { [void][NpwProbe]::PostClick($script:MainHwnd, $pt.X, $pt.Y, $false) }
            Start-Sleep -Milliseconds 300
            $verified = Test-FocusOn $el
            $back = Deactivate-Iauto
            Log ("    $label 啟用 iAUTO=$act → PostMessage 點文字框 → 焦點在文字框=$verified → 還回本視窗=$back（iAUTO 在前景=" + (Test-Fg) + "）")
        }
        'attachUia' {
            $prev = [NpwProbe]::FocusViaAttach($script:MainHwnd)
            try { $el.SetFocus() } catch { Log ("    $label SetFocus 失敗：" + $_.Exception.Message.Split("`n")[0]) }
            Start-Sleep -Milliseconds 200
            $verified = Test-FocusOn $el
            Log ("    $label AttachThreadInput+SetFocus（不啟用）→ 焦點在文字框=$verified，GetFocus=" + [NpwProbe]::Describe([NpwProbe]::GetFocus()) + "，iAUTO 在前景=" + (Test-Fg))
        }
        'click' { if ($pt) { [void][NpwProbe]::PostClick($script:MainHwnd, $pt.X, $pt.Y, $false) } }
        'wmsetfocus' { [void][NpwProbe]::SendMessage($script:MainHwnd, 0x0007, [IntPtr]::Zero, [IntPtr]::Zero); Start-Sleep -Milliseconds 150; if ($pt) { [void][NpwProbe]::PostClick($script:MainHwnd, $pt.X, $pt.Y, $false) } }
        'uia' { try { $el.SetFocus() } catch { Log ("    $label SetFocus 失敗：" + $_.Exception.Message.Split("`n")[0]) } }
        'uiabtn' {
            $b2 = $null; try { $b2 = Find-RowButton $win $el } catch { }
            if ($b2) {
                try { Log ("    $label 文字框 IsKeyboardFocusable=" + $el.Current.IsKeyboardFocusable + "，下拉鈕 IsKeyboardFocusable=" + $b2.Current.IsKeyboardFocusable) } catch { }
                try { $b2.SetFocus() } catch { Log ("    $label 下拉鈕 SetFocus 失敗：" + $_.Exception.Message.Split("`n")[0]) }
            } else { Log "    $label 找不到下拉鈕" }
        }
        'attach' { $prev = [NpwProbe]::FocusViaAttach($script:MainHwnd); Log ("    $label AttachThreadInput+SetFocus：之前焦點視窗=" + [NpwProbe]::Describe($prev) + "，現在 GetFocus=" + [NpwProbe]::Describe([NpwProbe]::GetFocus())); Start-Sleep -Milliseconds 150; if ($pt) { [void][NpwProbe]::PostClick($script:MainHwnd, $pt.X, $pt.Y, $false) } }
        default { }
    }
    Start-Sleep -Milliseconds 300
    $fgNow = Test-Fg
    $focused = Describe-Focused
    if ($verified -eq $false) { Result "$label 焦點方式 $prep + PostMessage Space 開清單" $false "焦點沒進文字框，不送 Space（亂送會按到別的按鈕）；焦點元素=$focused"; return $false }
    Post-Key $h 0x20 $false
    $opened = Wait-Until { (Get-EqpidListItems $el).Count -gt $before } 4
    $n = (Get-EqpidListItems $el).Count
    $v = Get-ElementValue $el
    Save-Region $el "$label`_space_$prep"
    Result "$label 焦點方式 $prep + PostMessage Space 開清單" $opened ("清單 $before → $n 項，畫面值「$v」，iAUTO 在前景=$fgNow，焦點元素=$focused")
    if ($n -gt 0) { $script:ListOpenedBy = "Space（焦點方式 $prep）" }
    return $opened
}
# 在背景把 EQPID 下拉清單開一次（RESET → NEW 之後清單還沒載入，直接填會被清掉）
# 依序試：下拉鈕 InvokePattern / 下拉鈕 PostMessage 點擊 / F4 / Alt+Down / 祖先 ExpandCollapse / 最後對照組：真的點一下下拉鈕（游標會動 0.2 秒）
# 開了就送 Esc 關掉，回傳用到的方式；$script:ListOpenedBy 記最後一次成功方式
function Open-EqpidList($el, [IntPtr]$h, [string]$label, [bool]$keepOpen = $false, [bool]$realOnly = $false) {
    # T0s 已證明 Space 開得出來時，重開一律先用 Space（同一種放焦點方式）
    if ($realOnly -and $script:SpacePrep) {
        if (Test-SpaceOpen $el $h $label $script:SpacePrep) { if (-not $keepOpen) { Post-Key $h 0x1B; Start-Sleep -Milliseconds 400 }; return "Space（焦點方式 $($script:SpacePrep)）" }
        Log "    $label Space 這次沒開出來，改真的點" 'Yellow'
    }
    $btn = $null; try { $btn = Find-RowButton $win $el } catch { }
    Log ("  $label EQPID 下拉鈕：" + $(if ($btn) { '找到 ' + $btn.Current.ControlType.ProgrammaticName.Replace('ControlType.', '') + ' 「' + $btn.Current.Name + '」 id=' + $btn.Current.AutomationId + ' class=' + $btn.Current.ClassName + ' patterns=' + (Pats $btn) } else { '找不到' }))
    $expanders = @(); if (-not $realOnly) { $expanders = Dump-Ancestors $el $label; [void](Dump-Lists $win $el "$label 開始前" $true) }
    $ways = @()
    if (-not $realOnly) {
        if ($btn) { $ways += 'invoke'; $ways += 'click' }
        $ways += 'f4'; $ways += 'altdown'
        if ($expanders.Count -gt 0) { $ways += 'expand' }
    }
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
        elseif ($way -eq 'real') {
            $pt = Get-Center $btn
            if ($pt) {
                $topAt = [NpwProbe]::TopWindowAt($pt.X, $pt.Y)
                if ($topAt -ne $script:MainHwnd) {
                    Log ("    $label 下拉鈕座標被別的視窗蓋住：" + [NpwProbe]::Describe($topAt) + "，先不搶焦點把 iAUTO 提到最上層") 'Yellow'
                    [void][NpwProbe]::RaiseNoActivate($script:MainHwnd); Start-Sleep -Milliseconds 300
                    $topAt = [NpwProbe]::TopWindowAt($pt.X, $pt.Y)
                    Log ("    $label 提到最上層後座標上的視窗：" + [NpwProbe]::Describe($topAt) + "，iAUTO 在前景=" + (Test-Fg))
                }
                [NpwProbe]::RealClick($pt.X, $pt.Y); $how = '真的點下拉鈕（對照組，游標動了 0.2 秒）'
            }
        }
        if (-not $how) { continue }
        $opened = Wait-Until { (Dump-Lists $win $el $label $false) -gt $before } 4
        Save-Region $el "$label`_$way"
        $items = Dump-Lists $win $el "$label $way 之後" $true
        $exp = $false; foreach ($x in $expanders) { try { $p = $null; if ($x.TryGetCurrentPattern([System.Windows.Automation.ExpandCollapsePattern]::Pattern, [ref]$p)) { if ($p.Current.ExpandCollapseState -eq [System.Windows.Automation.ExpandCollapseState]::Expanded) { $exp = $true } } } catch { } }
        Log ("    $label $how → 清單項目 $before → $items，Expanded=$exp，iAUTO 在前景：操作前=$fg0 操作後=" + (Test-Fg))
        if ($opened -or $exp) {
            $script:ListOpenedBy = $how
            if ($keepOpen) { Log "    $label 清單留著不關"; return $how }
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

# ===== T1 + T2：Query 區 EQPID 怎麼在背景「選到項目」（不只是填文字）=====
#   第六版結論：清單只有真的點下拉鈕開得出來（14 個 NISACVD 項目長在主視窗內、文字框下方）；清單關著時 SetValue + Tab 文字留得住
#   但 QUERY 跳「EqpId is not null」= 沒選到項目。所以這版測：清單開著（真的點一下、不送 Esc）時，用背景方式選項目：
#   T1a PostMessage 點清單項目 / T1b 項目 SelectionItemPattern / T1c SetValue + Tab；每種都 QUERY 驗證（有列、沒錯誤視窗才算）。
#   T2 不用真的點：清空 + WM_CHAR 打字（看打字會不會自己把清單打開）+ Down + Enter → QUERY。
$rows = 0
$script:EqpidMethod = ''
if ($qEdit -and $qEqp -and $qBtn -and $qGrid) {
    $hE = Get-KeyTarget $qEqp; $hM = Get-KeyTarget $qEdit
    Log ("  鍵盤目標 hwnd=" + [NpwProbe]::Describe($hM))
    [void](Ensure-Background)
    $script:ListOpenedBy = ''
    if ($ManualOpen) { Manual-OpenDump $qEqp $hE }
    # ---- 關鍵字先填好（SetValue + Tab 四次實驗都 PASS），後面每次 QUERY 都用同一個關鍵字 ----
    $script:FocusMode = 'post'
    # 第十輪起只 SetValue 不送 Tab：Tab 會把焦點移到 QUERY 按鈕，之後送 Space 就等於按 QUERY（第十輪就是這樣被錯誤視窗擋住）
    try { $vpK = $null; if ($qEdit.TryGetCurrentPattern([System.Windows.Automation.ValuePattern]::Pattern, [ref]$vpK)) { $vpK.SetValue($Keyword); Start-Sleep -Milliseconds 400 }; $now = Get-ElementValue $qEdit; Result 'T0k MONITOR NAME 關鍵字：只 SetValue 不送 Tab' ($now.Trim() -eq $Keyword) "畫面值「$now」（QUERY 結果是否套用關鍵字看 T1c-q）" } catch { Result 'T0k MONITOR NAME 關鍵字：只 SetValue' $false $_.Exception.Message }
    # ---- T0s：Space 開清單實驗（使用者：焦點在 EQPID 時按 Space 會開）——四種放焦點的方式，開了就留著 ----
    $spaceHow = ''
    foreach ($prep in @('activateUia', 'activateClick', 'attachUia')) {
        [void](Ensure-Background)
        if (Test-SpaceOpen $qEqp $hE 'T0s' $prep) { $spaceHow = "Space（焦點方式 $prep）"; $script:SpacePrep = $prep; break }
        # 沒開：可能 Space 打進了文字框，清掉
        try { $vp0 = $null; if ($qEqp.TryGetCurrentPattern([System.Windows.Automation.ValuePattern]::Pattern, [ref]$vp0)) { if ([string]$vp0.Current.Value -match '^\s+$') { $vp0.SetValue('') } } } catch { }
    }
    Result 'T0s 背景用 Space 開得出 EQPID 清單' ($spaceHow -ne '') $(if ($spaceHow) { $spaceHow } else { '四種放焦點方式都沒開出清單（焦點沒進文字框，或 Space 在背景不被當成按鍵）' })
    # ---- T0b：把清單開起來（背景方式全部試一次做紀錄，最後真的點一下；開了就留著不送 Esc）----
    if ($spaceHow) { $openHow = $spaceHow; $script:ListOpenedBy = $spaceHow }
    else { $openHow = Open-EqpidList $qEqp $hE 'T0b' $true $false }
    $bgOpen = ($openHow -ne '' -and $openHow -notmatch '^真的點')
    Result 'T0b EQPID 下拉清單用背景方式開得起來' $bgOpen $(if ($bgOpen) { "用 $openHow" } elseif ($openHow) { '背景方式都沒開出清單，只有「真的點下拉鈕」開得出來' } else { '所有方式（含真的點一下）都沒偵測到清單' })
    # QUERY 驗證：有列、全是這台機台、沒有錯誤視窗
    function Test-QueryOk($q, [string]$eqp) { return ($q.Rows -gt 0 -and $q.Dialogs -eq 0 -and (Test-AllMatch $q.Names ('^' + [regex]::Escape($eqp)))) }
    $done = $false
    if ($openHow) {
        $items = Get-EqpidListItems $qEqp
        Log ("  清單項目 " + $items.Count + " 個：" + (($items | ForEach-Object { $_.Text } | Select-Object -First 16) -join ' / '))
        # ---- T1a：PostMessage 點清單裡的項目（第七、九輪都失敗，第十版起略過，直接做 T1c）----
        $done = $true; $skipT1a = $true
        if (-not $skipT1a) {
        $r = Select-EqpidItem $qEqp $Eqpid 'post'
        Start-Sleep -Milliseconds 600
        $now = Get-ElementValue $qEqp
        Save-Region $qEqp 'T1a_after_click_item'
        Result 'T1a 清單開著：PostMessage 點清單項目' ($now.Trim() -eq $Eqpid) ("$r；畫面值「$now」；清單剩 " + (Get-EqpidListItems $qEqp).Count + ' 項')
        $qa = Run-Query 'T1a-q'
        $ok = Test-QueryOk $qa $Eqpid
        Result 'T1a-q QUERY 認了 EQPID（有列、全是這台、沒錯誤視窗）' $ok "$($qa.Rows) 列，EQPID「$Eqpid」"
        if ($ok) { $done = $true; $script:EqpidMethod = 'postItem'; $rows = $qa.Rows }
        }
        # ---- T1b：項目 SelectionItemPattern.Select（＋ Tab 離開）（第七、九輪都失敗，略過）----
        if (-not $done -and -not $skipT1a) {
            [void](Ensure-Background)
            $o2 = Open-EqpidList $qEqp $hE 'T1b' $true $true
            if ($o2) {
                $r = Select-EqpidItem $qEqp $Eqpid 'uia'
                Start-Sleep -Milliseconds 600
                $now = Get-ElementValue $qEqp
                Result 'T1b 清單開著：項目 SelectionItemPattern / InvokePattern' ($now.Trim() -eq $Eqpid) ("$r；畫面值「$now」；清單剩 " + (Get-EqpidListItems $qEqp).Count + ' 項')
                if ((Get-EqpidListItems $qEqp).Count -gt 0) { Post-Key $hE 0x09; Start-Sleep -Milliseconds 600; Log ("    清單還開著，送 Tab 後剩 " + (Get-EqpidListItems $qEqp).Count + " 項，畫面值「" + (Get-ElementValue $qEqp) + "」") }
                $qb = Run-Query 'T1b-q'
                $ok = Test-QueryOk $qb $Eqpid
                Result 'T1b-q QUERY 認了 EQPID' $ok "$($qb.Rows) 列"
                if ($ok) { $done = $true; $script:EqpidMethod = 'uiaItem'; $rows = $qb.Rows }
            } else { Result 'T1b 清單開著：項目 SelectionItemPattern' $false '清單開不起來' }
        }
        # ---- T1c：清單開著時 SetValue + Tab（第七、九輪 PASS；清單現在已經開著就直接用）----
        $done = $false
        if (-not $done) {
            [void](Ensure-Background)
            $o3 = $(if ((Get-EqpidListItems $qEqp).Count -gt 0) { $openHow } else { Open-EqpidList $qEqp $hE 'T1c' $true $true })
            if ($o3) {
                $n0 = (Get-EqpidListItems $qEqp).Count
                Set-ValueAndTab $qEqp $hE $Eqpid
                $now = Get-ElementValue $qEqp
                Result 'T1c 清單開著：SetValue + PostMessage Tab' ($now.Trim() -eq $Eqpid) ("畫面值「$now」；清單 $n0 → " + (Get-EqpidListItems $qEqp).Count + ' 項')
                $qc = Run-Query 'T1c-q'
                $ok = Test-QueryOk $qc $Eqpid
                Result 'T1c-q QUERY 認了 EQPID' $ok "$($qc.Rows) 列"
                Result 'T1c-k QUERY 結果全含關鍵字（只 SetValue 沒送 Tab 也算數）' (Test-AllMatch $qc.Names ([regex]::Escape($Keyword))) "關鍵字「$Keyword」"
                if ($ok) { $done = $true; $script:EqpidMethod = 'setValueOpen'; $rows = $qc.Rows }
            } else { Result 'T1c 清單開著：SetValue + Tab' $false '清單開不起來' }
        }
        # ---- T1d：清單開著時 WM_CHAR 打字（清單會過濾）+ Down + Enter ----
        if (-not $done) {
            [void](Ensure-Background)
            $o4 = Open-EqpidList $qEqp $hE 'T1d' $true $true
            if ($o4) {
                Clear-Edit $qEqp; Post-Text $hE $Eqpid; Start-Sleep -Milliseconds 1000
                $n1 = (Get-EqpidListItems $qEqp).Count
                Post-Key $hE 0x28; Start-Sleep -Milliseconds 300; Post-Key $hE 0x0D; Start-Sleep -Milliseconds 600
                $now = Get-ElementValue $qEqp
                Result 'T1d 清單開著：WM_CHAR 打字 + Down + Enter' ($now.Trim() -eq $Eqpid) ("打字後清單 $n1 項；畫面值「$now」")
                $qd = Run-Query 'T1d-q'
                $ok = Test-QueryOk $qd $Eqpid
                Result 'T1d-q QUERY 認了 EQPID' $ok "$($qd.Rows) 列"
                if ($ok) { $done = $true; $script:EqpidMethod = 'typeDownEnterOpen'; $rows = $qd.Rows }
            }
        }
    } else { Log '  清單開不起來，T1 略過' 'Yellow' }
    if (-not $done) { [void](Close-ProbeDialogs $win 'T1-end'); if ((Get-EqpidListItems $qEqp).Count -gt 0) { Post-Key $hE 0x1B; Start-Sleep -Milliseconds 400 } }
    # ---- T1e：真的點開清單後把焦點還給使用者（本視窗拉回前面），清單會不會因此關掉 ----
    if ($openHow) {
        $o5 = Open-EqpidList $qEqp $hE 'T1e' $true $true
        if ($o5) {
            $con = [NpwProbe]::GetConsoleWindow(); $okFg = $false
            if ($con -ne [IntPtr]::Zero) { $okFg = [NpwProbe]::SetForegroundWindow($con); Start-Sleep -Milliseconds 500 }
            $still = (Get-EqpidListItems $qEqp).Count
            Result 'T1e 開清單後把本視窗拉回前面，清單還開著' ($still -gt 0) ("SetForegroundWindow=$okFg，iAUTO 在前景=" + (Test-Fg) + "，清單剩 $still 項")
            if ($still -gt 0) {
                # 清單還開著而 iAUTO 已在背景：此時 PostMessage 點項目還選得到嗎
                $r = Select-EqpidItem $qEqp $Eqpid 'post'; Start-Sleep -Milliseconds 600
                $now = Get-ElementValue $qEqp
                Result 'T1e2 iAUTO 在背景、清單開著：PostMessage 點項目' ($now.Trim() -eq $Eqpid) "$r；畫面值「$now」"
                if ((Get-EqpidListItems $qEqp).Count -gt 0) { Post-Key $hE 0x1B; Start-Sleep -Milliseconds 400 }
            }
        }
    }
    # ---- T1f：真的點過之後（焦點理論上留在 EQPID）、iAUTO 在背景、清單關著：直接送 Space 開不開？再測 Tab 走開、Shift+Tab 走回來、Space ----
    if ($openHow -and -not $script:SpacePrep) {
        [void](Ensure-Background)
        if ((Get-EqpidListItems $qEqp).Count -gt 0) { Post-Key $hE 0x1B; Start-Sleep -Milliseconds 400 }
        $f1 = Test-SpaceOpen $qEqp $hE 'T1f' 'none'
        if ($f1) {
            Post-Key $hE 0x1B; Start-Sleep -Milliseconds 400
            Post-Key $hE 0x09; Start-Sleep -Milliseconds 300
            [NpwProbe]::PostKey($hE, 0x10, $false) | Out-Null   # Shift（WPF 看真實鍵盤狀態，這個多半沒用，只是記錄）
            Post-Key $hE 0x09; Start-Sleep -Milliseconds 300
            $f2 = Test-SpaceOpen $qEqp $hE 'T1f2（Tab 走開再回來）' 'none'
            if ($f2) { Post-Key $hE 0x1B; Start-Sleep -Milliseconds 400 }
        }
    }
    # ---- T2：完全不用真的點 —— 清空 + WM_CHAR 打字 + Down + Enter（看打字本身會不會把清單叫出來）----
    [void](Ensure-Background)
    $script:FocusMode = 'post'
    Focus-Probe $qEqp
    Clear-Edit $qEqp; Post-Text $hE $Eqpid2; Start-Sleep -Milliseconds 1200
    $n2 = (Get-EqpidListItems $qEqp).Count
    Save-Region $qEqp 'T2a_after_typing'
    Log ("  T2a 打字「$Eqpid2」後：畫面值「" + (Get-ElementValue $qEqp) + "」，清單 $n2 項，iAUTO 在前景=" + (Test-Fg))
    Post-Key $hE 0x28; Start-Sleep -Milliseconds 300; Post-Key $hE 0x0D; Start-Sleep -Milliseconds 700
    $now = Get-ElementValue $qEqp
    Result 'T2a 不開清單：WM_CHAR 打字 + Down + Enter' ($now.Trim() -eq $Eqpid2) "畫面值「$now」（打字後清單 $n2 項）"
    if ($now.Trim() -eq $Eqpid2) {
        $q2 = Run-Query 'T2a-q'
        $ok = Test-QueryOk $q2 $Eqpid2
        Result 'T2a-q QUERY 認了 EQPID' $ok "$($q2.Rows) 列，EQPID「$Eqpid2」"
        if ($ok -and -not $script:EqpidMethod) { $script:EqpidMethod = 'typeDownEnter' }
        if ($ok) { $rows = $q2.Rows }
    } else {
        # 打字沒留住：焦點可能沒在文字框，改 SetFocus 再試一次（會把 iAUTO 叫到前面，只為確認原因）
        $script:FocusMode = 'uia'
        Focus-Probe $qEqp
        Clear-Edit $qEqp; Post-Text $hE $Eqpid2; Start-Sleep -Milliseconds 1200
        $n3 = (Get-EqpidListItems $qEqp).Count
        Post-Key $hE 0x28; Start-Sleep -Milliseconds 300; Post-Key $hE 0x0D; Start-Sleep -Milliseconds 700
        $now = Get-ElementValue $qEqp
        Result 'T2a2 不開清單（焦點用 SetFocus）：WM_CHAR 打字 + Down + Enter' ($now.Trim() -eq $Eqpid2) "畫面值「$now」（打字後清單 $n3 項）"
        if ($now.Trim() -eq $Eqpid2) { $q3 = Run-Query 'T2a2-q'; $ok = Test-QueryOk $q3 $Eqpid2; Result 'T2a2-q QUERY 認了 EQPID' $ok "$($q3.Rows) 列"; if ($ok) { $rows = $q3.Rows; if (-not $script:EqpidMethod) { $script:EqpidMethod = 'typeDownEnterUiaFocus' } } }
        $script:FocusMode = 'post'
    }
    [void](Close-ProbeDialogs $win 'T2-end')
    # ---- 讓表格有結果給 T4 / T5 用：目前表格沒列的話，用剛才成功的方式再填 $Eqpid 查一次 ----
    if ((Get-GridRowCount $qGrid) -le 0 -and $script:EqpidMethod) {
        Log "  用成功的方式（$($script:EqpidMethod)）重填 $Eqpid 給 T4 / T5 用"
        [void](Ensure-Background)
        switch ($script:EqpidMethod) {
            'postItem' { if (Open-EqpidList $qEqp $hE 'T3' $true $true) { [void](Select-EqpidItem $qEqp $Eqpid 'post') } }
            'uiaItem' { if (Open-EqpidList $qEqp $hE 'T3' $true $true) { [void](Select-EqpidItem $qEqp $Eqpid 'uia'); Start-Sleep -Milliseconds 500; if ((Get-EqpidListItems $qEqp).Count -gt 0) { Post-Key $hE 0x09 } } }
            'setValueOpen' { if (Open-EqpidList $qEqp $hE 'T3' $true $true) { Set-ValueAndTab $qEqp $hE $Eqpid } }
            'typeDownEnterOpen' { if (Open-EqpidList $qEqp $hE 'T3' $true $true) { Clear-Edit $qEqp; Post-Text $hE $Eqpid; Start-Sleep -Milliseconds 1000; Post-Key $hE 0x28; Start-Sleep -Milliseconds 300; Post-Key $hE 0x0D } }
            default { Focus-Probe $qEqp; Clear-Edit $qEqp; Post-Text $hE $Eqpid; Start-Sleep -Milliseconds 1200; Post-Key $hE 0x28; Start-Sleep -Milliseconds 300; Post-Key $hE 0x0D }
        }
        Start-Sleep -Milliseconds 600
        $q4 = Run-Query 'T3'
        $rows = $q4.Rows
    } else { $rows = Get-GridRowCount $qGrid }
    Log ("  → EQPID 在背景選得到的方式：" + $(if ($script:EqpidMethod) { $script:EqpidMethod } else { '沒有一種成功' }) + "；表格目前 $rows 列") $(if ($script:EqpidMethod) { 'Green' } else { 'Yellow' })
} else { Log 'Query 區控制項不齊，T1–T3 略過' 'Yellow' }


# ===== T4：Query 結果表格選列（不動游標）=====
if ($qGrid -and $rows -gt 0) {
    $gp = Get-GridPattern $qGrid
    # 第九輪：第二列的 BoundingRectangle 是空的（列不在畫面上），ScrollIntoView 也沒用。這裡把前幾列的位置印出來，
    # 挑第一個在畫面上的列（優先第二列），表格本身的 BoundingRectangle 也印出來看是不是整個表格被擠扁了
    try { $gb = $qGrid.Current.BoundingRectangle; Log ("  QUERY_GRID 位置：" + [int]$gb.Left + "," + [int]$gb.Top + "," + [int]$gb.Width + "," + [int]$gb.Height + "，共 $rows 列") } catch { }
    $target = -1; $cell = $null
    $order = @(); if ($rows -gt 1) { $order += 1 }; for ($r = 0; $r -lt [Math]::Min($rows, 6); $r++) { if ($order -notcontains $r) { $order += $r } }
    foreach ($r in $order) {
        $c = $null; try { $c = $gp.GetItem($r, 0) } catch { }
        if (-not $c) { Log "  列 $($r + 1)：GetItem 失敗"; continue }
        $pt0 = Get-Center $c
        if (-not $pt0) { try { $sp0 = $null; if ($c.TryGetCurrentPattern([System.Windows.Automation.ScrollItemPattern]::Pattern, [ref]$sp0)) { $sp0.ScrollIntoView(); Start-Sleep -Milliseconds 400; $c = $gp.GetItem($r, 0); $pt0 = Get-Center $c } } catch { } }
        $rb = $c.Current.BoundingRectangle
        Log ("  列 $($r + 1)：位置 " + $(if ($rb.IsEmpty) { '空' } else { ([int]$rb.Left).ToString() + "," + ([int]$rb.Top).ToString() + "," + ([int]$rb.Width).ToString() + "," + ([int]$rb.Height).ToString() }) + " 隱藏=" + $c.Current.IsOffscreen + " 「" + (Get-CellText $c) + "」")
        if ($pt0 -and $target -lt 0) { $target = $r; $cell = $c }
    }
    if (-not $cell) { $target = [Math]::Min(1, $rows - 1); try { $cell = $gp.GetItem($target, 0) } catch { } }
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
        # 第七次實驗：T4a 用 SelectionItemPattern 選列後 ADD 按鈕還是停用的（iAUTO 看的是真的點選）。
        # 先把目標列捲進畫面，iAUTO 在背景時用 PostMessage 點一下（T1e2 證明背景時點得到），再 ADD
        if (-not $qAdd.Current.IsEnabled) {
            Log '  ADD 按鈕是停用的：先捲到目標列並用 PostMessage 點選'
            try {
                $gpQ = Get-GridPattern $qGrid; $tgt = $(if ($target -ge 0) { $target } else { [Math]::Min(1, $rows - 1) }); $tc = $gpQ.GetItem($tgt, 0)
                $sp = $null; if ($tc.TryGetCurrentPattern([System.Windows.Automation.ScrollItemPattern]::Pattern, [ref]$sp)) { $sp.ScrollIntoView(); Start-Sleep -Milliseconds 500 }
                $tc = $gpQ.GetItem($tgt, 0); $tp2 = Get-Center $tc
                [void](Ensure-Background)
                if ($tp2) { $hc2 = [NpwProbe]::PostClick($script:MainHwnd, $tp2.X, $tp2.Y, $false); Start-Sleep -Milliseconds 700; Result 'T4c 捲進畫面後 PostMessage 點結果列（iAUTO 在背景）→ ADD 按鈕啟用' ($qAdd.Current.IsEnabled) ("選取狀態=" + (Test-RowSelected $qGrid $tc) + "，ADD IsEnabled=" + $qAdd.Current.IsEnabled) }
                else { Log '  目標列還是不在畫面上' 'Yellow' }
            } catch { Log ("  捲動 / 點選失敗：" + $_.Exception.Message) 'Yellow' }
            if (-not $qAdd.Current.IsEnabled) {
                # 再退一步：真的點一下結果列（對照組）
                try { $tc = $gpQ.GetItem($tgt, 0); $tp3 = Get-Center $tc; if ($tp3) { [NpwProbe]::RealClick($tp3.X, $tp3.Y); Start-Sleep -Milliseconds 700; Result 'T4d 真的點結果列（對照組）→ ADD 按鈕啟用' ($qAdd.Current.IsEnabled) ("ADD IsEnabled=" + $qAdd.Current.IsEnabled) } } catch { }
            }
        }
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
            # 5b-8 對照組：真的雙擊（游標動 0.3 秒再移回）
            if (-not $opened -and $pt) {
                try { $rc = $gpA.GetItem($n1 - 1, 0); $p2 = Get-Center $rc; if ($p2) { $pt = $p2 } } catch { }
                [NpwProbe]::RealDbl($pt.X, $pt.Y)
                $opened = Wait-Until $isOpen 6
                Result 'T5b-real 對照組：真的雙擊' $opened ("iAUTO 在前景=" + (Test-Fg))
                if ($opened) { Close-Detail 'T5c' }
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
