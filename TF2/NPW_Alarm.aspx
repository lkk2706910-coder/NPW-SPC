<%@ Page Language="C#" AutoEventWireup="true" Inherits="NPW_Alarm" CodeFile="NPW_Alarm.aspx.cs" EnableSessionState="false" %>
<!DOCTYPE html>
<html lang="zh-Hant">
<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>T_EQ1 AMAT NPW</title>
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.3.0/dist/chart.umd.min.js"></script>
    <style>
        :root {
            color-scheme: dark;
            --bg-gradient: radial-gradient(1200px 600px at 20% 0%, #152a52 0%, #0b1220 60%);
            --panel: #0f1b33;
            --panel-elevated: #14233f;
            --text: #f3f7ff;
            --muted: #c6d0e6;
            --border: rgba(255,255,255,0.12);
            --tint-med: rgba(255,255,255,0.06);
            --tint-high: rgba(255,255,255,0.10);
            --row-hover: rgba(99,179,237,0.10);
            --chip: rgba(99,179,237,0.18);
            --chip-active-bg: rgba(99,179,237,0.22);
            --chip-active-border: rgba(99,179,237,0.55);
            --accent: #63b3ed;
            --accent-strong: #2563eb;
            --input-bg: rgba(5,10,20,0.30);
            --warn: #fbbf24;
            --warn-bg: rgba(251,191,36,0.10);
            --warn-border: rgba(251,191,36,0.40);
            --danger: #fca5a5;
        }
        * { box-sizing: border-box; }
        html, body { margin: 0; padding: 0; }
        body {
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Noto Sans TC", Arial, sans-serif;
            background: #fff;
            color: #111;
            min-height: 100vh;
        }
        .topbar {
            display: flex; align-items: center;
            padding: 12px 22px;
            background: #fff;
            color: #111;
            border-bottom: 1px solid #ddd;
            gap: 14px;
        }
        .topbar h1 { font-size: 16px; margin: 0; }
        .seg-tabs { display: flex; gap: 8px; margin-left: auto; }
        .save-status { margin-left: 14px; font-size: 13px; font-weight: 600; white-space: nowrap; min-width: 70px; }
        .seg-btn { padding: 6px 16px; border: 1px solid #1976d2; border-radius: 6px; background: #fff; color: #1976d2; cursor: pointer; font-size: 14px; font-weight: 600; }
        .seg-btn:hover { background: #eef4ff; }
        .seg-btn.active { background: #1976d2; color: #fff; }
        .iauto-sbtn { padding: 2px 10px; border: 1px solid #1976d2; border-radius: 6px; background: #fff; color: #1976d2; cursor: pointer; font-size: 12px; font-weight: 600; }
        .iauto-sbtn:hover { background: #eef4ff; }
        .down-sum { border-collapse: collapse; font-size: 13px; color: #111; }
        .down-sum td, .down-sum th { border: 1px solid #333; padding: 4px 12px; text-align: center; }
        .down-sum .ds-title { background: #ffff66; font-weight: 700; }
        .down-sum .ds-h { background: #fff; font-weight: 700; white-space: nowrap; }
        .down-sum .ds-corner { background: #bcd6ee; }
        .down-sum .ds-rowh { background: #bcd6ee; font-weight: 700; }
        .down-sum .ds-v { background: #fff; }
        .dc-toolbar { display: flex; gap: 10px; align-items: center; flex-wrap: wrap; margin: 4px 0 14px; }
        .dc-toolbar button { padding: 6px 14px; border: 0; border-radius: 6px; background: #1976d2; color: #fff; cursor: pointer; }
        .dc-toolbar input[type="date"] { padding: 6px 8px; border: 1px solid #999; border-radius: 4px; background: #fff; color: #111; font-size: 14px; }
        .sched-title { font-weight: 700; color: #c00; margin: 12px 0 4px; }
        .sched-scroll { overflow-x: auto; margin-bottom: 16px; }
        .sched { border-collapse: collapse; font-size: 12px; color: #111; background: #fff; }
        .sched th, .sched td { border: 1px solid #333; padding: 3px 6px; text-align: center; vertical-align: middle; min-width: 66px; white-space: nowrap; }
        .sched th { background: #f0f0f0; }
        .sched .sched-ent { background: #fff; text-align: left; font-weight: 700; white-space: nowrap; position: sticky; left: 0; z-index: 1; }
        .sched td .sched-chk { display: block; text-align: left; white-space: nowrap; cursor: pointer; line-height: 1.5; }
        .sched td .sched-chk input { margin: 0 4px 0 0; vertical-align: middle; }
        .sched td .sched-chk.chk-done { color: #15803d; background: #eafaf0; }
        .sched td:has(.sched-chk) { text-align: left; }
        /* iAUTO 自動執行：格內狀態徽章 */
        .iauto-badge { display: inline-block; margin-left: 4px; padding: 0 5px; border-radius: 8px; font-size: 10px; font-weight: 700; cursor: pointer; vertical-align: middle; border: 1px solid transparent; }
        .iauto-badge.queued { background: #fff7d6; color: #92400e; border-color: #f0c36d; }
        .iauto-badge.running { background: #dbeafe; color: #1d4ed8; border-color: #93c5fd; }
        .iauto-badge.completed { background: #dcfce7; color: #166534; border-color: #86efac; }
        .iauto-badge.failed { background: #fee2e2; color: #991b1b; border-color: #fca5a5; }
        .sched td .iauto-badge { margin-left: 3px; padding: 0 4px; letter-spacing: 0.3px; }
        .sched td .iauto-badge.other { border-style: dashed; }   /* 別人送的 */
        /* iAUTO 確認視窗 / 結果視窗 */
        .iauto-modal { position: fixed; inset: 0; z-index: 1300; background: rgba(0,0,0,.55); display: flex; align-items: flex-start; justify-content: center; padding: 30px 10px; overflow: auto; }
        .iauto-modal[hidden] { display: none !important; }
        .iauto-box { background: #fff; color: #111; border-radius: 10px; width: 860px; max-width: 100%; padding: 16px 20px 18px; box-shadow: 0 10px 40px rgba(0,0,0,.4); font-size: 13px; }
        .iauto-box h3 { margin: 0 0 10px; font-size: 16px; color: #0f4aa8; }
        .iauto-box .row { display: flex; gap: 14px; flex-wrap: wrap; align-items: center; margin: 6px 0; }
        .iauto-box label.f { display: flex; flex-direction: column; font-size: 12px; color: #555; gap: 2px; }
        .iauto-box input[type=text], .iauto-box input[type=date], .iauto-box input[type=time], .iauto-box select, .iauto-box textarea { padding: 5px 7px; border: 1px solid #b8c0cc; border-radius: 6px; font: inherit; font-size: 13px; color: #111; background: #fff; }
        .iauto-box table.fields { border-collapse: collapse; width: 100%; margin-top: 6px; }
        .iauto-box table.fields th, .iauto-box table.fields td { border: 1px solid #cfd6e0; padding: 3px 6px; font-size: 12px; }
        .iauto-box table.fields th { background: #eef3fb; text-align: left; white-space: nowrap; }
        .iauto-box table.fields input { width: 100%; box-sizing: border-box; }
        /* 工作視窗的欄位：用可換行的 key / value 小標籤，欄位多（加測第二頁 14 個）也不會超出視窗 */
        .iauto-box .kv { display: flex; flex-wrap: wrap; gap: 4px 8px; margin-top: 6px; }
        .iauto-box .kv span { border: 1px solid #cfd6e0; border-radius: 6px; padding: 2px 7px; font-size: 12px; background: #f7f9fc; color: #111; word-break: break-all; }
        .iauto-box .kv b { color: #0f4aa8; font-weight: 600; margin-right: 4px; white-space: nowrap; }
        .iauto-box .kv .t { border: 0; background: none; padding: 2px 0; color: #555; }
        .iauto-box .iauto-form { display: grid; grid-template-columns: repeat(4, 1fr); gap: 6px 10px; margin-top: 6px; }
        .iauto-box .iauto-form label { display: flex; flex-direction: column; font-size: 11px; color: #374151; gap: 2px; }
        .iauto-box .iauto-form label span { font-weight: 600; white-space: nowrap; }
        .iauto-box .iauto-form input { width: 100%; box-sizing: border-box; font-size: 12px; }
        .iauto-box .actions { display: flex; gap: 8px; justify-content: flex-end; margin-top: 12px; }
        .iauto-box .btn { padding: 6px 14px; border: 0; border-radius: 6px; background: #1976d2; color: #fff; cursor: pointer; font-weight: 700; }
        .iauto-box .btn.ghost { background: #fff; color: #1976d2; border: 1px solid #1976d2; }
        .iauto-box .hint { font-size: 12px; color: #666; }
        .iauto-box .err { color: #c00; font-size: 12px; }
        .iauto-box img.shot { max-width: 100%; border: 1px solid #ccc; margin-top: 8px; }
        .iauto-box pre.log { background: #f6f6f6; border: 1px solid #ddd; padding: 8px; max-height: 220px; overflow: auto; font-size: 11px; white-space: pre-wrap; }
        /* 作業區上方：iAUTO 設定 / 背景工具狀態 */
        .iauto-panel { margin: 8px 0 14px; padding: 10px 12px; border: 1px dashed #63b3ed; border-radius: 8px; background: rgba(99,179,237,.08); font-size: 13px; }
        .iauto-panel summary { cursor: pointer; font-weight: 700; }
        .iauto-panel textarea { width: 100%; min-height: 220px; font: 12px/1.4 Consolas, monospace; box-sizing: border-box; margin-top: 8px; }
        .iauto-panel table.queue { border-collapse: collapse; font-size: 12px; background: #fff; }
        .iauto-panel table.queue th, .iauto-panel table.queue td { border: 1px solid #cfd6e0; padding: 3px 7px; white-space: nowrap; }
        .iauto-panel table.queue th { background: #eef3fb; text-align: left; }
        .iauto-panel table.queue td.prog { white-space: normal; min-width: 220px; max-width: 520px; }
        .iauto-panel table.queue td.dur { font-variant-numeric: tabular-nums; }
        .iauto-panel table.queue tr[data-job] { cursor: pointer; }
        .iauto-panel table.queue tr[data-job]:hover td { background: #f3f7ff; }
        .iauto-panel table.queue tr.running td { background: #f0f6ff; }
        .iauto-panel table.queue tr.offline td { color: #9a3412; background: #fff7ed; }
        .iauto-dot { display: inline-block; width: 9px; height: 9px; border-radius: 50%; background: #94a3b8; margin-right: 5px; vertical-align: middle; }
        .iauto-dot.on { background: #16a34a; }
        .iauto-dot.on.hung { background: #dc2626; }   /* 背景工具在線，但 iAUTO 沒有回應 */
        .iauto-panel table.queue tr.hung td { color: #991b1b; background: #fef2f2; }
        .iauto-hung { color: #b91c1c; font-weight: 700; }
        .iauto-old { color: #b91c1c; font-size: 11px; font-weight: 700; }
        .iauto-namewarn { color: #b91c1c; margin-top: 3px; }
        .iauto-toasts { position: fixed; right: 16px; bottom: 16px; z-index: 5000; display: flex; flex-direction: column; gap: 8px; width: 300px; max-width: calc(100vw - 32px); }
        .iauto-toast { background: #fff; color: #111; border: 1px solid #999; border-left: 6px solid #16a34a; border-radius: 6px; padding: 8px 10px; font-size: 13px; line-height: 1.5; box-shadow: 0 4px 14px rgba(0,0,0,.25); cursor: pointer; overflow-wrap: anywhere; }
        .iauto-toast.fail { border-left-color: #dc2626; }
        .iauto-toast-head { display: flex; justify-content: space-between; align-items: center; font-weight: 700; }
        .iauto-toast.ok .iauto-toast-head { color: #15803d; }
        .iauto-toast.fail .iauto-toast-head { color: #b91c1c; }
        .iauto-toast-x { border: 0; background: none; font-size: 18px; line-height: 1; cursor: pointer; color: #666; padding: 0 2px; }
        .iauto-toast-msg { color: #444; font-size: 12px; }
        .wrap { max-width: none; margin: 0 auto; padding: 24px 18px; }
        .card {
            background: var(--panel);
            border: 1px solid var(--border);
            border-radius: 12px;
            padding: 18px 20px;
            margin-bottom: 18px;
        }
        .card h2 { font-size: 16px; margin: 0 0 8px; }
        .card p { color: var(--muted); line-height: 1.6; margin: 0 0 6px; }
        code { background: var(--tint-med); padding: 2px 6px; border-radius: 4px; font-size: 13px; }

        /* =============================================================
           AI chat widget styles -- self-contained, can be removed
           if you don't need the embedded chat.
           ============================================================= */
        .img-overlay { position: fixed; inset: 0; background: rgba(0,0,0,0.85); z-index: 9999; display: flex; align-items: center; justify-content: center; cursor: zoom-out; }
        .img-overlay img { border-radius: 6px; }
        #aiBubble {
            position: fixed; right: 22px; bottom: 22px;
            width: 56px; height: 56px; border-radius: 50%; border: none; cursor: pointer;
            background: linear-gradient(135deg, var(--accent) 0%, var(--accent-strong) 100%);
            color: #fff; font-weight: 700; font-size: 16px; letter-spacing: 0.5px;
            box-shadow: 0 8px 24px rgba(37, 99, 235, 0.45), 0 2px 6px rgba(0,0,0,0.25);
            z-index: 9999; transition: transform .15s ease;
        }
        #aiBubble:hover { transform: translateY(-2px); }
        #aiBubble.open { transform: scale(0.9); }
        #aiPanel {
            position: fixed; right: 22px; bottom: 90px;
            width: 800px; height: 760px;
            max-width: calc(100vw - 44px); max-height: calc(100vh - 120px);
            background: var(--panel); border: 1px solid var(--border); border-radius: 14px;
            color: var(--text);
            box-shadow: 0 20px 50px rgba(0,0,0,0.45);
            display: flex; flex-direction: row; overflow: hidden; z-index: 9999;
        }
        #aiPanel[hidden] { display: none; }
        .ai-sidebar { width: 160px; flex: none; display: flex; flex-direction: column; background: var(--panel-elevated); border-right: 1px solid var(--border); }
        .ai-new-btn { margin: 8px; padding: 6px 10px; border-radius: 8px; background: var(--accent); color: #fff; border: none; cursor: pointer; font-size: 13px; font-weight: 600; }
        .ai-new-btn:hover { background: var(--accent-strong); }
        .ai-sess-list { flex: 1; overflow-y: auto; padding: 0 6px 6px; display: flex; flex-direction: column; gap: 3px; }
        .ai-sess { position: relative; padding: 6px 8px; border-radius: 8px; cursor: pointer; border: 1px solid transparent; }
        .ai-sess:hover { background: var(--row-hover); }
        .ai-sess.active { background: var(--tint-high); border-color: var(--chip-active-border); }
        .ai-sess-title { font-size: 12px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; padding-right: 16px; }
        .ai-sess-del { position: absolute; top: 4px; right: 4px; background: transparent; border: none; color: var(--muted); cursor: pointer; font-size: 14px; line-height: 1; padding: 0 4px; border-radius: 4px; opacity: 0; transition: opacity .12s; }
        .ai-sess:hover .ai-sess-del, .ai-sess.active .ai-sess-del { opacity: 1; }
        .ai-sess-del:hover { background: var(--warn-bg); color: var(--danger); }
        .ai-main { flex: 1; display: flex; flex-direction: column; overflow: hidden; min-width: 0; }
        .ai-head {
            display: flex; align-items: center; justify-content: space-between;
            padding: 10px 14px;
            background: linear-gradient(135deg, rgba(99,179,237,0.15), rgba(37,99,235,0.10));
            border-bottom: 1px solid var(--border);
        }
        .ai-title-input { flex: 1; min-width: 0; background: transparent; border: 1px solid transparent; color: var(--text); font-weight: 600; font-size: 14px; outline: none; padding: 4px 8px; border-radius: 6px; }
        .ai-title-input:focus { background: var(--tint-med); border-color: var(--accent); }
        #aiClose { background: transparent; border: none; color: var(--muted); font-size: 22px; line-height: 1; cursor: pointer; padding: 2px 6px; border-radius: 6px; }
        #aiClose:hover { background: var(--tint-med); color: var(--text); }
        .ai-msgs { flex: 1; overflow-y: auto; padding: 14px; display: flex; flex-direction: column; gap: 10px; }
        .ai-msg { max-width: 86%; padding: 8px 12px; border-radius: 12px; font-size: 13px; line-height: 1.5; white-space: pre-wrap; word-wrap: break-word; }
        .ai-msg.user { align-self: flex-end; background: var(--accent-strong); color: #fff; border-bottom-right-radius: 4px; }
        .ai-msg.assistant { align-self: flex-start; background: var(--tint-med); border-bottom-left-radius: 4px; }
        .ai-msg.error { align-self: stretch; background: var(--warn-bg); border: 1px solid var(--warn-border); color: var(--warn); font-size: 12px; }
        .ai-msg.typing { align-self: flex-start; background: var(--tint-med); color: var(--muted); }
        .ai-msg.typing .dot { display: inline-block; width: 6px; height: 6px; border-radius: 50%; background: var(--muted); margin: 0 2px; animation: ai-blink 1.2s infinite; }
        .ai-msg.typing .dot:nth-child(2) { animation-delay: .2s; }
        .ai-msg.typing .dot:nth-child(3) { animation-delay: .4s; }
        @keyframes ai-blink { 0%, 80%, 100% { opacity: 0.25; } 40% { opacity: 1; } }
        .ai-msg-img { margin-top: 6px; max-width: 220px; max-height: 160px; border-radius: 8px; display: block; cursor: zoom-in; }
        .ai-input-wrap { border-top: 1px solid var(--border); padding: 10px; display: flex; gap: 8px; background: var(--panel-elevated); }
        .ai-icon-btn { background: var(--tint-med); border: 1px solid var(--border); color: var(--text); border-radius: 8px; width: 38px; height: 38px; display: inline-flex; align-items: center; justify-content: center; cursor: pointer; flex: none; }
        .ai-icon-btn:hover { background: var(--tint-high); border-color: var(--accent); }
        .ai-preview { display: flex; align-items: center; gap: 8px; padding: 8px 10px; background: var(--panel-elevated); border-top: 1px solid var(--border); }
        .ai-preview[hidden] { display: none; }
        .ai-preview img { max-height: 56px; max-width: 90px; border-radius: 6px; border: 1px solid var(--border); object-fit: contain; background: #000; cursor: zoom-in; }
        .ai-preview .ai-prev-meta { color: var(--muted); font-size: 12px; flex: 1; }
        .ai-preview .ai-prev-remove { background: var(--tint-med); border: 1px solid var(--border); color: var(--text); border-radius: 6px; padding: 4px 10px; cursor: pointer; font-size: 12px; }
        #aiInput { flex: 1; min-height: 38px; max-height: 120px; resize: none; padding: 8px 10px; border-radius: 8px; border: 1px solid var(--border); background: var(--input-bg); color: var(--text); font-family: inherit; font-size: 13px; outline: none; }
        #aiInput:focus { border-color: var(--accent); }
        #aiSend { white-space: nowrap; padding: 8px 16px; border-radius: 8px; background: var(--accent); color: #fff; border: 1px solid var(--accent); cursor: pointer; font-weight: 600; }
        #aiSend:hover { background: var(--accent-strong); }
        #aiSend:disabled { opacity: 0.5; cursor: not-allowed; }
    </style>
</head>
<body>
    <div class="topbar">
        <h1>T_EQ1 AMAT NPW</h1>
        <div class="seg-tabs">
            <button type="button" class="seg-btn active" data-sec="weekly">NPW Alarm 週報</button>
            <button type="button" class="seg-btn" data-sec="downchart">down chart 作業區</button>
        </div>
        <span id="saveStatus" class="save-status"></span>
    </div>

    <div class="wrap">
        <style>
        .npw-report-card{background:transparent;color:#111;border:0;border-radius:0;padding:0;margin:0;box-shadow:none;}
        .npw-report-card h2{color:#111;}
        .npw-report-card .npw-toolbar{display:flex;gap:10px;align-items:center;flex-wrap:wrap;margin:0 0 12px;}
        .npw-report-card .npw-toolbar label{font-weight:700;}
        .npw-report-card input[type="date"]{padding:6px 8px;border:1px solid #999;border-radius:4px;background:#fff;color:#111;font-size:14px;}
        .npw-report-card .npw-date-wrap{display:inline-flex;align-items:center;gap:4px;}
        .npw-report-card #calBtn{display:inline-flex;align-items:center;justify-content:center;width:32px;height:32px;padding:0;border:1px solid #999;border-radius:4px;background:#fff;color:#1976d2;cursor:pointer;}
        .npw-report-card #calBtn:hover{background:#eef4ff;border-color:#1976d2;}
        .npw-report-card .npw-gear{display:inline-flex;align-items:center;justify-content:center;width:32px;height:32px;padding:0;border:1px solid #999;border-radius:6px;background:#fff;color:#444;cursor:pointer;}
        .npw-report-card .npw-gear:hover{background:#e8f0fb;color:#1976d2;border-color:#1976d2;}
        .target-cfg{border-collapse:collapse;margin-top:10px;width:100%;}
        .target-cfg th,.target-cfg td{border:1px solid #bbb;padding:6px 8px;text-align:center;font-size:13px;}
        .target-cfg th{background:#f1f5f9;}
        .target-cfg td.ent{text-align:left;font-weight:700;}
        .target-cfg input{width:90px;padding:4px 6px;border:1px solid #999;border-radius:4px;font-size:13px;text-align:right;}
        .npw-report-card #reloadBtn{padding:6px 14px;border:0;border-radius:6px;background:#1976d2;color:#fff;cursor:pointer;}
        .npw-report-card .npw-week-hint{color:#0f4aa8;font-weight:700;}
        .npw-report-card .npw-status{color:#555;font-size:12px;}
        .npw-report-card .npw-error{color:#c00;font-size:12px;white-space:pre-line;margin-bottom:8px;}
        .npw-report-card .report-scroll{overflow:auto;}
        .npw-report-card .report{width:100%;border-collapse:collapse;table-layout:fixed;background:#fff;border:2px solid #222;margin:0 0 18px;}
        .npw-report-card .report th,.npw-report-card .report td{border:1px solid #222;font-size:12px;padding:4px 6px;line-height:1.2;text-align:center;vertical-align:middle;color:#111;}
        .npw-report-card .section-title{background:#b7d2ea;font-weight:700;text-align:left;padding:6px 10px!important;border-bottom:2px solid #222!important;}
        .npw-report-card .h-green{background:#d9f2c2;font-weight:700;}
        .npw-report-card .h-amber{background:#ffe19a;font-weight:700;}
        .npw-report-card .left{text-align:left;}
        .npw-report-card .barcell{position:relative;overflow:hidden;}
        .npw-report-card .barcell .bar{position:absolute;left:0;top:3px;bottom:3px;width:var(--w,0%);background:linear-gradient(to right,#ff6b6b,#ffd1d1);}
        .npw-report-card .barcell .txt{position:relative;z-index:1;font-weight:700;}
        .npw-report-card tfoot td{font-weight:700;}
        .npw-report-card .total-label{text-align:right;background:#f4f4f4;}
        .npw-report-card .total-good{background:#cfe8b6;}
        .npw-report-card .total-warn{background:#fff0b3;}
        .npw-report-card col.entity{width:92px;}
        .npw-report-card col.date{width:74px;}
        .npw-report-card col.statS{width:72px;}
        .npw-report-card col.statM{width:92px;}
        .npw-report-card .alarm-over-target{background-color:#ffd1e6!important;}
        .npw-report-card .total-green-over-yellow{background-color:#ffd1e6!important;}
        .npw-report-card #adderChartDetail,.npw-report-card #nonAdderChartDetail{overflow-x:auto;}
        .npw-report-card .chart-detail{width:100%;border-collapse:collapse;background:#fff;border:2px solid #222;margin:-6px 0 18px;}
        .npw-report-card .chart-detail th,.npw-report-card .chart-detail td{border:1px solid #222;font-size:12px;padding:4px 6px;line-height:1.2;vertical-align:middle;color:#111;text-align:left;word-break:break-all;}
        .npw-report-card .chart-detail th{background:#f5f5f5;font-weight:700;white-space:nowrap;}
        .npw-report-card .chart-detail .cn-col{min-width:260px;white-space:normal;word-break:break-word;}
        .npw-report-card .chart-detail a{color:#1d4ed8;}
        .npw-report-card .npw-mini-btn{font-size:11px;padding:2px 6px;border:1px solid #1976d2;border-radius:4px;background:#fff;color:#1976d2;cursor:pointer;}
        .npw-report-card .npw-mini-btn:hover{background:#1976d2;color:#fff;}
        .npw-report-card .npw-cell-preview{padding:2px!important;}
        .npw-report-card .npw-spark{position:relative;width:372px;height:208px;}
        .npw-report-card .npw-spark canvas{display:block;width:100%!important;height:100%!important;}
        .npw-report-card .npw-cell-map{text-align:center;padding:2px!important;}
        .npw-report-card .adder-map-thumb{width:184px;max-width:184px;height:auto;border:1px solid #bbb;background:#fafafa;object-fit:contain;display:block;margin:0 auto;cursor:zoom-in;}
        .npw-report-card .dup-chart{background:#ffe19a!important;}
        .npw-report-card .dim-row{background:#d9d9d9!important;}
        .npw-report-card .inline-empty{padding:8px 10px;color:#666;font-size:12px;background:#fff;border:1px dashed #999;}
        </style>
        <section id="sec-weekly">
        <div class="card npw-report-card">
            <div class="npw-toolbar">
                <h2 style="margin:0;">NPW Alarm 週報</h2>
                <label for="pickDate">選擇日期</label>
                <span class="npw-date-wrap">
                    <input id="pickDate" type="date" />
                    <button id="calBtn" type="button" title="開啟日期選擇器" aria-label="開啟日期選擇器">
                        <svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <rect x="3" y="4" width="18" height="18" rx="2" ry="2"></rect>
                            <line x1="16" y1="2" x2="16" y2="6"></line>
                            <line x1="8" y1="2" x2="8" y2="6"></line>
                            <line x1="3" y1="10" x2="21" y2="10"></line>
                        </svg>
                    </button>
                </span>
                <span class="npw-week-hint" id="weekHint"></span>
                <button id="reloadBtn" type="button">重新整理</button>
                <button id="targetCfgBtn" type="button" class="npw-gear" title="設定 Weekly Target Count（所有人共用）" aria-label="設定 alarm count target">
                    <svg viewBox="0 0 24 24" width="18" height="18" aria-hidden="true"><path fill="currentColor" d="M19.14 12.94c.04-.3.06-.61.06-.94s-.02-.64-.07-.94l2.03-1.58a.5.5 0 0 0 .12-.61l-1.92-3.32a.5.5 0 0 0-.59-.22l-2.39.96a7.1 7.1 0 0 0-1.62-.94l-.36-2.54a.48.48 0 0 0-.48-.41h-3.84a.48.48 0 0 0-.47.41l-.36 2.54c-.59.24-1.13.57-1.62.94l-2.39-.96a.49.49 0 0 0-.59.22L2.74 8.87a.48.48 0 0 0 .12.61l2.03 1.58c-.05.3-.09.63-.09.94s.02.64.07.94l-2.03 1.58a.5.5 0 0 0-.12.61l1.92 3.32c.12.22.37.29.59.22l2.39-.96c.5.38 1.03.7 1.62.94l.36 2.54c.05.24.24.41.48.41h3.84c.24 0 .44-.17.47-.41l.36-2.54c.59-.24 1.13-.56 1.62-.94l2.39.96c.22.08.47 0 .59-.22l1.92-3.32a.48.48 0 0 0-.12-.61l-2.01-1.58zM12 15.6A3.6 3.6 0 1 1 12 8.4a3.6 3.6 0 0 1 0 7.2z"/></svg>
                </button>
                <span id="status" class="npw-status">資料載入中...</span>
            </div>
            <div id="error" class="npw-error" style="display:none;"></div>

            <!-- ========== ADDER ========== -->
            <div class="report-scroll">
            <table class="report" id="tblAdder">
                <colgroup>
                    <col class="entity">
                    <col class="date"><col class="date"><col class="date"><col class="date"><col class="date"><col class="date"><col class="date">
                    <col class="statS"><col class="statM"><col class="statS"><col class="statS">
                    <col class="statS"><col class="statS"><col class="statM">
                </colgroup>
                <thead>
                    <tr><th class="section-title" colspan="15">ADDER</th></tr>
                    <tr>
                        <th class="h-green">Entity</th>
                        <th class="h-green date-head"></th>
                        <th class="h-green date-head"></th>
                        <th class="h-green date-head"></th>
                        <th class="h-green date-head"></th>
                        <th class="h-green date-head"></th>
                        <th class="h-green date-head"></th>
                        <th class="h-green date-head"></th>
                        <th class="h-amber">Alarm<br/>Counts</th>
                        <th class="h-amber">Over Weekly to<br/>Day Count</th>
                        <th class="h-amber">Weekly to<br/>Day Target</th>
                        <th class="h-amber">Weekly<br/>Target Count</th>
                        <th class="h-amber">Alarm<br/>rate</th>
                        <th class="h-amber">Weekly<br/>Target Rate</th>
                        <th class="h-amber">Total Monitor<br/>Count</th>
                    </tr>
                </thead>
                <tbody>
                    <tr data-entity="NISACVD">
                        <td class="left entity-cell">NISACVD</td>
                        <td></td><td></td><td></td><td></td><td></td><td></td><td></td>
                        <td>0</td>
                        <td class="barcell"><span class="bar"></span><span class="txt">0</span></td>
                        <td>0</td><td>0</td>
                        <td>0%</td><td>0%</td><td>0</td>
                    </tr>
                    <tr data-entity="SACVD">
                        <td class="left entity-cell">SACVD</td>
                        <td></td><td></td><td></td><td></td><td></td><td></td><td></td>
                        <td>0</td>
                        <td class="barcell"><span class="bar"></span><span class="txt">0</span></td>
                        <td>0</td><td>0</td>
                        <td>0%</td><td>0%</td><td>0</td>
                    </tr>
                </tbody>
                <tfoot>
                    <tr>
                        <td class="total-label" colspan="8">Total Alarm</td>
                        <td id="adderTotalAlarm">0</td>
                        <td class="total-good" colspan="2" id="adderTotalAlarmRate">0%</td>
                        <td></td><td></td>
                        <td class="total-warn" colspan="2" id="adderTotalWeeklyTargetRate">0%</td>
                    </tr>
                </tfoot>
            </table>
            </div>
            <div id="adderChartDetail"></div>

            <!-- ========== NON-ADDER ========== -->
            <div class="report-scroll">
            <table class="report" id="tblNonAdder">
                <colgroup>
                    <col class="entity">
                    <col class="date"><col class="date"><col class="date"><col class="date"><col class="date"><col class="date"><col class="date">
                    <col class="statS"><col class="statM"><col class="statS"><col class="statS">
                    <col class="statS"><col class="statS"><col class="statM">
                </colgroup>
                <thead>
                    <tr><th class="section-title" colspan="15">NON-ADDER</th></tr>
                    <tr>
                        <th class="h-green">Entity</th>
                        <th class="h-green date-head"></th>
                        <th class="h-green date-head"></th>
                        <th class="h-green date-head"></th>
                        <th class="h-green date-head"></th>
                        <th class="h-green date-head"></th>
                        <th class="h-green date-head"></th>
                        <th class="h-green date-head"></th>
                        <th class="h-amber">Alarm<br/>Counts</th>
                        <th class="h-amber">Over Weekly to<br/>Day Count</th>
                        <th class="h-amber">Weekly to<br/>Day Target</th>
                        <th class="h-amber">Weekly<br/>Target Count</th>
                        <th class="h-amber">Alarm<br/>rate</th>
                        <th class="h-amber">Weekly<br/>Target Rate</th>
                        <th class="h-amber">Total Monitor<br/>Count</th>
                    </tr>
                </thead>
                <tbody>
                    <tr data-entity="NISACVD">
                        <td class="left entity-cell">NISACVD</td>
                        <td></td><td></td><td></td><td></td><td></td><td></td><td></td>
                        <td>0</td>
                        <td class="barcell"><span class="bar"></span><span class="txt">0</span></td>
                        <td>0</td><td>0</td>
                        <td>0%</td><td>0%</td><td>0</td>
                    </tr>
                    <tr data-entity="SACVD">
                        <td class="left entity-cell">SACVD</td>
                        <td></td><td></td><td></td><td></td><td></td><td></td><td></td>
                        <td>0</td>
                        <td class="barcell"><span class="bar"></span><span class="txt">0</span></td>
                        <td>0</td><td>0</td>
                        <td>0%</td><td>0%</td><td>0</td>
                    </tr>
                </tbody>
                <tfoot>
                    <tr>
                        <td class="total-label" colspan="8">Total Alarm</td>
                        <td id="nonAdderTotalAlarm">0</td>
                        <td class="total-good" colspan="2" id="nonAdderTotalAlarmRate">0%</td>
                        <td></td><td></td>
                        <td class="total-warn" colspan="2" id="nonAdderTotalWeeklyTargetRate">0%</td>
                    </tr>
                </tfoot>
            </table>
            </div>
            <div id="nonAdderChartDetail"></div>
        </div>
        </section>

        <section id="sec-downchart" hidden>
            <div class="dc-toolbar">
                <button id="dcPrev" type="button">◀ 上週</button>
                <input id="dcDate" type="date" />
                <button id="dcNext" type="button">下週 ▶</button>
                <span id="dcWeek" class="npw-week-hint"></span>
            </div>
            <div id="downAdderSummary" style="display:flex;gap:24px;flex-wrap:wrap;margin:8px 0 16px;"></div>
            <!-- iAUTO 自動執行：背景工具狀態 + 機台/測項 → 表單欄位對照設定 -->
            <div class="iauto-panel">
                <div style="display:flex;gap:14px;align-items:center;flex-wrap:wrap;">
                    <span><span class="iauto-dot" id="iautoDot"></span><span id="iautoHealth">iAUTO 背景工具：確認中…</span> <button type="button" id="iautoHealthBtn" class="iauto-sbtn" title="重新偵測背景工具是否在線（讀心跳檔）">刷新</button></span>
                    <span class="hint">使用者：<b id="iautoUser">—</b> <button type="button" id="iautoUserBtn" class="iauto-sbtn">更改</button></span>
                    <a class="iauto-sbtn" style="text-decoration:none;" href="?op=iautotool" title="下載背景工具（zip：NpwIautoWorker.ps1、Start-NpwWorker.cmd、iauto.config.xml、readme…），解壓到自己電腦後雙擊 Start-NpwWorker.cmd">下載背景工具</a>
                    <a class="iauto-sbtn" style="text-decoration:none;" href="iauto_worker/readme.md" target="_blank">背景工具安裝說明</a>
                    <span class="hint">勾選作業區格子時會跳出確認視窗，可選「延測」或「加測備控片」送到你電腦上的 iAUTO 自動執行。</span>
                </div>
                <!-- 排程工作窗格：這個使用者送出的工作與進度、開始 / 完成時間、花費時間 -->
                <details id="iautoQueueBox" style="margin-top:6px;">
                    <summary>排程工作 <span id="iautoQueueSum" class="hint" style="font-weight:400;"></span></summary>
                    <div style="display:flex;gap:10px;align-items:center;flex-wrap:wrap;margin-top:6px;">
                        <label class="hint">顯示 <select id="iautoQueueRange"><option value="0">進行中 + 今天完成的</option><option value="3">最近 3 天</option><option value="21">全部（21 天內）</option></select></label>
                        <label class="hint">送出者 <select id="iautoQueueWho"><option value="all">所有人</option><option value="mine">只看我的</option></select></label>
                        <button type="button" id="iautoQueueRefresh" class="iauto-sbtn">重新整理</button>
                        <button type="button" id="iautoQueueCancelAll" class="iauto-sbtn" hidden title="只取消你自己、還在排隊的工作；執行中的那筆不動（要停請到詳細視窗按中止）">取消我所有排隊中的工作</button>
                        <span class="hint">所有人送的工作與徽章都看得到；格內徽章：延 = 延測、加 = 加測（後面是 chamber），✓ 完成、… 排隊、▶ 執行中、✗ 失敗，虛線框 = 別人送的（滑鼠移上去看送出者）。點一列可看詳細，自己的才能中止；自己已結束的工作可在詳細視窗「移除紀錄」（徽章跟著消失，iAUTO 的 NC 不受影響）；時間是你電腦的本地時間，花費 = 背景工具開始到完成。</span>
                    </div>
                    <div id="iautoQueue" style="margin-top:6px;overflow:auto;"></div>
                </details>
                <!-- 所有使用者的背景工具心跳：誰在線、在做哪一筆、排隊幾筆（維運用；每台電腦各自處理自己名字的佇列） -->
                <details id="iautoWorkersBox" style="margin-top:6px;">
                    <summary>所有背景工具 <span id="iautoWorkersSum" class="hint" style="font-weight:400;"></span></summary>
                    <div style="display:flex;gap:10px;align-items:center;flex-wrap:wrap;margin-top:6px;">
                        <button type="button" id="iautoWorkersRefresh" class="iauto-sbtn">重新整理</button>
                        <span class="hint">每個使用者自己電腦上的背景工具（90 秒內有心跳算在線；打開這個窗格時每 15 秒自動更新）。</span>
                    </div>
                    <div id="iautoWorkers" style="margin-top:6px;overflow:auto;"></div>
                </details>
                <details style="margin-top:6px;">
                    <summary>iAUTO 表單欄位對照設定（機台 / 測項 → AREA、EQPTYPE、EQPID、MONITOR NAME…）</summary>
                    <div class="hint" style="margin-top:6px;">JSON 格式：<code>defaults</code>（所有工作共用的預設值；<code>LIFE_START_OFFSET_DAY / LIFE_END_OFFSET_DAY</code> 與 <code>_NIGHT</code> 是延測 Life Time 相對排程日的天數，預設 -1 / +1；加測用 <code>ADHOC_LIFE_START_OFFSET_DAY</code> 等，預設 -1 / 0；一次性測機只能一天，背景工具會依測項排程時刻自動決定從排程日前一天或當天起）、<code>machines["機台"]</code>（AREA、EQPTYPE、EQPID、SUBEQPID、ISBYEQP）、<code>items["測項"]</code>（MONITOR_NAME：延測時用來在 QUERY 結果的 MONITOR NAME 欄挑列，可用 <code>*</code> 萬用字元、<code>;</code> 分隔多個，符合的列全部加入；另有 CHAMBERS（該測項可勾的 chamber，例如 <code>AC,BC</code>）、CHILD_EQPID <code>-</code> 表示加測第二頁不填、NEW_MONITOR_SUFFIX、COMMENT）、<code>typeItems["EQPTYPE|測項"]</code>（依機型，例如 <code>NISACVD|XFER</code>）、<code>machineItems["機台|測項"]</code>（同時指定時優先）。送出前視窗內仍可逐格修改。</div>
                    <textarea id="iautoMapText" spellcheck="false"></textarea>
                    <div style="margin-top:6px;display:flex;gap:8px;align-items:center;">
                        <button type="button" id="iautoMapSave" class="iauto-sbtn">儲存設定</button>
                        <button type="button" id="iautoMapExample" class="iauto-sbtn">填入範例</button>
                        <span id="iautoMapStatus" class="hint"></span>
                    </div>
                </details>
            </div>
            <div id="downSchedule"></div>
        </section>

    <!-- 勾選作業區後的確認視窗：延測 / 加測備控片 / 只記錄 -->
    <div id="iautoModal" class="iauto-modal" hidden>
        <div class="iauto-box">
            <h3 id="iautoTitle">自動執行 iAUTO</h3>
            <div class="row"><span class="hint" id="iautoInfo"></span></div>
            <div class="row">
                <label><input type="radio" name="iautoAct" value="extend" checked /> 延測（NPW Customization 延測）</label>
                <label><input type="radio" name="iautoAct" value="adhoc" /> 加測備控片（NPW Customization 加測）</label>
                <label><input type="radio" name="iautoAct" value="both" /> 延測 + 加測（排隊依序：先延測，再加測）</label>
                <label><input type="radio" name="iautoAct" value="none" /> 只記錄完成，不送 iAUTO</label>
            </div>
            <div class="row" id="iautoCommon">
                <label class="f">Start Date<input type="date" id="iautoStart" /></label>
                <label class="f">End Date<input type="date" id="iautoEnd" /></label>
                <label class="f">NC Type<select id="iautoNc"></select></label>
                <label class="f" style="flex:1;min-width:260px;">PURPOSE<input type="text" id="iautoPurpose" /></label>
            </div>
            <div id="iautoFields"></div>
            <div class="hint" id="iautoWorkerHint" style="margin-top:8px;"></div>
            <div class="err" id="iautoErr"></div>
            <div class="actions">
                <button type="button" class="btn ghost" id="iautoCancel">取消（不勾選）</button>
                <button type="button" class="btn" id="iautoSubmit">確認送出</button>
            </div>
        </div>
    </div>
    <!-- Weekly Target Count 設定（週報區的齒輪） -->
    <div id="targetCfgModal" class="iauto-modal" hidden>
        <div class="iauto-box" style="width:460px;">
            <h3>Alarm Count Target 設定</h3>
            <div class="hint">Weekly Target Count，存檔後所有人看到的都會改（週報表格、粉紅標記、作業區上方的 Target）。</div>
            <table class="target-cfg" id="targetCfgTable"></table>
            <div class="hint" id="targetCfgInfo" style="margin-top:6px;"></div>
            <div class="err" id="targetCfgErr" style="color:#b91c1c;margin-top:4px;"></div>
            <div class="actions">
                <button type="button" class="btn ghost" id="targetCfgReset" title="把輸入框填回程式內建的預設值（按儲存才生效）">填回預設值</button>
                <button type="button" class="btn ghost" id="targetCfgCancel">取消</button>
                <button type="button" class="btn" id="targetCfgSave">儲存</button>
            </div>
        </div>
    </div>
    <!-- 工作狀態 / 結果 -->
    <div id="iautoJobModal" class="iauto-modal" hidden>
        <div class="iauto-box">
            <h3 id="iautoJobTitle">iAUTO 工作</h3>
            <div id="iautoJobBody" class="hint"></div>
            <div class="actions">
                <button type="button" class="btn ghost" id="iautoJobCancel" hidden>取消此工作</button>
                <button type="button" class="btn ghost" id="iautoJobRetry" hidden>重新送出</button>
                <button type="button" class="btn ghost" id="iautoJobDelete" hidden title="刪掉這筆工作紀錄（徽章、清單、截圖、紀錄），不會動到 iAUTO 裡已建立的 NC">移除紀錄</button>
                <button type="button" class="btn" id="iautoJobClose">關閉</button>
            </div>
        </div>
    </div>
    </div>

    <script>
    // 上方區塊切換：NPW Alarm 週報 / down chart 作業區
    (function(){
        const btns=[...document.querySelectorAll('.seg-btn')];
        const secs={weekly:document.getElementById('sec-weekly'),downchart:document.getElementById('sec-downchart')};
        function show(name){
            for(const k in secs){if(secs[k])secs[k].hidden=(k!==name);}
            btns.forEach(b=>b.classList.toggle('active',b.getAttribute('data-sec')===name));
        }
        btns.forEach(b=>b.addEventListener('click',()=>show(b.getAttribute('data-sec'))));
    })();
    </script>

    <script>
    // NPW Alarm 週報：沿用原工具(TF2_NPW.html)的判讀邏輯，資料來源改為
    // NPW_Alarm.aspx?op=alarm（DB: GPTDB_USPC.dbo.TF2_NPW_CHART）。
    (function () {
        // 自我參照目前頁面（NPW_Alarm.aspx 或 NPW_Alarm_TF1.aspx），讓 TF1/TF2 各自打自己的後端
        const PAGE = location.pathname.split('/').pop() || 'NPW_Alarm.aspx';
        // ===== 日期工具 =====
        function toISODateLocal(d){const y=d.getFullYear(),m=String(d.getMonth()+1).padStart(2,'0'),dd=String(d.getDate()).padStart(2,'0');return `${y}-${m}-${dd}`;}
        function fmtYMD(d){const y=d.getFullYear(),m=String(d.getMonth()+1).padStart(2,'0'),dd=String(d.getDate()).padStart(2,'0');return `${y}/${m}/${dd}`;}
        function fmtYMDDash(d){const y=d.getFullYear(),m=String(d.getMonth()+1).padStart(2,'0'),dd=String(d.getDate()).padStart(2,'0');return `${y}-${m}-${dd}`;}
        // 以「選擇日往前的禮拜二」為第一天
        function startTuesdayFor(sel){const d=new Date(sel.getFullYear(),sel.getMonth(),sel.getDate());const diff=((d.getDay()-2)+7)%7;d.setDate(d.getDate()-diff);return d;}
        function getWeekNumber(d){const date=new Date(d.getFullYear(),d.getMonth(),d.getDate());const dayNr=(date.getDay()+6)%7;date.setDate(date.getDate()-dayNr+3);const ft=new Date(date.getFullYear(),0,4);const fd=(ft.getDay()+6)%7;ft.setDate(ft.getDate()-fd+3);return 1+Math.round((date-ft)/(7*24*3600*1000));}

        function setHeadersByPickedDate(picked){
            const start=startTuesdayFor(picked);
            const a=document.querySelectorAll('#tblAdder .date-head');
            const n=document.querySelectorAll('#tblNonAdder .date-head');
            for(let i=0;i<7;i++){const d=new Date(start.getFullYear(),start.getMonth(),start.getDate());d.setDate(start.getDate()+i);const t=fmtYMD(d);if(a[i])a[i].textContent=t;if(n[i])n[i].textContent=t;}
        }

        // ===== 目標設定（沿用原工具給定值）=====
        const WEEKLY_TARGET_ADDER={NISACVD:6,ULKCVD:6,SACVD:7,TEOSPE:10,CUSILPE:5,BLOKCVD:5,DARC:1,OXSE:1,APF:1,TTOX:0,ALDOX:0,HKG:2,CUTTOX:1,SILPE:0,CULKCVD:0};
        const WEEKLY_TARGET_NON_ADDER={CUSILPE:19,ULKCVD:20,TEOSPE:17,SACVD:14,NISACVD:17,OXSE:2,HKG:3,TTOX:2,DARC:5,SILPE:1,BLOKCVD:2,APF:5,CUTTOX:3,CUKVALUE:0,CULKCVD:1,ALDOX:1};
        // 齒輪設定存的值（伺服器 shared\alarm_targets.json，所有人共用）蓋過上面的內建值：{adder:{NISACVD:6,…},nonAdder:{…},by,at}
        let _targetCfg={adder:{},nonAdder:{}};
        function getWeeklyTargetDefault(e,isAdder){const t=isAdder?WEEKLY_TARGET_ADDER:WEEKLY_TARGET_NON_ADDER;return t[e]!=null?t[e]:0;}
        function getWeeklyTargetCount(e,isAdder){const o=(isAdder?_targetCfg.adder:_targetCfg.nonAdder)||{};const v=o[e];return (v!=null&&v!==''&&isFinite(Number(v)))?Number(v):getWeeklyTargetDefault(e,isAdder);}
        const WEEKLY_TARGET_RATE_ADDER={ULKCVD:1.49,TEOSPE:1.26,SACVD:1.35,BLOKCVD:1.95,CUSILPE:1.09,CUTTOX:0.52,NISACVD:1.17,HKG:1.46,DARC:1.84,SILPE:2.10,APF:0.62,OXSE:2.22,TTOX:0.68,CULKCVD:0.00};
        const WEEKLY_TARGET_RATE_NON_ADDER={TEOSPE:0.90,SACVD:0.60,ULKCVD:0.90,CUSILPE:0.60,HKG:0.60,NISACVD:0.60,TTOX:0.60,SILPE:0.60,DARC:0.60,BLOKCVD:0.60,CUTTOX:0.60,APF:0.60,OXSE:0.60,CULKCVD:0.60,CUKVALUE:0.60,ALDOX:0.60};
        function getWeeklyTargetRate(e,isAdder){const t=isAdder?WEEKLY_TARGET_RATE_ADDER:WEEKLY_TARGET_RATE_NON_ADDER;return t[e]!=null?t[e]:0;}

        // ===== 狀態 =====
        let rawData=[];
        let chartAlarmStats={};
        let chartAlarmDateStats={};
        let chartMeasurePu={}; // key|chartKey -> MEASUREPU
        let chartAlarmSeq={};  // key|chartKey -> Set(CHART_SEQ)
        let chartProcUnit={};  // key|chartKey -> PROCESSUNIT
        let chartPort={};      // key|chartKey -> Set(PORTID)（來自 ews_lothist，背景載入）
        let chartAlarmMean={}; // key|chartKey -> MEAN_VALUE (代表 alarm 點，與 CHART_SEQ 同一筆)
        let chartAlarmWafer={};// key|chartKey -> WAFER (同一筆代表 alarm 點)
        let chartParameter={}; // key|chartKey -> PARAMETER (profile myParaList 用)
        function setStatus(t,c){const s=document.getElementById('status');s.textContent=t||'';if(c)s.style.color=c;}
        function showError(t){const e=document.getElementById('error');e.textContent=t||'';e.style.display=t?'block':'none';}

        // ===== 從 DB 載入該週原始資料 =====
        async function loadFromDb(picked){
            showError('');
            setStatus('資料載入中...','#555');
            try{
                const qs=new URLSearchParams({op:'alarm'});
                if(picked)qs.set('date',toISODateLocal(picked));
                const res=await fetch(PAGE+'?'+qs.toString(),{cache:'no-store'});
                const data=await res.json();
                if(!data.ok)throw new Error(data.error||('HTTP '+res.status));
                rawData=data.rows||[];
                setStatus('資料載入完成（'+(data.week?data.week.label:'')+'　'+rawData.length+' 筆）','#006400');
            }catch(err){
                console.error(err);
                setStatus('','');
                showError('讀取資料發生錯誤：\n'+err.message);
                rawData=[];
                throw err;
            }
        }

        // ===== 統計（沿用原工具，欄位改為 DB）=====
        function buildStats(picked){
            const start=startTuesdayFor(picked);
            const days=[];
            for(let i=0;i<7;i++){const d=new Date(start.getFullYear(),start.getMonth(),start.getDate());d.setDate(start.getDate()+i);days.push(fmtYMDDash(d));}
            const stats={};
            chartAlarmStats={};chartAlarmDateStats={};chartMeasurePu={};chartAlarmSeq={};chartProcUnit={};chartAlarmMean={};chartAlarmWafer={};chartParameter={};chartPort={};
            function entOf(pu){if(!pu)return null;const s=String(pu).toUpperCase();const i=s.indexOf('-');return i===-1?s:s.substring(0,i);}

            for(const row of rawData){
                const entity=entOf(row.PROCESSUNIT);
                if(!entity)continue;

                let ut=row.UPDATE_TIME;
                if(!ut)continue;
                if(typeof ut==='string'){ut=ut.substring(0,10);}
                else{const j=new Date(ut);if(isNaN(j.getTime()))continue;ut=fmtYMDDash(j);}
                if(!days.includes(ut))continue;

                const MT=String(row.MONITOR_TYPE||'').toUpperCase();
                const CT=String(row.CHART_TYPE||'').trim().toUpperCase();
                const CN=row.CHART_NAME||'';
                const CID=row.CHART_ID||'';
                const isEng=String(row.CHART_DESC||'').trim().toUpperCase()==='ENGINEERING';
                const alarmCnt=Number(row.ALARM_COUNT)||0;

                if(!stats[entity])stats[entity]={daily:{},sum:{alarmAdder:0,alarmNonAdder:0,totalMonAdder:0,totalMonNonAdder:0}};
                const es=stats[entity];
                if(!es.daily[ut])es.daily[ut]={alarmAdder:0,alarmNonAdder:0,totalMonAdder:0,totalMonNonAdder:0};
                const ds=es.daily[ut];

                const MON=1; // DB 無 MON_CNT，一列算 1（同原工具預設）

                // Total Monitor Count（MONITOR_TYPE=NORMAL/PM 且非 Engineering）
                if((MT==='NORMAL'||MT==='PM')&&!isEng){
                    if(CT==='C-C'){ds.totalMonAdder+=MON;es.sum.totalMonAdder+=MON;}
                    else if(CT==='XBAR'){ds.totalMonNonAdder+=MON;es.sum.totalMonNonAdder+=MON;}
                }

                // Alarm 條件
                if(MT!=='NORMAL'&&MT!=='PM')continue;
                if(!(alarmCnt>=1))continue;
                if(isEng)continue;

                let isAdder;
                if(CT==='C-C'){isAdder=true;ds.alarmAdder+=1;es.sum.alarmAdder+=1;}
                else if(CT==='XBAR'){isAdder=false;ds.alarmNonAdder+=1;es.sum.alarmNonAdder+=1;}
                else continue;

                // Chart 層級 alarm 統計
                const key=fmtYMDDash(start)+'|'+entity+'|'+(isAdder?'ADDER':'NON_ADDER');
                if(!chartAlarmStats[key])chartAlarmStats[key]={};
                const ck=CID+'||'+CN;
                chartAlarmStats[key][ck]=(chartAlarmStats[key][ck]||0)+1;
                if(!chartAlarmDateStats[key])chartAlarmDateStats[key]={};
                if(!chartAlarmDateStats[key][ck])chartAlarmDateStats[key][ck]=new Set();
                chartAlarmDateStats[key][ck].add(ut);
                if(row.MEASUREPU!=null&&String(row.MEASUREPU).trim()!=='')chartMeasurePu[key+'|'+ck]=String(row.MEASUREPU);
                if(row.PROCESSUNIT!=null)chartProcUnit[key+'|'+ck]=String(row.PROCESSUNIT);
                {const plk=_portLookup[String(row.LOT||'')+'|'+ut+'|'+(isAdder?'A':'N')];if(plk&&plk.size){const pk=key+'|'+ck;if(!chartPort[pk])chartPort[pk]=new Set();plk.forEach(p=>chartPort[pk].add(p));}}
                if(row.PARAMETER!=null&&String(row.PARAMETER).trim()!==''&&chartParameter[key+'|'+ck]==null)chartParameter[key+'|'+ck]=String(row.PARAMETER);
                if(row.CHART_SEQ!=null&&String(row.CHART_SEQ).trim()!==''){
                    const sk=key+'|'+ck;
                    if(!chartAlarmSeq[sk]){chartAlarmSeq[sk]=new Set();if(chartAlarmMean[sk]==null&&row.MEAN_VALUE!=null)chartAlarmMean[sk]=row.MEAN_VALUE;if(chartAlarmWafer[sk]==null&&row.WAFER!=null)chartAlarmWafer[sk]=row.WAFER;}
                    chartAlarmSeq[sk].add(String(row.CHART_SEQ).trim());
                }
            }
            return {stats,days};
        }

        function updateTableByStats(tableId,stats,days,isAdder,picked){
            const tbl=document.getElementById(tableId);
            const tbody=tbl.querySelector('tbody');
            const rows=tbody.querySelectorAll('tr[data-entity]');

            let totalAlarmAll=0,totalMonitorAll=0;

            const start=startTuesdayFor(picked);
            const pm=new Date(picked);pm.setHours(0,0,0,0);
            const sm=new Date(start);sm.setHours(0,0,0,0);
            const dayIndex=Math.floor((pm-sm)/(24*3600*1000));
            const dayOfRange=Math.min(Math.max(dayIndex+1,1),7);

            rows.forEach(row=>{
                const entity=row.getAttribute('data-entity');
                const es=stats[entity]||null;

                const dateTds=Array.from(row.querySelectorAll('td')).slice(1,8);
                let alarmCount=0;
                for(let i=0;i<7;i++){
                    const dayStr=days[i];
                    let value='';
                    if(es&&es.daily[dayStr]){const ds=es.daily[dayStr];value=isAdder?(ds.alarmAdder||''):(ds.alarmNonAdder||'');}
                    dateTds[i].textContent=value?String(value):'';
                }

                let totalMonitor=0;
                if(es){
                    if(isAdder){alarmCount=es.sum.alarmAdder||0;totalMonitor=es.sum.totalMonAdder||0;}
                    else{alarmCount=es.sum.alarmNonAdder||0;totalMonitor=es.sum.totalMonNonAdder||0;}
                }

                const tds=row.querySelectorAll('td');

                // Alarm Counts (第 9 欄)
                const alarmTd=tds[8];
                alarmTd.textContent=alarmCount?String(alarmCount):'0';

                // Weekly Target Count
                const weeklyTargetCount=getWeeklyTargetCount(entity,isAdder);
                // Weekly to Day Target = Weekly Target Count * (今天是第幾天 / 7)
                let weeklyToDayTarget=0;
                if(dayOfRange>0)weeklyToDayTarget=Math.round(weeklyTargetCount*(dayOfRange/7));

                // Over Weekly to Day Count (第 10 欄, barcell)
                const overTd=tds[9];
                const txt=overTd.querySelector('.txt');
                const overCount=Math.max(0,alarmCount-weeklyToDayTarget);
                txt.textContent=overCount?String(overCount):'0';
                let widthPercent=0;
                if(overCount>0)widthPercent=Math.min(100,overCount*10);
                overTd.style.setProperty('--w',widthPercent+'%');

                // Weekly to Day Target (第 11 欄) & Weekly Target Count (第 12 欄)
                tds[10].textContent=weeklyToDayTarget?String(weeklyToDayTarget):'0';
                tds[11].textContent=weeklyTargetCount?String(weeklyTargetCount):'0';

                // Alarm rate (第 13 欄)
                let alarmRate=0;
                if(totalMonitor>0)alarmRate=alarmCount/totalMonitor;
                tds[12].textContent=(alarmRate*100).toFixed(2)+'%';

                // Weekly Target Rate (第 14 欄)
                tds[13].textContent=getWeeklyTargetRate(entity,isAdder).toFixed(2)+'%';

                // Total Monitor Count (第 15 欄)
                tds[14].textContent=totalMonitor?String(totalMonitor):'0';

                // Alarm Counts > Weekly Target Count 粉紅標記
                if(alarmCount>weeklyTargetCount)alarmTd.classList.add('alarm-over-target');
                else alarmTd.classList.remove('alarm-over-target');

                totalAlarmAll+=alarmCount;totalMonitorAll+=totalMonitor;
            });

            // 表尾
            if(isAdder){
                document.getElementById('adderTotalAlarm').textContent=String(totalAlarmAll);
                document.getElementById('adderTotalAlarmRate').textContent=totalMonitorAll>0?(totalAlarmAll/totalMonitorAll*100).toFixed(2)+'%':'0%';
                document.getElementById('adderTotalWeeklyTargetRate').textContent='1.48%';
            }else{
                document.getElementById('nonAdderTotalAlarm').textContent=String(totalAlarmAll);
                document.getElementById('nonAdderTotalAlarmRate').textContent=totalMonitorAll>0?(totalAlarmAll/totalMonitorAll*100).toFixed(2)+'%':'0%';
                document.getElementById('nonAdderTotalWeeklyTargetRate').textContent='0.75%';
            }

            // 綠色(Total Alarm rate) > 黃色(Total Weekly Target Rate) 時綠色變粉紅
            const tf=tbl.querySelector('tfoot tr');
            if(tf){
                const cells=tf.querySelectorAll('td');
                const g=cells[2],y=cells[5];
                if(g&&y){
                    const gv=parseFloat(g.textContent.replace('%','').trim())||0;
                    const yv=parseFloat(y.textContent.replace('%','').trim())||0;
                    if(gv>yv)g.classList.add('total-green-over-yellow');else g.classList.remove('total-green-over-yellow');
                }
            }
        }

        let _lastStats=null;
        // ===== Port 背景載入（op=port）=====
        // Port 的跨庫查詢較慢，改為與主查詢平行、不阻塞頁面渲染：
        // 主表先顯示（Port 欄為 ...），查詢回來後就地填入格子，不重繪表格。
        let _portLookup={};      // 'LOT|yyyy-mm-dd' -> Set(PORTID)
        let _portsLoading=false;
        let _portSeq=0;          // 防止換週後舊回應覆蓋新資料
        async function loadPorts(picked){
            const seq=++_portSeq;
            _portLookup={};_portsLoading=true;
            try{
                const qs=new URLSearchParams({op:'port',date:toISODateLocal(picked)});
                const res=await fetch(PAGE+'?'+qs.toString(),{cache:'no-store'});
                const data=await res.json();
                if(seq!==_portSeq)return;
                if(data.ok)for(const r of (data.rows||[])){
                    // key 含 BLK（A=ADDER/N=NON-ADDER）：NON-ADDER 只用 LOTID+日期對應
                    //（不比 RECIPE/PPID），同一 LOT 同日兩區塊的 port 集合可能不同
                    const k=String(r.LOT||'')+'|'+String(r.UPDATE_TIME||'')+'|'+String(r.BLK||'A');
                    const p=String(r.PORTID==null?'':r.PORTID).trim();
                    if(!p)continue;
                    if(!_portLookup[k])_portLookup[k]=new Set();
                    _portLookup[k].add(p);
                }
            }catch(e){/* 查不到就留空 */}
            if(seq!==_portSeq)return;
            _portsLoading=false;
            applyPorts(picked);
        }
        // 依 rawData + _portLookup 重建 chartPort（與 buildStats 同樣的列篩選）
        function rebuildChartPort(picked){
            chartPort={};
            const start=startTuesdayFor(picked);
            const days=[];for(let i=0;i<7;i++){const d=new Date(start.getFullYear(),start.getMonth(),start.getDate());d.setDate(start.getDate()+i);days.push(fmtYMDDash(d));}
            const entOf=pu=>{if(!pu)return null;const s=String(pu).toUpperCase();const i=s.indexOf('-');return i===-1?s:s.substring(0,i);};
            for(const row of rawData){
                const entity=entOf(row.PROCESSUNIT);if(!entity)continue;
                let ut=row.UPDATE_TIME;if(!ut)continue;
                if(typeof ut==='string'){ut=ut.substring(0,10);}else{const j=new Date(ut);if(isNaN(j.getTime()))continue;ut=fmtYMDDash(j);}
                if(!days.includes(ut))continue;
                const MT=String(row.MONITOR_TYPE||'').toUpperCase();
                if(MT!=='NORMAL'&&MT!=='PM')continue;
                if(!(Number(row.ALARM_COUNT)>=1))continue;
                if(String(row.CHART_DESC||'').trim().toUpperCase()==='ENGINEERING')continue;
                const CT=String(row.CHART_TYPE||'').trim().toUpperCase();
                let isAdder;if(CT==='C-C')isAdder=true;else if(CT==='XBAR')isAdder=false;else continue;
                const plk=_portLookup[String(row.LOT||'')+'|'+ut+'|'+(isAdder?'A':'N')];
                if(!plk||!plk.size)continue;
                const pk=fmtYMDDash(start)+'|'+entity+'|'+(isAdder?'ADDER':'NON_ADDER')+'|'+(row.CHART_ID||'')+'||'+(row.CHART_NAME||'');
                if(!chartPort[pk])chartPort[pk]=new Set();
                plk.forEach(p=>chartPort[pk].add(p));
            }
        }
        // 把 chartPort 值就地填入 Port 欄（不重繪表格、不重載圖）
        function applyPorts(picked){
            rebuildChartPort(picked);
            document.querySelectorAll('td.port-cell').forEach(td=>{
                const s=chartPort[td.getAttribute('data-pk')];
                td.textContent=(s&&s.size)?Array.from(s).sort().join(', '):(_portsLoading?'...':'');
            });
        }

        function refreshTables(picked){
            const {stats,days}=buildStats(picked);
            _lastStats=stats;
            updateTableByStats('tblAdder',stats,days,true,picked);
            updateTableByStats('tblNonAdder',stats,days,false,picked);
            renderInlineChartDetails(picked);
            renderDownAdderSummary(stats,picked);
            renderSchedule(picked);
        }

        // ===== 測機排程表（連續週期引擎）=====
        // 每台 chamber 只在自己班別(日測/夜測)出現。
        // ev: 週期事件 {items:'A+B', every:N天, from:'YYYY-MM-DD' 基準日}；
        //     某天若 (該天-基準日) 為 every 的整數倍即命中，連續跨週推算。
        // cells: 尚未提供週期規則者，暫用固定週樣板(鍵=週內第幾天,0=週二)。
        const ITEM_ORDER=['HTSIN130_11','PEOX50A','5.5K','USG50','2K','CHC 2K','DAILY2_PA','DAILY4_PA','D2_PA','D4_PA','DAILY_PA','FSPA','XFER','Weekly PA'];
        function itemRank(t){const i=ITEM_ORDER.indexOf(t);return i<0?ITEM_ORDER.length-0.5:i;}
        const SCHEDULE=[
            { title:'NISA_SIN (HTSIN130_11 + PEOX50A)', rows:[
                { name:'NISACVD-B01', shift:'日', ev:[ {items:'Weekly PA',every:7,from:'2026-06-17'}, {items:'XFER',every:2,from:'2026-06-17'}, {items:'HTSIN130_11+PEOX50A',every:3,from:'2026-06-17'} ] },
                { name:'NISACVD-B06', shift:'日', ev:[ {items:'HTSIN130_11+PEOX50A+XFER',every:3,from:'2026-06-16'}, {items:'Weekly PA',every:7,from:'2026-06-16'} ] },
                { name:'NISACVD-B07', shift:'日', ev:[ {items:'HTSIN130_11+PEOX50A+XFER',every:3,from:'2026-06-16'}, {items:'Weekly PA',every:7,from:'2026-06-18'} ] },
                { name:'NISACVD-B08', shift:'夜', ev:[ {items:'HTSIN130_11+PEOX50A+XFER',every:3,from:'2026-06-17'}, {items:'Weekly PA',every:7,from:'2026-06-21'} ] }
            ]},
            { title:'NISA_SIN4D4C (FSPA)', rows:[
                { name:'NISACVD-B02', shift:'夜', ev:[ {items:'XFER',every:3,from:'2026-08-17'}, {items:'FSPA',every:3,from:'2026-08-18'}, {items:'Weekly PA',every:7,from:'2026-08-14'} ] },
                { name:'NISACVD-B04', shift:'夜', ev:[ {items:'XFER',every:3,from:'2026-08-15'}, {items:'FSPA',every:3,from:'2026-08-17'}, {items:'Weekly PA',every:7,from:'2026-08-17'} ] },
                { name:'NISACVD-B05', shift:'日', ev:[ {items:'XFER',every:3,from:'2026-08-18'}, {items:'FSPA',every:3,from:'2026-08-18'}, {items:'Weekly PA',every:7,from:'2026-08-17'} ] },
                { name:'NISACVD-B09', shift:'夜', ev:[ {items:'XFER',every:3,from:'2026-08-17'}, {items:'FSPA',every:3,from:'2026-08-17'}, {items:'Weekly PA',every:7,from:'2026-08-17'} ] },
                { name:'NISACVD-B10', shift:'日', ev:[ {items:'XFER',every:3,from:'2026-08-19'}, {items:'FSPA',every:3,from:'2026-08-19'}, {items:'Weekly PA',every:7,from:'2026-08-17'} ] },
                { name:'NISACVD-B11', shift:'日', ev:[ {items:'XFER',every:3,from:'2026-08-17'}, {items:'FSPA',every:3,from:'2026-08-17'}, {items:'Weekly PA',every:7,from:'2026-08-18'} ] }
            ]},
            { title:'NISA_USG (DAILY_PA)', rows:[
                { name:'NISACVD-B03', shift:'夜', ev:[ {items:'XFER',every:3,from:'2026-06-16'}, {items:'DAILY_PA',every:3,from:'2026-06-17'} ] },
                { name:'NISACVD-B12', shift:'日', ev:[ {items:'XFER',every:3,from:'2026-06-17'}, {items:'DAILY_PA',every:3,from:'2026-06-17'} ] },
                { name:'NISACVD-B13', shift:'夜', ev:[ {items:'XFER',every:3,from:'2026-06-16'}, {items:'DAILY_PA',every:3,from:'2026-06-16'} ] },
                { name:'NISACVD-B14', shift:'日', ev:[ {items:'XFER',every:3,from:'2026-06-16'}, {items:'DAILY_PA',every:3,from:'2026-06-16'} ] }
            ]},
            { title:'SACVD_HARP (5.5K)', rows:[
                { name:'SACVD-B01', shift:'日', ev:[ {items:'5.5K',every:3,from:'2026-06-17'}, {items:'XFER',every:3,from:'2026-06-17'} ] },
                { name:'SACVD-B04', shift:'夜', ev:[ {items:'5.5K',every:3,from:'2026-06-18'}, {items:'XFER',every:3,from:'2026-06-18'} ] },
                { name:'SACVD-B06', shift:'夜', ev:[ {items:'5.5K',every:3,from:'2026-06-16'}, {items:'XFER',every:3,from:'2026-06-16'} ] },
                { name:'SACVD-B08', shift:'日', ev:[ {items:'5.5K',every:3,from:'2026-06-18'}, {items:'XFER',every:3,from:'2026-06-18'} ] },
                { name:'SACVD-B09', shift:'日', ev:[ {items:'5.5K',every:3,from:'2026-06-16'}, {items:'XFER',every:3,from:'2026-06-16'} ] },
                { name:'SACVD-B10', shift:'日', ev:[ {items:'5.5K',every:3,from:'2026-10-06'}, {items:'XFER',every:3,from:'2026-10-06'} ] }
            ]},
            { title:'SACVD_SA (USG50 / 2K)', rows:[
                { name:'SACVD-B02', shift:'夜', ev:[ {items:'USG50',every:2,from:'2026-06-17'}, {items:'XFER',every:3,from:'2026-06-18'}, {items:'CHC 2K',every:3,from:'2026-06-18'} ] },
                { name:'SACVD-B11', shift:'日', ev:[ {items:'USG50',every:2,from:'2026-06-16'}, {items:'XFER',every:3,from:'2026-06-17'} ] },
                { name:'SACVD-B12', shift:'夜', ev:[ {items:'USG50',every:2,from:'2026-06-16'}, {items:'XFER',every:3,from:'2026-06-16'} ] },
                { name:'SACVD-B81', shift:'日', ev:[ {items:'XFER',every:3,from:'2026-10-02'}, {items:'2K',every:3,from:'2026-10-02'} ] }
            ]},
            { title:'SACVD_SMT（B03B / B03C / B07A 只測 SABOX110 PA）', rows:[
                { name:'SACVD-B03', shift:'日', ev:[ {items:'XFER',every:3,from:'2026-06-18'}, {items:'DAILY2_PA',every:2,from:'2026-06-16'}, {items:'DAILY4_PA',every:4,from:'2026-06-16'} ] },
                { name:'SACVD-B05', shift:'夜', ev:[ {items:'XFER',every:3,from:'2026-06-16'}, {items:'D2_PA',every:2,from:'2026-06-17'}, {items:'D4_PA',every:4,from:'2026-06-19'} ] },
                { name:'SACVD-B07', shift:'夜', ev:[ {items:'XFER',every:3,from:'2026-06-17'}, {items:'D2_PA',every:2,from:'2026-06-16'}, {items:'D4_PA',every:4,from:'2026-06-18'} ] }
            ]}
        ];
        function schedCell(row,date,idx){
            if(row.ev){
                const items=[];
                row.ev.forEach(ev=>{
                    const a=new Date(ev.from+'T00:00:00');
                    const diff=Math.round((date-a)/86400000);
                    if(((diff%ev.every)+ev.every)%ev.every===0)
                        ev.items.split('+').forEach(t=>{t=t.trim();if(t&&items.indexOf(t)<0)items.push(t);});
                });
                items.sort((a,b)=>itemRank(a)-itemRank(b));
                return items;
            }
            return ((row.cells&&row.cells[idx])||'').split('\n').filter(Boolean);
        }
        // 勾選狀態：存在伺服器 JSON 檔，所有人共用；值為 {by,at} 記錄勾選人/時間
        let schedChecks={};
        let _schedPicked=null;
        let schedUser=(localStorage.getItem('npw.user')||'').trim();
        function ensureUser(){
            if(!schedUser){schedUser=((window.prompt('請輸入你的名字（用於記錄勾選人）')||'').trim());if(schedUser)localStorage.setItem('npw.user',schedUser);}
            return schedUser;
        }
        function checkMeta(v){
            if(v&&typeof v==='object')return (v.by?('勾選人：'+v.by):'勾選')+(v.at?('　時間：'+v.at):'');
            return v?'已勾選':'';
        }
        function applyChecksToDOM(){
            const box=document.getElementById('downSchedule');if(!box)return;
            box.querySelectorAll('input[type=checkbox][data-k]').forEach(cb=>{
                const v=schedChecks[cb.getAttribute('data-k')];
                cb.checked=!!v;
                const lbl=cb.closest('.sched-chk');
                if(lbl){lbl.title=checkMeta(v);lbl.classList.toggle('chk-done',!!v);}
            });
        }
        async function loadSchedChecksServer(){
            try{const r=await fetch(PAGE+'?op=getchecks',{cache:'no-store'});const d=await r.json();if(d&&d.ok)schedChecks=d.checks||{};}catch(e){}
            const box=document.getElementById('downSchedule');
            if(box&&box.querySelector('input[data-k]'))applyChecksToDOM();   // 已建表→只更新勾選(不重繪、不跳動)
            else if(_schedPicked)renderSchedule(_schedPicked);
        }
        let _saveTimer=null;
        function setSaveStatus(text,color,autoHide){
            const el=document.getElementById('saveStatus');
            if(!el)return;
            el.textContent=text||'';
            el.style.color=color||'#555';
            if(_saveTimer){clearTimeout(_saveTimer);_saveTimer=null;}
            if(autoHide)_saveTimer=setTimeout(()=>{el.textContent='';},2500);
        }
        async function saveSchedCheck(k,checked){
            const by=ensureUser();
            setSaveStatus('儲存中…','#b45309');
            try{
                const r=await fetch(PAGE+'?op=savecheck',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({key:k,checked:!!checked,by:by})});
                const d=await r.json().catch(()=>null);
                if(!r.ok||!d||!d.ok){
                    console.error('savecheck failed',r.status,d);
                    setSaveStatus('儲存失敗：'+((d&&d.error)?d.error:('HTTP '+r.status)),'#c00');
                }else{
                    if(checked)schedChecks[k]={by:by,at:(d.at||'')}; else delete schedChecks[k];
                    applyChecksToDOM();
                    setSaveStatus('已儲存 ✓'+(by?('（'+by+'）'):''),'#15803d',true);
                }
            }catch(e){console.error(e);setSaveStatus('儲存失敗：'+e.message,'#c00');}
        }
        function renderSchedule(picked){
            const box=document.getElementById('downSchedule');
            if(!box)return;
            _schedPicked=picked;
            const start=startTuesdayFor(picked);
            const dates=[];for(let i=0;i<7;i++){dates.push(new Date(start.getFullYear(),start.getMonth(),start.getDate()+i));}
            const md=d=>(d.getMonth()+1)+'月'+d.getDate()+'日';
            const esc=v=>String(v==null?'':v).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/"/g,'&quot;');
            const checks=schedChecks;
            const cellHtml=(items,iso,name)=>items.map(t=>{
                const k=name+'|'+iso+'|'+t;const v=checks[k];
                return '<label class="sched-chk'+(v?' chk-done':'')+'" title="'+esc(checkMeta(v))+'"><input type="checkbox" data-k="'+esc(k)+'"'+(v?' checked':'')+'>'+esc(t)+'</label>';
            }).join('');
            let html='';
            SCHEDULE.forEach(g=>{
                html+='<div class="sched-title">'+esc(g.title)+'</div>';
                html+='<div class="sched-scroll"><table class="sched"><thead><tr><th rowspan="2" class="sched-ent">Entity</th>';
                dates.forEach(d=>{html+='<th colspan="2">'+md(d)+'</th>';});
                html+='</tr><tr>';
                dates.forEach(()=>{html+='<th>日測</th><th>夜測</th>';});
                html+='</tr></thead><tbody>';
                g.rows.forEach(r=>{
                    html+='<tr><td class="sched-ent">'+esc(r.name)+'('+esc(r.shift)+')</td>';
                    for(let i=0;i<7;i++){
                        const items=schedCell(r,dates[i],i);
                        const inner=items.length?cellHtml(items,fmtYMDDash(dates[i]),r.name):'';
                        html+='<td>'+(r.shift==='日'?inner:'')+'</td><td>'+(r.shift==='夜'?inner:'')+'</td>';
                    }
                    html+='</tr>';
                });
                html+='</tbody></table></div>';
            });
            box.innerHTML=html;
            iautoApplyBadges();
            if(!box.dataset.bound){
                box.dataset.bound='1';
                box.addEventListener('change',e=>{
                    const cb=e.target;
                    if(!cb||!cb.matches||!cb.matches('input[type=checkbox][data-k]'))return;
                    const k=cb.getAttribute('data-k');
                    if(cb.checked){
                        // 勾選 → 先跳 iAUTO 確認視窗；視窗內「確認送出」才真的記錄勾選（並視選擇送出工作）
                        cb.checked=false;
                        iautoOpenConfirm(k,cb);
                        return;
                    }
                    delete schedChecks[k];
                    saveSchedCheck(k,false);
                });
                box.addEventListener('click',e=>{
                    const b=e.target.closest('.iauto-badge');
                    if(b){e.preventDefault();iautoOpenJob(b.getAttribute('data-job'));}
                });
            }
        }

        // ===== iAUTO 自動執行（作業區勾選 → 確認視窗 → 工作佇列 → 使用者電腦上的背景工具）=====
        // 後端：?op=iautocreate / iautostatus / iautojobs（&all=1 = 所有人）/ iautohealth / iautolog / iautoimage / iautomap / iautocancel；看別人的工作帶 &owner=
        // 工作以「機台|日期|測項」對應回格子，格內顯示狀態徽章；queued/running 會每 5 秒輪詢；分頁在背景時一律不打伺服器。
        let _iautoMap={};            // 對照設定（iauto_map.json）
        let _iautoJobs={};           // 'machine|date|item' -> 該格的 job 清單（加測一個 chamber 一筆，item 形如 'HTSIN130_11#A'；同一 sub 只留最新）
        const iautoBaseItem=it=>String(it||'').replace(/#[^#]*$/,'');
        const iautoSub=it=>{const m=/#([^#]*)$/.exec(String(it||''));return m?m[1]:'';};
        const iautoKeyOf=j=>j.machine+'|'+j.date+'|'+iautoBaseItem(j.item);
        // 同一格依「動作 + chamber」各留最新一筆：延測與加測各自顯示，不互蓋；排序延測在前、再依 chamber
        const iautoSlot=j=>(j.action||'')+'|'+iautoSub(j.item);
        function iautoPutJob(j){const k=iautoKeyOf(j);const list=_iautoJobs[k]||(_iautoJobs[k]=[]);const i=list.findIndex(x=>iautoSlot(x)===iautoSlot(j));if(i<0)list.push(j);else if(String(j.createdUtc)>=String(list[i].createdUtc))list[i]=j;list.sort((a,b)=>(a.action===b.action?0:(a.action==='extend'?-1:1))||iautoSub(a.item).localeCompare(iautoSub(b.item)));}
        const iautoAllJobs=()=>[].concat(...Object.values(_iautoJobs));
        // 徽章是所有人共用的（?op=iautojobs&all=1）：每筆工作帶 ownerName = 送出者；只有自己的工作可以取消 / 中止
        const iautoOwner=j=>String((j&&j.ownerName)||'');
        const iautoMine=j=>!!schedUser&&iautoOwner(j).toUpperCase()===String(schedUser).toUpperCase();
        const iautoOwnerOf=id=>{const j=_iautoJobList.find(x=>x.id===id);return j?iautoOwner(j):'';};
        let _iautoJobList=[];        // 伺服器回的全部工作（含同一格重送過的舊筆），排程工作窗格用
        let _iautoPoll=null;
        // 執行完畢提示：自己送出的工作從 排隊 / 執行中 變成 完成 / 失敗 時，在頁面右下角跳一張小卡片（點卡片看紀錄與截圖）。
        // 完成的 8 秒後自動消失，失敗的留著等手動關；第一次載入只記狀態、不提示（不然一開頁就把舊工作全跳一次）
        let _iautoSeen=null;
        function iautoNotifyDone(){
            const now={};_iautoJobList.forEach(j=>{if(j&&j.id)now[j.id]=j.state;});
            const prev=_iautoSeen;_iautoSeen=now;if(!prev)return;
            _iautoJobList.forEach(j=>{
                if(!j||!j.id||!iautoMine(j))return;
                const was=prev[j.id];if(was!=='queued'&&was!=='running')return;
                if(j.state==='completed'||j.state==='failed')iautoToast(j);
            });
        }
        function iautoToast(j){
            let box=document.getElementById('iautoToasts');
            if(!box){box=document.createElement('div');box.id='iautoToasts';box.className='iauto-toasts';document.body.appendChild(box);}
            const ok=j.state==='completed';
            const sub=String(j.item||'').split('#');
            const t=document.createElement('div');t.className='iauto-toast '+(ok?'ok':'fail');
            const head=document.createElement('div');head.className='iauto-toast-head';
            head.textContent=(j.action==='extend'?'延測':'加測')+(ok?' 完成':' 失敗');
            const x=document.createElement('button');x.type='button';x.className='iauto-toast-x';x.textContent='×';x.title='關閉';
            x.addEventListener('click',e=>{e.stopPropagation();t.remove();});head.appendChild(x);
            const l1=document.createElement('div');l1.textContent=(j.machine||'')+' / '+sub[0]+(sub[1]?('（'+sub[1]+'）'):'')+' / '+(j.date||'');
            t.appendChild(head);t.appendChild(l1);
            const msg=ok?'':iautoT(j.error||j.phase||'');
            if(msg){const l2=document.createElement('div');l2.className='iauto-toast-msg';l2.textContent=msg.length>120?(msg.slice(0,120)+'…'):msg;t.appendChild(l2);}
            t.title='點一下看紀錄與截圖';
            t.addEventListener('click',()=>{try{iautoOpenJob(j.id);}catch(e){}t.remove();});
            box.appendChild(t);
            while(box.children.length>6)box.removeChild(box.firstChild);
            if(ok)setTimeout(()=>t.remove(),8000);
        }
        // ---- 排程工作窗格：時間格式（本地時間）、花費時間 ----
        const iautoFmtT=(s,withDate)=>{if(!s)return '';const d=(s instanceof Date)?s:new Date(s);if(isNaN(d))return '';const p=n=>String(n).padStart(2,'0');const t=p(d.getHours())+':'+p(d.getMinutes())+':'+p(d.getSeconds());const now=new Date();const same=d.getFullYear()===now.getFullYear()&&d.getMonth()===now.getMonth()&&d.getDate()===now.getDate();return (withDate||!same)?(p(d.getMonth()+1)+'/'+p(d.getDate())+' '+t):t;};
        const iautoFmtDur=ms=>{if(ms==null||isNaN(ms)||ms<0)return '';const s=Math.round(ms/1000);if(s<60)return s+' 秒';return Math.floor(s/60)+' 分 '+(s%60)+' 秒';};
        // 開始 = 背景工具第一次標成 running（startedUtc）；完成 = finishedUtc（舊工作沒有就用 updatedUtc）；花費 = 完成 − 開始，執行中則算到現在
        function iautoJobTimes(j){
            const toD=s=>{if(!s)return null;const d=new Date(s);return isNaN(d)?null:d;};
            const c=toD(j.createdUtc),s=toD(j.startedUtc),u=toD(j.updatedUtc);const done=(j.state==='completed'||j.state==='failed');
            const f=done?(toD(j.finishedUtc)||u):null;const now=Date.now();let elapsed=null,wait=null;
            if(j.state==='queued'&&c)wait=now-c;
            if(j.state==='running'&&(s||c))elapsed=now-(s||c);
            if(done&&f&&(s||c))elapsed=f-(s||c);
            return {created:c,started:s,finished:f,elapsed,wait};
        }
        // 取消自己所有排隊中的工作：逐筆呼叫原本的 iautocancel（排隊中 = 立即作廢，不經過背景工具）；執行中的不動
        function iautoMyQueued(){return iautoAllJobs().filter(j=>j.state==='queued'&&iautoMine(j));}
        async function iautoCancelAllQueued(){
            const list=iautoMyQueued();if(!list.length)return;
            if(!confirm('要取消你排隊中的 '+list.length+' 筆工作嗎？\n'+list.map(j=>(j.action==='extend'?'延測':'加測')+' '+j.machine+' / '+j.item+' / '+j.date).join('\n')+'\n\n執行中的那筆不會動；已取消的會標成「已由使用者取消」。'))return;
            const btn=document.getElementById('iautoQueueCancelAll');if(btn)btn.disabled=true;
            let okN=0,fail=[];
            for(const j of list){
                try{const r=await fetch(PAGE+'?op=iautocancel',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({user:schedUser,id:j.id})});const d=await r.json();
                    if(!r.ok||!d.ok)throw new Error((d&&d.error)||('HTTP '+r.status));okN++;}
                catch(e){fail.push(j.machine+' / '+j.item+' / '+j.date+'：'+e.message);}
            }
            if(btn)btn.disabled=false;
            await iautoLoadJobs();
            if(fail.length)alert('已取消 '+okN+' 筆，'+fail.length+' 筆失敗：\n'+fail.join('\n'));
        }
        function iautoRenderQueue(){
            const cab=document.getElementById('iautoQueueCancelAll');if(cab){const nq=iautoMyQueued().length;cab.hidden=nq===0;cab.textContent='取消我所有排隊中的工作（'+nq+'）';}
            const box=document.getElementById('iautoQueue');if(!box)return;
            const sel=document.getElementById('iautoQueueRange');const range=parseInt((sel&&sel.value)||'0',10);
            const t0=new Date();t0.setHours(0,0,0,0);const since=range?(Date.now()-range*86400000):t0.getTime();
            const who=document.getElementById('iautoQueueWho');const mineOnly=!!(who&&who.value==='mine');
            try{localStorage.setItem('npwIautoQueueWho',mineOnly?'mine':'all');}catch(e){}
            const all=mineOnly?_iautoJobList.filter(iautoMine):_iautoJobList;
            const rows=all.filter(j=>{if(j.state==='queued'||j.state==='running')return true;const t=iautoJobTimes(j);const f=t.finished||t.created;return !!f&&f.getTime()>=since;});
            const ord={running:0,queued:1,completed:2,failed:2};
            rows.sort((a,b)=>{const d=(ord[a.state]==null?3:ord[a.state])-(ord[b.state]==null?3:ord[b.state]);if(d)return d;
                if(a.state==='queued')return String(a.createdUtc).localeCompare(String(b.createdUtc));   // 排隊的照送出順序
                return String(b.finishedUtc||b.updatedUtc).localeCompare(String(a.finishedUtc||a.updatedUtc));});   // 完成的最新在前
            const n={running:0,queued:0,completed:0,failed:0};all.forEach(j=>{if(n[j.state]!=null)n[j.state]++;});
            const sum=document.getElementById('iautoQueueSum');if(sum)sum.textContent='執行中 '+n.running+'・排隊 '+n.queued+'・顯示 '+rows.length+' 筆';
            if(!rows.length){box.innerHTML='<div class="hint">（沒有排程工作）</div>';return;}
            const esc=v=>String(v==null?'':v).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/"/g,'&quot;');
            const lab={queued:'排隊',running:'執行中',completed:'完成',failed:'失敗'};
            let h='<table class="queue"><tr><th>#</th><th>狀態</th><th>送出者</th><th>動作</th><th>機台</th><th>測項</th><th>排程日</th><th>進度</th><th>送出</th><th>開始</th><th>完成</th><th>花費</th></tr>';
            rows.forEach((j,i)=>{
                const t=iautoJobTimes(j);const sub=iautoSub(j.item);const act=(j.action==='extend'?'延測':'加測')+(sub?('('+sub+')'):'');
                let prog=iautoT(j.phase);if(j.state==='failed'&&j.error)prog+=(prog?'：':'')+iautoT(j.error);if(prog.length>110)prog=prog.slice(0,110)+'…';
                // 背景工具自動重排過：排隊中顯示幾秒後再做；執行中 / 已結束標示第幾次重試
                const rc=parseInt(j.retryCount||'0',10)||0;
                if(rc>0){if(j.state==='queued'&&j.notBeforeUtc){const nb=new Date(j.notBeforeUtc);const left=isNaN(nb)?0:Math.ceil((nb.getTime()-Date.now())/1000);prog=(left>0?('約 '+left+' 秒後自動重試（第 '+rc+' 次）'):('等待背景工具重試（第 '+rc+' 次）'))+(prog?('　'+prog):'');}
                    else prog='〔第 '+rc+' 次自動重試〕'+prog;}
                const spent=(j.state==='queued')?(t.wait!=null?('等待 '+iautoFmtDur(t.wait)):''):iautoFmtDur(t.elapsed);
                h+='<tr class="'+esc(j.state)+'" data-job="'+esc(j.id)+'"><td>'+(i+1)+'</td><td><span class="iauto-badge '+esc(j.state)+'">'+esc(lab[j.state]||j.state)+'</span></td><td>'+esc(iautoOwner(j))+(iautoMine(j)?' <span class="hint">（你）</span>':'')+'</td><td>'+esc(act)+'</td><td>'+esc(j.machine)+'</td><td>'+esc(iautoBaseItem(j.item))+'</td><td>'+esc(j.date)+'</td><td class="prog" title="'+esc((j.phase||'')+(j.error?('\n'+j.error):''))+'">'+esc(prog)+'</td><td>'+iautoFmtT(j.createdUtc)+'</td><td>'+iautoFmtT(j.startedUtc)+'</td><td>'+(t.finished?iautoFmtT(t.finished):'')+'</td><td class="dur">'+spent+'</td></tr>';
            });
            box.innerHTML=h+'</table>';
        }
        // 「所有背景工具」總覽：?op=iautoworkers 讀每個使用者的 heartbeat.xml（在線 / 電腦 / 版本 / 目前工作 / 排隊數）
        let _iautoWorkersTimer=null;
        async function iautoLoadWorkers(){
            const box=document.getElementById('iautoWorkers'),sum=document.getElementById('iautoWorkersSum');if(!box)return;
            try{
                const r=await fetch(PAGE+'?op=iautoworkers',{cache:'no-store'});const d=await r.json();
                if(!r.ok||!d.ok)throw new Error((d&&d.error)||('HTTP '+r.status));
                const ws=d.workers||[];const latest=String(d.latestToolVersion||'');
                ws.sort((a,b)=>((b.online?1:0)-(a.online?1:0))||String(a.userName||'').localeCompare(String(b.userName||'')));
                const on=ws.filter(w=>w.online).length;if(sum)sum.textContent=ws.length?('在線 '+on+' / '+ws.length):'';
                if(!ws.length){box.innerHTML='<div class="hint">（還沒有任何背景工具啟動過）</div>';return;}
                const esc=v=>String(v==null?'':v).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/"/g,'&quot;');
                const st={idle:'待命',busy:'執行中',stopped:'已停止'};
                let h='<table class="queue"><tr><th>使用者</th><th>電腦</th><th>版本</th><th>狀態</th><th>心跳</th><th>目前工作</th><th>排隊</th><th>工具啟動</th></tr>';
                ws.forEach(w=>{
                    const age=(w.ageSeconds!=null&&w.ageSeconds>=0)?Math.round(w.ageSeconds):null;
                    const me=!!schedUser&&String(w.userName||'').toUpperCase()===String(schedUser).toUpperCase();
                    let since='';if(w.jobSinceUtc){const t=new Date(w.jobSinceUtc);if(!isNaN(t))since=iautoFmtDur(Date.now()-t.getTime())||'';}
                    const hung=!!w.online&&String(w.iautoHung)==='true';   // 背景工具在線，但它看到 iAUTO 視窗沒有回應
                    const stateTxt=w.online?(st[w.state]||w.state||''):('離線'+(w.state==='stopped'?'（已停止）':'（心跳逾時）'));
                    const hb=age==null?'—':(age<90?(age+' 秒前'):(iautoFmtT(w.updatedUtc)||''));
                    const job=(w.online&&w.state==='busy'&&w.jobDesc)?(w.jobDesc+(since?('　已 '+since):'')):'';
                    h+='<tr class="'+(w.online?(hung?'hung':(w.state==='busy'?'running':'')):'offline')+'"><td>'+esc(w.userName)+(me?' <span class="hint">（你）</span>':'')+'</td><td>'+esc(w.machine)+'</td><td>'+esc(w.toolVersion)+((latest&&w.toolVersion&&iautoVerCmp(w.toolVersion,latest)<0)?' <span class="iauto-old" title="網站上的背景工具是 '+esc(latest)+'，請重新下載換新版">舊版</span>':'')+'</td>'
                      +'<td><span class="iauto-dot'+(w.online?' on':'')+(hung?' hung':'')+'"></span>'+esc(stateTxt)+(hung?'<span class="iauto-hung" title="背景工具偵測到 iAUTO 視窗沒有回應（工作管理員會顯示「沒有回應」）。請到那台電腦確認 iAUTO，必要時重開">，iAUTO 沒有回應</span>':'')+'</td><td class="dur">'+esc(hb)+'</td><td class="prog">'+esc(job)+'</td><td class="dur">'+esc(w.pending==null||w.pending<0?'':w.pending)+'</td><td>'+(iautoFmtT(w.startedUtc)||'')+'</td></tr>';
                });
                box.innerHTML=h+'</table>';
            }catch(e){box.innerHTML='<span class="err">讀取失敗：'+e.message+'</span>';}
        }
        function iautoWorkersAuto(){
            const det=document.getElementById('iautoWorkersBox');if(!det)return;
            if(det.open){iautoLoadWorkers();if(!_iautoWorkersTimer)_iautoWorkersTimer=setInterval(()=>{if(!document.hidden)iautoLoadWorkers();},15000);}
            else if(_iautoWorkersTimer){clearInterval(_iautoWorkersTimer);_iautoWorkersTimer=null;}
        }
        // 內建預設（延測固定值）：儲存的對照設定只需要寫例外，沒寫的 key 一律用這裡的
        const IAUTO_BUILTIN={
            defaults:{AREA:'TF1',PURPOSE:'DOWN MONITOR',NC_TYPE_EXTEND:'一次性延遲測機',NC_TYPE_ADHOC:'一次性測機',ADHOC_TYPE:'UD_MONITOR',
                LIFE_START_OFFSET_DAY:-1,LIFE_END_OFFSET_DAY:1,LIFE_START_OFFSET_NIGHT:-1,LIFE_END_OFFSET_NIGHT:1,               // 延測 Life Time：排程日-1 ~ 排程日+1
                ADHOC_LIFE_START_OFFSET_DAY:-1,ADHOC_LIFE_END_OFFSET_DAY:0,ADHOC_LIFE_START_OFFSET_NIGHT:-1,ADHOC_LIFE_END_OFFSET_NIGHT:0,   // 加測 Life Time 預設 排程日-1 ~ 排程日（一次性測機只能一天）。背景工具會依延測查到的測項排程時刻自動改成 排程日-1 或 排程日 起，這裡只是沒資料時的起點
                ADHOC_RETRY_LIFE_START_OFFSET_DAY:0,ADHOC_RETRY_LIFE_END_OFFSET_DAY:1,   // （保留給舊版背景工具）被拒「超過NC單有效時間」時換成 排程日 ~ 排程日+1；新版工具自己換另一天
                CHAMBERS:'A,B,C',   // MONITOR NAME 規則裡的 {CH} 會展開成這些 chamber（確認視窗可臨時取消勾選）
                COMMENT:'Down monitor',SAME_AS_NEXTRUN:'Y',   // 加測第二頁：COMMENT 固定、按「起始時間與NextRunTime相同」
                MONITOR_GRACE_PERIOD:'120',                    // 加測第二頁 APPLY 後：Monitor Grace Period (mins) 一律 120（iAUTO 帶出的 300 不在清單裡會被擋）
                NEW_MONITOR_SUFFIX:'{MMDD}',                    // 加測 NEW MONITOR NAME：在測項名稱後插入的文字（{MMDD} = 排程日期月日、{DD} = 日、{CH} = 該 chamber）；空字串 = 不改
                NEW_MONITOR_SUFFIX_NOCH:'{MMDD}'},              // 沒有 chamber 的測項（XFER）：同上。預設名稱「測項_NPWNC工號」會和延測的 NC 撞名、同測項備兩天以上也會撞（「已有Duplicate存在」），所以放日期讓每天不同
            // 每個測項：MONITOR_NAME 規則（% 任意、{CH} = chamber）、CHAMBERS（可勾選的 chamber，預設 defaults.CHAMBERS）、
            // CHILD_EQPID '-' = 第二頁不填 CHILD EQPID（FSPA / DAILY_PA 的 iAUTO 不能選）
            typeItems:{
                'NISACVD|HTSIN130_11':{MONITOR_NAME:'%_DAILY_{CH}_PA_130'},
                'NISACVD|PEOX50A':{MONITOR_NAME:'%_DAILY_{CH}_PA_PEOX'},
                'NISACVD|XFER':{MONITOR_NAME:'%_DAILY_XFER-PORT%'},
                'NISACVD|Weekly PA':{MONITOR_NAME:'%_Weekly_{CH}_PA'},
                'NISACVD|FSPA':{MONITOR_NAME:'%_DAILY_FSPUMP_{CH}_PA',CHAMBERS:'AC,BC',CHILD_EQPID:'-'},      // NISACVD-B04_DAILY_FSPUMP_AC_PA / _FSPUMP_BC_PA
                // DAILY_PA：網頁照樣勾 A/B/C；A、B 包在 DAILY_AB_PA（只勾其中一個時，工具在第二頁把另一個 chamber 的列 DEL 掉），C 是 DAILY_C_PA
                'NISACVD|DAILY_PA':{MONITOR_NAME:'%_DAILY_{GRP}_PA',CHAMBERS:'A,B,C',GROUPS:'AB,C',CHILD_EQPID:'-'},
                // SACVD（2026-12-15 依 iAUTO 查詢結果）：5.5K = SACVD-B04_DAILY_NOSCRB_PA_A / _B / _C
                'SACVD|5.5K':{MONITOR_NAME:'%_DAILY_NOSCRB_PA_{CH}'},
                // SACVD 的 XFER 只有一個測項、沒有 PORT（ISBYEQP=T）：SA_HARP 的 SACVD-B04_DAILY_XFER、SA_SA 的 SACVD-B02_DAILY_XFER 都是這個樣式
                'SACVD|XFER':{MONITOR_NAME:'%_DAILY_XFER'},
                // SA_SA 的 2K：SACVD-B02_NOSCRB_USG2K_PA_A / _B / _C；排程表的「CHC 2K」= 只有 chamber C 的 2K
                'SACVD|2K':{MONITOR_NAME:'%_NOSCRB_USG2K_PA_{CH}'},
                'SACVD|CHC 2K':{MONITOR_NAME:'%_NOSCRB_USG2K_PA_{CH}',CHAMBERS:'C'},
                // SA_SA 的 USG50：SACVD-B12_DAILY2_USG50_PA_TX_A / _B / _C，一個測項包 PARTICLE + THICKNESS 兩個 MONITOR ITEM：
                // 延測 ADD 後要雙擊該列開細項頁把 PARTICLE 的 REMOVE 打勾再 CONFIRM（EXTEND_REMOVE_ITEMS）；加測第二頁 APPLY 後把 THICKNESS DEL 掉（ADHOC_DEL_ITEMS）
                'SACVD|USG50':{MONITOR_NAME:'%_DAILY2_USG50_PA_TX_{CH}',EXTEND_REMOVE_ITEMS:'PARTICLE',ADHOC_DEL_ITEMS:'THICKNESS'},
                // SMT（SACVD-B05/B07）的 D2_PA / D4_PA：SACVD-B07_D2_PA_A / _D4_PA_A（B07 查到只有 chamber A，見下方 machineItems）
                'SACVD|D2_PA':{MONITOR_NAME:'%_D2_PA_{CH}'},
                'SACVD|D4_PA':{MONITOR_NAME:'%_D4_PA_{CH}'},
                // SMT SACVD-B03 的 DAILY2 / DAILY4 PA：chamber 字母在中間（SACVD-B03_A_DAILY2_PA / _C_DAILY4_PA …）；DAILY2 只有 A，DAILY4 有 A、B、C
                'SACVD|DAILY2_PA':{MONITOR_NAME:'%_{CH}_DAILY2_PA',CHAMBERS:'A'},
                'SACVD|DAILY4_PA':{MONITOR_NAME:'%_{CH}_DAILY4_PA',CHAMBERS:'A,B,C'}
            },
            // 個別機台例外（機台|測項，優先於 typeItems）：
            // NISACVD-B01 的週 PA 只有一個測項 NISACVD-B01_Weekly_PA_ABC 包三個 chamber → 跟 DAILY_PA 一樣用 {GRP}，只勾部分 chamber 時第二頁把其他列 DEL 掉
            machineItems:{
                'NISACVD-B01|Weekly PA':{MONITOR_NAME:'%_Weekly_PA_{GRP}',CHAMBERS:'A,B,C',GROUPS:'ABC',CHILD_EQPID:'-'},
                // NISACVD-B01 的 130 / PEOX 也是一個測項包三個 chamber（2026-12-15 iAUTO 查詢：NISACVD-B01_DAILY_ABC_PA_130 / _DAILY_ABC_PA_PEOX），同上用 {GRP}
                'NISACVD-B01|HTSIN130_11':{MONITOR_NAME:'%_DAILY_{GRP}_PA_130',CHAMBERS:'A,B,C',GROUPS:'ABC',CHILD_EQPID:'-'},
                'NISACVD-B01|PEOX50A':{MONITOR_NAME:'%_DAILY_{GRP}_PA_PEOX',CHAMBERS:'A,B,C',GROUPS:'ABC',CHILD_EQPID:'-'},
                // SACVD-B07 的 D2 / D4 PA 只有 chamber A（2026-12-15 iAUTO 查詢只有 SACVD-B07_D2_PA_A / _D4_PA_A）
                'SACVD-B07|D2_PA':{CHAMBERS:'A'},
                'SACVD-B07|D4_PA':{CHAMBERS:'A'},
                // SACVD-B11 的 XFER 是 DAILY3（2026-12-18 iAUTO 畫面：SACVD-B11_DAILY3_XFER），其他 SACVD 是 _DAILY_XFER
                'SACVD-B11|XFER':{MONITOR_NAME:'%_DAILY3_XFER'}
            }
        };
        // NISA_SIN4D4C（B02/B04/B05/B09/B10/B11）的週 PA 和 FSPA 一樣是 AC / BC 兩個測項：NISACVD-B04_WEEKLY_4DC_AC_PA / _BC_PA
        ['B02','B04','B05','B09','B10','B11'].forEach(b=>{IAUTO_BUILTIN.machineItems['NISACVD-'+b+'|Weekly PA']={MONITOR_NAME:'%_WEEKLY_4DC_{CH}_PA',CHAMBERS:'AC,BC',CHILD_EQPID:'-'};});
        // 規則展開。{CH} = 單一 chamber（A/B/C 各一條）；{GRP} = 腔體組合（GROUPS 例如 'AB,C'：A、B 包在 DAILY_AB_PA，C 在 DAILY_C_PA）
        // 回傳陣列，每項 = 一條規則（延測）或一張 NC（加測）：{name, ch, keep, sel}
        //   name = 規則 / 全名（machine 有給時開頭的 % 換成機台）；ch = chamber 或組合；sel = 勾到的字母；
        //   keep = 組合裡只勾部分 chamber 時要留下的字母（工具在第二頁 NPW MONITOR ITEM INFO 把其他 chamber 的列 DEL 掉），空 = 全留
        function iautoPlan(rule,chs,groups,machine){
            rule=String(rule||'');chs=chs||[];
            const full=t=>machine?t.replace(/^%/,machine):t;
            if(rule.indexOf('{GRP}')>=0){
                const out=[];(groups||[]).forEach(gp=>{
                    // 勾的可以是單一 chamber（A）或整個組合（AB，延測用）；整個組合 = 全留
                    const letters=[];chs.forEach(c=>{if(c===gp){gp.split('').forEach(l=>{if(letters.indexOf(l)<0)letters.push(l);});}else if(c.length===1&&gp.indexOf(c)>=0&&letters.indexOf(c)<0)letters.push(c);});
                    if(!letters.length)return;const sel=gp.split('').filter(l=>letters.indexOf(l)>=0).join('');
                    out.push({name:full(rule.split('{GRP}').join(gp)),ch:gp,keep:(sel===gp)?'':sel,sel});});
                return out;
            }
            if(rule.indexOf('{CH}')>=0)return chs.map(c=>({name:full(rule.split('{CH}').join(c)),ch:c,keep:'',sel:c}));
            return [{name:full(rule),ch:'',keep:'',sel:''}];
        }
        const iautoHasCh=rule=>/\{CH\}|\{GRP\}/.test(String(rule||''));
        const iautoGroups=g=>String(g('GROUPS')||'').split(',').map(x=>x.trim()).filter(Boolean);
        // NEW MONITOR NAME 尾巴規則展開：{CH} = chamber、{MMDD} / {DD} = 排程日期（yyyy-MM-dd）
        function iautoSfx(rule,ch,date){const d=String(date||'');const mmdd=d.length>=10?(d.slice(5,7)+d.slice(8,10)):'',dd=d.length>=10?d.slice(8,10):'';
            return String(rule||'').split('{CH}').join(ch||'').split('{MMDD}').join(mmdd).split('{DD}').join(dd);}
        const IAUTO_EXAMPLE={
            defaults:{AREA:'TF1',EQPTYPE:'',PURPOSE:'DOWN MONITOR',ISBYEQP:'N',ADHOC_TYPE:'UD_MONITOR',OPERATION_MODE:'',COMMENT:'Down monitor',SCH_STARTTIME:'',
                CHILD_EQPID:'',CHECK_EQP_STATUS:'',MONITOR_GRACE_PERIOD:'120',SCH_MODIFY:'',SCH_TYPE:'',SCH_INTERVAL:'',SCH_SUBITEM:'',SAME_AS_NEXTRUN:'Y',NEW_MONITOR_NAME:'',
                NC_TYPE_EXTEND:'一次性延遲測機',NC_TYPE_ADHOC:'一次性測機',
                LIFE_START_OFFSET_DAY:-1,LIFE_END_OFFSET_DAY:1,LIFE_START_OFFSET_NIGHT:-1,LIFE_END_OFFSET_NIGHT:1,
                ADHOC_LIFE_START_OFFSET_DAY:-1,ADHOC_LIFE_END_OFFSET_DAY:0,ADHOC_LIFE_START_OFFSET_NIGHT:-1,ADHOC_LIFE_END_OFFSET_NIGHT:0,CHAMBERS:'A,B,C',
                NEW_MONITOR_SUFFIX:'{MMDD}',NEW_MONITOR_SUFFIX_NOCH:'{MMDD}'},
            machines:{'SACVD-B10':{AREA:'',EQPTYPE:'SACVD',EQPID:'SACVD-B10',SUBEQPID:''},'NISACVD-B01':{AREA:'',EQPTYPE:'NISACVD',EQPID:'NISACVD-B01',SUBEQPID:''}},
            items:{'XFER':{MONITOR_NAME:''},'5.5K':{MONITOR_NAME:''},'DAILY_PA':{MONITOR_NAME:''}},
            typeItems:{
                'NISACVD|HTSIN130_11':{MONITOR_NAME:'%_DAILY_{CH}_PA_130'},
                'NISACVD|PEOX50A':{MONITOR_NAME:'%_DAILY_{CH}_PA_PEOX'},
                'NISACVD|XFER':{MONITOR_NAME:'*_DAILY_XFER-PORT*'},
                'NISACVD|Weekly PA':{MONITOR_NAME:'%_Weekly_{CH}_PA'},
                'NISACVD|FSPA':{MONITOR_NAME:'%_DAILY_FSPUMP_{CH}_PA',CHAMBERS:'AC,BC',CHILD_EQPID:'-'},
                'NISACVD|DAILY_PA':{MONITOR_NAME:'%_DAILY_{GRP}_PA',CHAMBERS:'A,B,C',GROUPS:'AB,C',CHILD_EQPID:'-'},
                'SACVD|5.5K':{MONITOR_NAME:'%_DAILY_NOSCRB_PA_{CH}'},
                'SACVD|XFER':{MONITOR_NAME:'%_DAILY_XFER'},
                'SACVD|2K':{MONITOR_NAME:'%_NOSCRB_USG2K_PA_{CH}'},
                'SACVD|CHC 2K':{MONITOR_NAME:'%_NOSCRB_USG2K_PA_{CH}',CHAMBERS:'C'},
                'SACVD|USG50':{MONITOR_NAME:'%_DAILY2_USG50_PA_TX_{CH}',EXTEND_REMOVE_ITEMS:'PARTICLE',ADHOC_DEL_ITEMS:'THICKNESS'},
                'SACVD|D2_PA':{MONITOR_NAME:'%_D2_PA_{CH}'},
                'SACVD|D4_PA':{MONITOR_NAME:'%_D4_PA_{CH}'},
                'SACVD|DAILY2_PA':{MONITOR_NAME:'%_{CH}_DAILY2_PA',CHAMBERS:'A'},
                'SACVD|DAILY4_PA':{MONITOR_NAME:'%_{CH}_DAILY4_PA',CHAMBERS:'A,B,C'}
            },
            machineItems:{'SACVD-B10|5.5K':{MONITOR_NAME:''},'SACVD-B07|D2_PA':{CHAMBERS:'A'}}
        };
        function iautoUserName(){return ensureUser();}
        function iautoSetUserLabel(){const el=document.getElementById('iautoUser');if(el)el.textContent=schedUser||'（未設定）';}
        async function iautoLoadMap(){
            try{const r=await fetch(PAGE+'?op=iautomap',{cache:'no-store'});const d=await r.json();if(d&&d.ok)_iautoMap=d.map||{};}catch(e){_iautoMap={};}
            const ta=document.getElementById('iautoMapText');if(ta&&!ta.value)ta.value=Object.keys(_iautoMap).length?JSON.stringify(_iautoMap,null,2):'';
        }
        async function iautoSaveMap(){
            const ta=document.getElementById('iautoMapText'),st=document.getElementById('iautoMapStatus');
            let parsed;try{parsed=JSON.parse(ta.value||'{}');}catch(e){st.textContent='JSON 格式錯誤：'+e.message;st.style.color='#c00';return;}
            try{const r=await fetch(PAGE+'?op=iautomap',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(parsed,null,2)});const d=await r.json();
                if(!r.ok||!d.ok)throw new Error((d&&d.error)||('HTTP '+r.status));_iautoMap=parsed;st.textContent='已儲存';st.style.color='#15803d';}
            catch(e){st.textContent='儲存失敗：'+e.message;st.style.color='#c00';}
        }
        function iautoLookup(machine,item,action){
            const m=_iautoMap||{},b=IAUTO_BUILTIN,eqpType=String(machine||'').split('-')[0];
            const pick=(sec,key)=>Object.assign({},(b[sec]||{})[key]||{},(m[sec]||{})[key]||{});   // 儲存的設定覆蓋內建
            const d=Object.assign({},b.defaults,m.defaults||{}),mach=pick('machines',machine),it=pick('items',item),ti=pick('typeItems',eqpType+'|'+item),mi=pick('machineItems',machine+'|'+item);
            const has=(o,k)=>o[k]!=null&&o[k]!=='';
            // 機台相關的自動值：EQPTYPE = 機台名稱 - 前的字、EQPID = 機台
            const auto={EQPTYPE:eqpType,EQPID:machine};
            const g=k=>has(mi,k)?mi[k]:has(ti,k)?ti[k]:has(it,k)?it[k]:has(mach,k)?mach[k]:has(d,k)?d[k]:(auto[k]||'');
            return {g, defaults:d};
        }
        // 兩種表單的欄位定義（名稱與 iAUTO 畫面一致，工具用這些 name 對應控制項）
        const IAUTO_FORMS={
            extend:{ title:'延測（NPW Customization 延測）', head:['AREA','EQPTYPE'], ncTypes:['一次性延遲測機','時間性延遲測機','多次性延遲測機'],
                     actTitle:'Query NPW Monitor（EQPID 填機台 → QUERY → 選 MONITOR NAME 相符的列 → ADD）；MONITOR NAME 空白時只有一列才會自動選',
                     act:['EQPID','MONITOR_NAME'] },
            adhoc:{ title:'加測備控片（NPW Customization 加測）', head:['ADHOC_TYPE','AREA','EQPTYPE','OPERATION_MODE'], ncTypes:['一次性測機','多次性測機'],
                    actTitle:'ADD ACTION 第二頁（ADD → EQPID / MONITOR NAME → APPLY → ScheduleTask → CONFIRM；空白欄位會略過不填）', actLayout:'form',
                    act:['EQPID','CHILD_EQPID','MONITOR_NAME','CHECK_EQP_STATUS','MONITOR_GRACE_PERIOD','SCH_MODIFY','SCH_TYPE','SCH_INTERVAL','SCH_SUBITEM','SCH_STARTDATE','SCH_STARTTIME','SAME_AS_NEXTRUN','NEW_MONITOR_NAME','COMMENT'] }
        };
        let _iautoCtx=null;   // {k, cb, machine, item, date}
        // XFER（每個 load port 一個測項，…_XFER-PORTn）：確認視窗顯示 EQ 機況的 port 狀態（?op=iautoportstatus，與 EQ_status 看板同一份資料）。
        // 控片只能上非 DOWN 的 port：背景工具建加測 NC 時依當時機況決定，延測選到的 port 是 DOWN 就改用 FREE 的 port
        async function iautoShowPortStatus(machine,item){
            let box=document.getElementById('iautoPortStatus');
            if(!box){box=document.createElement('div');box.id='iautoPortStatus';box.className='row hint';document.getElementById('iautoInfo').parentNode.insertAdjacentElement('afterend',box);}
            box.textContent='';box.hidden=true;
            const {g}=iautoLookup(machine,item,'adhoc');
            if(!/_XFER-PORT/i.test(String(g('MONITOR_NAME')||'')))return;
            box.hidden=false;box.textContent='Port 機況（EQ status）：讀取中…';
            try{const r=await fetch(PAGE+'?op=iautoportstatus&tool='+encodeURIComponent(machine),{cache:'no-store'});const d=await r.json();
                if(!r.ok||!d.ok)throw new Error((d&&d.error)||('HTTP '+r.status));
                if(!_iautoCtx||_iautoCtx.machine!==machine)return;
                const ps=d.ports||[];
                if(!ps.length){box.textContent='Port 機況（EQ status）：沒有 '+machine+' 的 port 資料，加測會照延測選到的 port。';return;}
                const col=s=>s==='DOWN'?'#dc2626':(s==='FREE'?'#15803d':'#1976d2');
                box.innerHTML='Port 機況（EQ status）：'+ps.map(p=>'<b style="color:'+col(p.state)+';margin-right:8px;">PORT'+p.port+' '+(p.state||'—')+'</b>').join('')
                    +'<span class="hint">　加測只會上非 DOWN 的 port：延測選到的 port 若 DOWN，背景工具建單時改用 FREE 的 port（沒有 FREE 就用其他非 DOWN 的；全部 DOWN 會失敗）。</span>';
            }catch(e){box.textContent='Port 機況（EQ status）：讀取失敗（'+e.message+'）；背景工具建單時會再讀一次，讀不到會先重排再失敗。';}
        }
        function iautoOpenConfirm(k,cb){
            const parts=k.split('|');const machine=parts[0],date=parts[1],item=parts.slice(2).join('|');
            let shift='日';SCHEDULE.forEach(g=>g.rows.forEach(r=>{if(r.name===machine&&r.shift)shift=r.shift;}));
            _iautoCtx={k,cb,machine,item,date,shift};_iautoShowFields=false;
            document.getElementById('iautoInfo').textContent='機台 '+machine+'（'+shift+'）　測項 '+item+'　日期 '+date+'　（使用者：'+(schedUser||'未設定')+'）';
            document.getElementById('iautoErr').textContent='';
            iautoShowPortStatus(machine,item);
            const act=document.querySelector('input[name=iautoAct][value=extend]');act.checked=true;
            iautoFillForm();
            const m=document.getElementById('iautoModal');m.hidden=false;
            iautoRefreshWorkerHint();
        }
        // 某個動作（extend / adhoc）不經過畫面輸入框時的預設表單值（延測+加測一起送時用；邏輯與 iautoFillForm 相同）
        function iautoFormDefaults(action){
            const ctx=_iautoCtx;const F=IAUTO_FORMS[action];const {g,defaults}=iautoLookup(ctx.machine,ctx.item,action);
            const sfx=(ctx.shift==='夜')?'_NIGHT':'_DAY';const num=(v,dflt)=>(v==null||v==='')?dflt:Number(v);
            const pre=(action==='adhoc')?'ADHOC_':'';
            const so=num(defaults[pre+'LIFE_START_OFFSET'+sfx],(action==='adhoc')?0:-1),eo=num(defaults[pre+'LIFE_END_OFFSET'+sfx],1);
            const d0=new Date(ctx.date+'T00:00:00');const ds=new Date(d0);ds.setDate(d0.getDate()+so);const de=new Date(d0);de.setDate(d0.getDate()+eo);
            const fields={START_DATE:fmtYMDDash(ds),END_DATE:fmtYMDDash(de),NC_TYPE:g(action==='extend'?'NC_TYPE_EXTEND':'NC_TYPE_ADHOC')||F.ncTypes[0],PURPOSE:g('PURPOSE')||''};
            F.head.forEach(h=>{fields[h]=String(g(h)||'').trim();});
            const act={};F.act.forEach(h=>{let v=g(h);if(h==='EQPID'&&!v)v=ctx.machine;if(h==='MONITOR_NAME'&&!v)v=ctx.item;act[h]=String(v||'').trim();});
            return {fields,act,g,F};
        }
        function iautoFillForm(){
            if(!_iautoCtx)return;
            const action=(document.querySelector('input[name=iautoAct]:checked')||{}).value||'extend';
            const common=document.getElementById('iautoCommon'),fieldsBox=document.getElementById('iautoFields');
            if(action==='none'){common.style.display='none';fieldsBox.innerHTML='<div class="hint">只在作業區記錄「已完成」，不會送到 iAUTO。</div>';return;}
            if(action==='both'){
                // 延測 + 加測：兩張表單都用預設值（要改欄位請分開送），只讓使用者勾 chamber；工作排隊依序執行
                common.style.display='none';
                const esc=v=>String(v==null?'':v).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/"/g,'&quot;');
                const E=iautoFormDefaults('extend'),A=iautoFormDefaults('adhoc');
                const monRule=E.act.MONITOR_NAME;const groups=iautoGroups(E.g);
                const chAll=String(E.g('CHAMBERS')||'A,B,C').split(',').map(x=>x.trim()).filter(Boolean);
                if(!_iautoCtx.chambers||_iautoCtx.chambersFor!=='both'){_iautoCtx.chambers=chAll.slice();_iautoCtx.chambersFor='both';}
                const hasCh=iautoHasCh(monRule);
                fieldsBox.innerHTML=(hasCh?('<div id="iautoChambers" style="margin-top:6px;"><span class="hint">Chamber</span> '+chAll.map(c=>'<label style="margin-right:10px;cursor:pointer;"><input type="checkbox" data-ch="'+esc(c)+'"'+(_iautoCtx.chambers.indexOf(c)>=0?' checked':'')+'> '+esc(c.length===1?('CH'+c):c)+'</label>').join('')+'</div>'):'')
                    +'<div id="iautoBothSummary" style="margin-top:6px;line-height:1.7;"></div>';
                const upd=()=>{
                    if(hasCh)_iautoCtx.chambers=Array.from(fieldsBox.querySelectorAll('#iautoChambers input[data-ch]:checked')).map(i=>i.getAttribute('data-ch'));
                    const chs=_iautoCtx.chambers||[];
                    const exRule=hasCh?(iautoPlan(monRule,chs,groups,null).map(x=>x.name).join(';')||'（沒有勾選 chamber）'):(monRule||'（未設定：只有一列時自動選）');
                    let adNames;
                    if(hasCh){adNames=iautoPlan(A.act.MONITOR_NAME,chs,groups,_iautoCtx.machine).map(x=>x.name+(x.keep?('（只留 '+x.keep.split('').join('/')+'）'):'')).join(' / ')||'（沒有勾選 chamber）';}
                    else{const full=String(A.act.MONITOR_NAME||'').replace(/^%/,_iautoCtx.machine);const sfxN=iautoSfx(A.g('NEW_MONITOR_SUFFIX_NOCH'),'',_iautoCtx.date);adNames=(/[%*]/.test(full)?(full+'（PORT 依延測實際選到的項目；DOWN 的 port 改用 FREE 的）'):full)+(sfxN?('、NEW MONITOR NAME 測項後加 '+sfxN):'');}
                    const line=(t,arr)=>'<div><b>'+esc(t)+'</b>　'+arr.map(p=>'<span style="display:inline-block;margin-right:14px;"><span class="hint">'+esc(p[0])+'</span> <b>'+esc(p[1])+'</b></span>').join('')+'</div>';
                    document.getElementById('iautoBothSummary').innerHTML=
                        line('① 延測',[['Life Time',E.fields.START_DATE+' ~ '+E.fields.END_DATE],['NC Type',E.fields.NC_TYPE],['MONITOR NAME 規則',exRule]])
                        +line('② 加測',[['Life Time',A.fields.START_DATE+' ~ '+A.fields.END_DATE],['NC Type',A.fields.NC_TYPE],['每張 NC',adNames]])
                        +'<div class="hint">兩者都用公版欄位（PURPOSE '+esc(E.fields.PURPOSE)+'）；工作會排隊，先做延測，做完才做加測。要改欄位請分開送。</div>';
                };
                fieldsBox.querySelectorAll('#iautoChambers input[data-ch]').forEach(i=>i.addEventListener('change',upd));upd();
                return;
            }
            common.style.display='';
            const F=IAUTO_FORMS[action];const {g,defaults}=iautoLookup(_iautoCtx.machine,_iautoCtx.item,action);
            // Life Time：延測 = 排程日-1 ~ 排程日+1（12/15 → 12/14~12/16）；加測只能一天，預設 排程日-1 ~ 排程日，背景工具再依測項排程時刻決定起日
            const sfx=(_iautoCtx.shift==='夜')?'_NIGHT':'_DAY';const num=(v,dflt)=>(v==null||v==='')?dflt:Number(v);
            const pre=(action==='adhoc')?'ADHOC_':'';
            const so=num(defaults[pre+'LIFE_START_OFFSET'+sfx],(action==='adhoc')?0:-1),eo=num(defaults[pre+'LIFE_END_OFFSET'+sfx],1);
            const d0=new Date(_iautoCtx.date+'T00:00:00');const ds=new Date(d0);ds.setDate(d0.getDate()+so);const de=new Date(d0);de.setDate(d0.getDate()+eo);
            document.getElementById('iautoStart').value=fmtYMDDash(ds);document.getElementById('iautoEnd').value=fmtYMDDash(de);
            const nc=document.getElementById('iautoNc');nc.innerHTML=F.ncTypes.map(t=>'<option>'+t+'</option>').join('');
            const ncPref=g(action==='extend'?'NC_TYPE_EXTEND':'NC_TYPE_ADHOC');if(ncPref)nc.value=ncPref;
            document.getElementById('iautoPurpose').value=g('PURPOSE')||'';
            const esc=v=>String(v==null?'':v).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/"/g,'&quot;');
            let html='<div class="hint" style="margin-top:6px;"><b>'+esc(F.title)+'</b>　表單欄位（可修改；空白會原樣送出）</div><table class="fields"><tr>'+F.head.map(h=>'<th>'+esc(h)+'</th>').join('')+'</tr><tr>'
                +F.head.map(h=>'<td><input type="text" data-head="'+esc(h)+'" value="'+esc(g(h))+'"></td>').join('')+'</tr></table>';
            const actVal=h=>{let v=g(h);if(h==='EQPID'&&!v)v=_iautoCtx.machine;if(h==='MONITOR_NAME'&&!v)v=_iautoCtx.item;return v;};
            html+='<div class="hint" style="margin-top:8px;">'+esc(F.actTitle||'ADD ACTION 列（Create NC Action）')+'</div>';
            if(F.actLayout==='form'){
                html+='<div class="iauto-form">'+F.act.map(h=>'<label><span>'+esc(h)+'</span><input type="text" data-act="'+esc(h)+'" value="'+esc(actVal(h))+'"></label>').join('')+'</div>';
            }else{
                html+='<table class="fields"><tr>'+F.act.map(h=>'<th>'+esc(h)+'</th>').join('')+'</tr><tr>'
                    +F.act.map(h=>'<td><input type="text" data-act="'+esc(h)+'" value="'+esc(actVal(h))+'"></td>').join('')+'</tr></table>';
            }
            fieldsBox.innerHTML=html;
            // Chamber：MONITOR NAME 規則含 {CH} 時可以勾選要延測的 chamber（預設全選）
            const monRule=actVal('MONITOR_NAME');
            // 延測只能延整列：有 GROUPS（DAILY_PA 的 AB / C）時延測顯示組合勾選；加測仍顯示單一 chamber
            const grpAll=iautoGroups(g);
            const chAll=(action==='extend'&&grpAll.length&&/\{GRP\}/.test(monRule))?grpAll:String(g('CHAMBERS')||'A,B,C').split(',').map(s=>s.trim()).filter(Boolean);
            if(!_iautoCtx.chambers||_iautoCtx.chambersFor!==action){_iautoCtx.chambers=chAll.slice();_iautoCtx.chambersFor=action;}
            const hasCh=iautoHasCh(monRule);
            if(hasCh){
                fieldsBox.insertAdjacentHTML('afterbegin','<div id="iautoChambers" style="margin-top:6px;"><span class="hint">Chamber</span> '+chAll.map(c=>'<label style="margin-right:10px;cursor:pointer;"><input type="checkbox" data-ch="'+esc(c)+'"'+(_iautoCtx.chambers.indexOf(c)>=0?' checked':'')+'> '+esc(c.length===1?('CH'+c):c)+'</label>').join('')+'<span class="hint" id="iautoChRule"></span></div>');
                const upd=()=>{_iautoCtx.chambers=Array.from(fieldsBox.querySelectorAll('#iautoChambers input[data-ch]:checked')).map(i=>i.getAttribute('data-ch'));
                    const r=document.getElementById('iautoChRule');if(!r)return;
                    const groups=iautoGroups(g);
                    if(action==='adhoc'){const plan=iautoPlan(monRule,_iautoCtx.chambers,groups,_iautoCtx.machine);
                        const names=plan.map(x=>x.name+(x.keep?('（只留 '+x.keep.split('').join('/')+'，其他 chamber 的列 DEL）'):''));
                        const noChild=(g('CHILD_EQPID')==='-'),sfx=String(g('NEW_MONITOR_SUFFIX')||'');const sfxShow=iautoSfx(sfx,'{CH}',_iautoCtx.date);
                        const delI=String(g('ADHOC_DEL_ITEMS')||'');
                        r.textContent='→ 每張 NC：'+(names.join(' / ')||'（沒有勾選 chamber）')+'（CHILD EQPID '+(noChild?'不填':'= 機台+chamber')+'、NEW MONITOR NAME '+(sfx?('測項後加 '+sfxShow.split('{CH}').join('chamber')):'不改')+'、COMMENT = '+(g('COMMENT')||'')+(delI?('、第二頁 DEL 掉 MONITOR ITEM '+delI):'')+'）';}
                    else{const rmv=String(g('EXTEND_REMOVE_ITEMS')||'');r.textContent='→ '+(iautoPlan(monRule,_iautoCtx.chambers,groups,null).map(x=>x.name).join(';')||'（沒有勾選 chamber）')+(rmv?('（ADD 後開細項頁 REMOVE '+rmv+' 再 CONFIRM）'):'');}};
                fieldsBox.querySelectorAll('#iautoChambers input[data-ch]').forEach(i=>i.addEventListener('change',upd));upd();
            }
            // 欄位固定（延測 / 加測都一樣），預設只顯示摘要；要改例外再展開
            if(!_iautoShowFields){
                common.style.display='none';
                const sum=F.head.map(h=>[h,g(h)||'（空白）']).concat([['PURPOSE',g('PURPOSE')],['Life Time',fmtYMDDash(ds)+' ~ '+fmtYMDDash(de)],['NC Type',nc.value],['EQPID',actVal('EQPID')],['MONITOR NAME 規則',monRule||'（未設定：只有一列時自動選）']]);
                fieldsBox.querySelectorAll('table,div:not(#iautoChambers),.iauto-form').forEach(e=>{if(!e.closest('#iautoChambers'))e.style.display='none';});
                fieldsBox.insertAdjacentHTML('afterbegin','<div id="iautoSummary" style="margin-top:6px;line-height:1.7;">'+sum.map(p=>'<span style="display:inline-block;margin-right:14px;"><span class="hint">'+esc(p[0])+'</span> <b>'+esc(p[1])+'</b></span>').join('')+'<div><button type="button" class="iauto-sbtn" id="iautoEditFields">修改欄位</button></div></div>');
                document.getElementById('iautoEditFields').addEventListener('click',()=>{_iautoShowFields=true;iautoFillForm();});
            }
        }
        let _iautoShowFields=false;
        // 版本比較（'2.4' vs '2.10'）：a<b 回 -1
        function iautoVerCmp(a,b){const x=String(a).split('.'),y=String(b).split('.');for(let i=0;i<Math.max(x.length,y.length);i++){const p=parseInt(x[i]||'0',10)||0,q=parseInt(y[i]||'0',10)||0;if(p!==q)return p<q?-1:1;}return 0;}
        // 未連線時多查一次：如果沒有任何背景工具用這個名字報到過，多半是網頁的使用者名字和工具的不一樣（例如 47829 / 00047829）
        async function iautoNameHint(h){
            const me=String(schedUser||'').trim().toUpperCase();if(!me)return;
            try{const r=await fetch(PAGE+'?op=iautoworkers',{cache:'no-store'});const d=await r.json();if(!r.ok||!d.ok)return;
                const names=(d.workers||[]).map(w=>String(w.userName||'')).filter(n=>n);
                if(names.some(n=>n.toUpperCase()===me))return;   // 名字對得上，只是工具沒開
                if(String(schedUser||'').trim().toUpperCase()!==me||h.querySelector('.iauto-namewarn'))return;
                const esc=v=>String(v).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/"/g,'&quot;');
                const near=names.filter(n=>{const u=n.toUpperCase();return u.indexOf(me)>=0||me.indexOf(u)>=0;});
                const w=document.createElement('div');w.className='iauto-namewarn';
                w.innerHTML='注意：沒有任何背景工具用「'+esc(schedUser)+'」這個名字報到過，送出的工作不會有人領。'+(near.length?('你是不是「'+near.map(esc).join('」或「')+'」？'):'')+'請確認網頁的使用者名字和工具啟動時顯示的使用者完全相同（網頁右上「更改」）。';
                h.appendChild(w);
            }catch(e){}
        }
        async function iautoRefreshWorkerHint(){
            const h=document.getElementById('iautoWorkerHint');if(!h)return;
            try{const r=await fetch(PAGE+'?op=iautohealth&user='+encodeURIComponent(schedUser||''),{cache:'no-store'});const d=await r.json();
                h.innerHTML=d.online?(d.iautoHung?('<span class="iauto-dot on hung"></span>你的 iAUTO 背景工具在線（'+(d.machine||'')+'），但<span class="iauto-hung">iAUTO 視窗沒有回應</span>：送出的工作會失敗，請先到電腦確認 / 重開 iAUTO。'):('<span class="iauto-dot on"></span>你的 iAUTO 背景工具在線（'+(d.machine||'')+'），送出後會自動執行。')):'<span class="iauto-dot"></span>你的 iAUTO 背景工具<b>未連線</b>：工作會先排隊，請在自己的電腦啟動背景工具（見安裝說明）。';
                if(!d.online)iautoNameHint(h);}
            catch(e){h.textContent='';}
        }
        function iautoCloseConfirm(){document.getElementById('iautoModal').hidden=true;_iautoCtx=null;}
        // 「刷新」：直接讀心跳檔判斷背景工具是否在線，並說明未連線的原因；順便重抓工作狀態
        async function iautoRefreshHealth(){
            const dot=document.getElementById('iautoDot'),h=document.getElementById('iautoHealth'),btn=document.getElementById('iautoHealthBtn');
            if(btn)btn.disabled=true;if(h)h.textContent='iAUTO 背景工具：偵測中…';
            try{
                const r=await fetch(PAGE+'?op=iautohealth&user='+encodeURIComponent(schedUser||''),{cache:'no-store'});const d=await r.json();
                if(!r.ok||!d.ok)throw new Error((d&&d.error)||('HTTP '+r.status));
                if(dot){dot.classList.toggle('on',!!d.online);dot.classList.toggle('hung',!!d.online&&!!d.iautoHung);}
                let t;
                if(d.online){t='在線（'+(d.machine||'')+(d.toolVersion?('，工具 '+d.toolVersion):'')+(d.state?('，'+d.state):'')+(d.ageSeconds!=null?('，心跳 '+Math.round(d.ageSeconds)+' 秒前'):'')+'）'+(d.iautoHung?'，iAUTO 沒有回應（請到電腦確認 / 重開 iAUTO）':'');}
                else{
                    let why='';
                    if(!schedUser)why='尚未設定使用者';
                    else if(d.userRootExists===false)why='佇列裡沒有這個使用者的資料夾（背景工具從未啟動，或工具設定的 userName / webUrl 不是這個網頁）';
                    else if(d.heartbeatExists===false)why='沒有心跳檔（背景工具尚未啟動）';
                    else if(d.ageSeconds!=null)why='心跳 '+Math.round(d.ageSeconds)+' 秒前，已逾時（背景工具可能已關閉或電腦休眠）';
                    else why='讀不到心跳';
                    t='未連線：'+why;
                }
                await iautoLoadJobs();   // 先抓工作狀態（它也會改這行文字），再寫上詳細說明
                if(h)h.textContent='iAUTO 背景工具：'+t;
                iautoLoadWorkers();
            }catch(e){if(h)h.textContent='iAUTO 背景工具：偵測失敗（'+e.message+'）';}
            finally{if(btn)btn.disabled=false;}
        }
        async function iautoSubmit(){
            if(!_iautoCtx)return;
            const ctx=_iautoCtx;const action=(document.querySelector('input[name=iautoAct]:checked')||{}).value||'extend';
            const err=document.getElementById('iautoErr');err.textContent='';
            const by=iautoUserName();if(!by){err.textContent='請先輸入你的名字';return;}
            if(action!=='none'&&document.getElementById('iautoChambers')&&!(ctx.chambers||[]).length){err.textContent='請至少勾選一個 chamber';return;}
            // 先記錄勾選（與原本行為相同）
            schedChecks[ctx.k]=1;ctx.cb.checked=true;await saveSchedCheck(ctx.k,true);
            if(action==='none'){iautoCloseConfirm();return;}
            const btn=document.getElementById('iautoSubmit');btn.disabled=true;
            let sent=0,workerOnline=true;
            try{
                const send=async payloads=>{let lastId='';for(const payload of payloads){
                    const r=await fetch(PAGE+'?op=iautocreate',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(payload)});
                    const d=await r.json();if(!r.ok||!d.ok)throw new Error((d&&d.error)||('HTTP '+r.status));
                    iautoPutJob(d.job);sent++;workerOnline=!!d.workerOnline;lastId=d.job.id;}return lastId;};
                let label;
                if(action==='both'){
                    // 先送延測，再送加測（加測若還不知道 PORT，就帶延測工作 id，背景工具執行時再從延測結果取）
                    const E=iautoFormDefaults('extend'),A=iautoFormDefaults('adhoc');
                    const pe=iautoBuildPayloads('extend',ctx,by,E.fields,E.act,'');if(pe.error){err.textContent=pe.error;return;}
                    const exId=await send(pe.payloads);
                    const pa=iautoBuildPayloads('adhoc',ctx,by,A.fields,A.act,exId);if(pa.error){err.textContent=pa.error+'（延測已送出）';return;}
                    await send(pa.payloads);
                    label='延測 + 加測備控片，'+sent+' 筆工作排隊依序執行';
                }else{
                    const fields={START_DATE:document.getElementById('iautoStart').value,END_DATE:document.getElementById('iautoEnd').value,NC_TYPE:document.getElementById('iautoNc').value,PURPOSE:document.getElementById('iautoPurpose').value};
                    document.querySelectorAll('#iautoFields input[data-head]').forEach(i=>{fields[i.getAttribute('data-head')]=i.value.trim();});
                    const act={};document.querySelectorAll('#iautoFields input[data-act]').forEach(i=>{act[i.getAttribute('data-act')]=i.value.trim();});
                    const pb=iautoBuildPayloads(action,ctx,by,fields,act,'');if(pb.error){err.textContent=pb.error;return;}
                    await send(pb.payloads);
                    label=(action==='extend'?'延測':'加測備控片')+(sent>1?('，'+sent+' 張 NC'):'');
                }
                iautoApplyBadges();iautoStartPolling();
                setSaveStatus('已送出 iAUTO 工作（'+label+'）'+(workerOnline?'，背景工具空閒時最多 30 秒內開始':'，背景工具未連線，先排隊'),'#15803d',true);
                iautoCloseConfirm();
            }catch(e){err.textContent='送出失敗：'+e.message+(sent?('（已送出 '+sent+' 筆）'):'');iautoApplyBadges();}
            finally{btn.disabled=false;}
        }
        // 把一個動作的表單值整理成要 POST 的工作（可能多筆：加測一個 chamber 一筆）。extendJobId = 同時送出的延測工作 id（延測+加測時）
        function iautoBuildPayloads(action,ctx,by,fields,act,extendJobId){
            act=Object.assign({},act);fields=Object.assign({},fields);
            if(action==='adhoc'){
                // 備用 Life Time（舊版背景工具用）：第二頁 CONFIRM 被 iAUTO 拒絕「超過NC單有效時間」時 RESET 後改用這組日期重做（預設 排程日 ~ 排程日+1）
                const {defaults:dd}=iautoLookup(ctx.machine,ctx.item,action);const num=(v,dflt)=>(v==null||v==='')?dflt:Number(v);
                const d0=new Date(ctx.date+'T00:00:00');const rs=new Date(d0);rs.setDate(d0.getDate()+num(dd.ADHOC_RETRY_LIFE_START_OFFSET_DAY,0));const re=new Date(d0);re.setDate(d0.getDate()+num(dd.ADHOC_RETRY_LIFE_END_OFFSET_DAY,1));
                fields.RETRY_START_DATE=fmtYMDDash(rs);fields.RETRY_END_DATE=fmtYMDDash(re);
            }
            let actions=[act];
            const hasCh=iautoHasCh(act.MONITOR_NAME);
            const {g:gl}=iautoLookup(ctx.machine,ctx.item,action);const groups=iautoGroups(gl);
            const chs=ctx.chambers||[];let plan=[];
            if(hasCh&&!chs.length)return {error:'請至少勾選一個 chamber'};
            if(action==='extend'){
                // 延測：{CH} → 勾選的 chamber 展開成多個規則（以 ; 分隔），Query 之後逐列 ADD
                if(hasCh)act.MONITOR_NAME=iautoPlan(act.MONITOR_NAME,chs,groups,null).map(x=>x.name).join(';');
                // EXTEND_REMOVE_ITEMS（USG50 的 PARTICLE）：ADD 後雙擊該列開細項頁，把這些 MONITOR ITEM 的 REMOVE 打勾再 CONFIRM
                const rmv=String(gl('EXTEND_REMOVE_ITEMS')||'');if(rmv&&!act.REMOVE_ITEMS)act.REMOVE_ITEMS=rmv;
            }else{
                // 加測：每個 chamber 一次 ADD ACTION（第二頁）。MONITOR NAME 是完整名稱：規則開頭的 % 換成機台；
                // CHILD EQPID = 機台+chamber；NEW MONITOR NAME = 在預設文字的測項名稱後面插入 chamber（{after:測項}A）
                if(hasCh){
                    const noChild=(act.CHILD_EQPID==='-'||(!act.CHILD_EQPID&&gl('CHILD_EQPID')==='-'));
                    const sfxRule=String(gl('NEW_MONITOR_SUFFIX')||'');
                    plan=iautoPlan(act.MONITOR_NAME,chs,groups,ctx.machine);
                    if(!plan.length)return {error:'勾選的 chamber 沒有對應的測項'};
                    actions=plan.map(x=>{const mon=x.name;const a=Object.assign({},act);
                        a.EQPID=act.EQPID||ctx.machine;a.CHILD_EQPID=noChild?'':(act.CHILD_EQPID||(ctx.machine+x.ch));a.MONITOR_NAME=mon;
                        a.KEEP_CHAMBERS=x.keep;   // 組合裡只要部分 chamber：第二頁把其他 chamber 的 MONITOR ITEM 列 DEL 掉
                        const sfx=iautoSfx(sfxRule,x.sel,ctx.date);
                        a.NEW_MONITOR_NAME=(act.NEW_MONITOR_NAME&&act.NEW_MONITOR_NAME!=='-')?act.NEW_MONITOR_NAME:(sfx?('{after:'+mon+'}'+sfx):'');return a;});
                }else{
                    act.MONITOR_NAME=String(act.MONITOR_NAME||'').replace(/^%/,ctx.machine);
                    // XFER 這種沒有 chamber 的：要加測的 PORT 跟延測一樣 → 從同一格的延測工作結果（延測項目：…）取實際名稱
                    if(/[%*]/.test(act.MONITOR_NAME)){
                        const prev=(_iautoJobs[ctx.machine+'|'+ctx.date+'|'+ctx.item]||[]).find(j=>j.action==='extend'&&/延測項目：/.test(j.phase||''));
                        const m=prev&&/延測項目：([^\s　]+)/.exec(prev.phase||'');
                        if(m){act.MONITOR_NAME=m[1].split('/')[0].trim();}
                        else if(extendJobId){act.PORT_FROM_EXTEND=extendJobId;}   // 延測還在排隊：背景工具執行時再從那筆延測的結果取 PORT
                        else return {error:'這一格還沒有完成的延測，加測的 PORT 無法決定（iAUTO 的下拉清單只能看到前面幾筆，萬用字元找不到）：請先送延測，或選「延測 + 加測」一起送'};
                    }
                    // NEW MONITOR NAME：iAUTO 預設「測項_NPWNC工號」會和延測開的 NC 撞名（已有Duplicate存在），在測項名稱後面加 A（{after:測項}A）
                    // MONITOR NAME 還是萬用字元時（PORT 等延測結果）anchor 也先放萬用字元，背景工具取到實際名稱後一起換掉
                    const sfxN=iautoSfx(gl('NEW_MONITOR_SUFFIX_NOCH'),'',ctx.date);
                    if(!(act.NEW_MONITOR_NAME&&act.NEW_MONITOR_NAME!=='-')&&sfxN)act.NEW_MONITOR_NAME='{after:'+act.MONITOR_NAME+'}'+sfxN;
                    else if(act.NEW_MONITOR_NAME==='-')act.NEW_MONITOR_NAME='';
                }
                // ADHOC_DEL_ITEMS（USG50 的 THICKNESS）：第二頁 APPLY 後把這些 MONITOR ITEM 列 REMOVE 打勾 → DEL
                const delI=String(gl('ADHOC_DEL_ITEMS')||'');if(delI)actions.forEach(a=>{if(!a.DEL_ITEMS)a.DEL_ITEMS=delI;});
            }
            // 加測：一次性測機一張 NC 只能一筆 Action → 一個 chamber 一筆工作（item 加 #chamber），背景工具逐張開單
            // 延測 + 加測一起送：加測帶 REQUIRE_EXTEND = 延測工作 id，背景工具做加測前先確認那筆延測完成；延測失敗這筆加測就不執行
            if(action==='adhoc'&&extendJobId)actions.forEach(a=>{a.REQUIRE_EXTEND=extendJobId;});
            const payloads=[];
            if(action==='adhoc'&&hasCh){
                actions.forEach((a,i)=>payloads.push({user:by,action,machine:ctx.machine,item:ctx.item+'#'+(plan[i].sel||plan[i].ch),date:ctx.date,fields,actions:[a],chambers:(plan[i].sel||'').split('')}));
            }else{
                payloads.push({user:by,action,machine:ctx.machine,item:ctx.item,date:ctx.date,fields,actions,chambers:chs});
            }
            return {payloads};
        }
        // 格內徽章（精簡版）：延測一顆「延✓」；加測把同狀態的 chamber 合併成一顆「加✓ABC」（狀態不同才拆開）。
        // 符號：✓ 完成、… 排隊、▶ 執行中、✗ 失敗；顏色同狀態。送出者只放滑鼠提示，別人送的用虛線框。點徽章開第一筆的詳細。
        // 網站（.aspx.cs 必須純 ASCII）自己寫的 phase / error 是英文固定句，顯示時換成中文；背景工具送的本來就是中文，原樣顯示
        const IAUTO_TXT={
            'worker offline, job interrupted':'背景工具離線，工作中斷',
            'worker stopped while running this job; not re-run because the NC may already be submitted - check iAUTO, then resend from the page':'背景工具在執行這筆時離線（程序被關閉、電腦關機或休眠），不自動重跑（不確定是否已 SUBMIT）；請到 iAUTO 確認 NC 有沒有建立，再視情況重送',
            'cancelled by user':'已由使用者取消','cancelled before the worker picked it up':'在背景工具接手前取消','cancelled when the worker started':'背景工具啟動時選擇全部取消','interrupted':'執行中斷'};
        function iautoT(s){s=String(s==null?'':s);if(IAUTO_TXT[s])return IAUTO_TXT[s];const m=/^worker stopped while running this job \(heartbeat ([^)]*)\);/.exec(s);if(m)return '背景工具在執行這筆時離線（心跳 '+m[1].replace('stopped','已停止').replace('missing','不存在').replace(/(\d+)s old/,'$1 秒沒更新')+'；程序被關閉、電腦關機或休眠），不自動重跑（不確定是否已 SUBMIT）；請到 iAUTO 確認 NC 有沒有建立，再視情況重送';return s;}
        const IAUTO_SYM={queued:'…',running:'▶',completed:'✓',failed:'✗'};
        const IAUTO_LAB={queued:'排隊',running:'執行中',completed:'完成',failed:'失敗'};
        function iautoBadgeHtml(list){
            const esc=v=>String(v==null?'':v).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/"/g,'&quot;');
            const groups=[];   // {action,state,jobs[]}；延測各自一顆，加測依狀態合併
            list.forEach(j=>{
                let g=(j.action==='adhoc')?groups.find(x=>x.action==='adhoc'&&x.state===j.state):null;
                if(!g){g={action:j.action,state:j.state,jobs:[]};groups.push(g);}
                g.jobs.push(j);
            });
            return groups.map(g=>{
                const chs=g.jobs.map(j=>iautoSub(j.item)).filter(Boolean);
                chs.sort();
                const text=(g.action==='extend'?'延':'加')+(IAUTO_SYM[g.state]||'?')+chs.join('');
                const other=g.jobs.some(j=>!iautoMine(j));
                const tip=g.jobs.map(j=>{const sub=iautoSub(j.item);return (j.action==='extend'?'延測':'加測')+(sub?('('+sub+')'):'')+'·'+(IAUTO_LAB[j.state]||j.state)+'：'+iautoT(j.phase)+(j.error?('\n　'+iautoT(j.error)):'')+'\n　送出者：'+(iautoOwner(j)||'—')+(iautoMine(j)?'（你）':'');}).join('\n');
                return '<span class="iauto-badge '+esc(g.state)+(other?' other':'')+'" data-job="'+esc(g.jobs[0].id)+'" title="'+esc(tip)+'">'+esc(text)+'</span>';
            }).join('');
        }
        function iautoApplyBadges(){
            const box=document.getElementById('downSchedule');if(!box)return;
            box.querySelectorAll('.iauto-badge').forEach(b=>b.remove());
            box.querySelectorAll('label.sched-chk input[data-k]').forEach(cb=>{
                const k=cb.getAttribute('data-k');const list=_iautoJobs[k];if(!list||!list.length)return;
                cb.closest('label.sched-chk').insertAdjacentHTML('beforeend',iautoBadgeHtml(list));
            });
        }
        async function iautoLoadJobs(){
            // all=1：所有人的工作（徽章共用）；workerOnline 仍是自己的背景工具
            try{const r=await fetch(PAGE+'?op=iautojobs&all=1&user='+encodeURIComponent(schedUser||''),{cache:'no-store'});const d=await r.json();
                if(!d||!d.ok)return;
                _iautoJobs={};_iautoJobList=d.jobs||[];_iautoJobList.forEach(iautoPutJob);iautoApplyBadges();iautoRenderQueue();iautoNotifyDone();
                const dot=document.getElementById('iautoDot'),h=document.getElementById('iautoHealth');
                const hung=!!d.workerOnline&&!!d.workerIautoHung;
                if(dot){dot.classList.toggle('on',!!d.workerOnline);dot.classList.toggle('hung',hung);}
                if(h)h.innerHTML='iAUTO 背景工具：'+(d.workerOnline?('在線'+(hung?'<span class="iauto-hung" title="你的背景工具偵測到 iAUTO 視窗沒有回應，送出的工作會失敗。請到電腦確認 iAUTO，必要時重開">，iAUTO 沒有回應</span>':'')):'未連線');
                if(iautoAllJobs().some(iautoIsActive))iautoStartPolling();
            }catch(e){}
        }
        function iautoIsActive(j){
            if(j.state==='running')return true;if(j.state!=='queued')return false;
            const t=new Date(j.updatedUtc||j.createdUtc).getTime();return isNaN(t)||Date.now()-t<30*60000;
        }
        function iautoStartPolling(){
            if(_iautoPoll)return;
            _iautoPoll=setInterval(async()=>{
                if(document.hidden)return;
                // 排隊超過 30 分鐘還沒被領走（背景工具沒開）的不算，不然每個開著的網頁會一直快速輪詢；它們由 30 秒的定時更新處理
                const active=iautoAllJobs().filter(iautoIsActive);
                if(!active.length){clearInterval(_iautoPoll);_iautoPoll=null;return;}
                await iautoLoadJobs();
                const open=document.getElementById('iautoJobModal');if(open&&!open.hidden&&open.dataset.job)iautoOpenJob(open.dataset.job,true);
            },5000);
        }
        async function iautoOpenJob(id,silent){
            const m=document.getElementById('iautoJobModal'),body=document.getElementById('iautoJobBody');
            m.dataset.job=id;m.hidden=false;
            if(!silent)body.textContent='讀取中…';
            try{
                // 別人的工作要帶 owner= 才找得到他的佇列
                const owner=iautoOwnerOf(id)||schedUser||'';const q='&user='+encodeURIComponent(schedUser||'')+'&owner='+encodeURIComponent(owner)+'&id='+encodeURIComponent(id);
                const r=await fetch(PAGE+'?op=iautostatus'+q,{cache:'no-store'});
                const d=await r.json();if(!r.ok||!d.ok)throw new Error((d&&d.error)||('HTTP '+r.status));
                const j=d.job;const esc=v=>String(v==null?'':v).replace(/&/g,'&amp;').replace(/</g,'&lt;');
                const mine=iautoMine(j);
                const act=j.action==='extend'?'延測':'加測備控片';
                document.getElementById('iautoJobTitle').textContent='iAUTO '+act+'：'+j.machine+' / '+j.item+' / '+j.date;
                let html='<div>狀態：<b>'+esc({queued:'排隊中',running:'執行中',completed:'完成',failed:'失敗'}[j.state]||j.state)+'</b>　'+esc(iautoT(j.phase))+(j.stopRequested?'　<span class="err">已要求中止，等背景工具在目前步驟停下並清掉 iAUTO 畫面…</span>':'')+'</div>';
                if(j.error)html+='<div class="err">'+esc(iautoT(j.error))+'</div>';
                const tt=iautoJobTimes(j);
                html+='<div>送出 '+(iautoFmtT(j.createdUtc,true)||'—')+'　開始 '+(iautoFmtT(j.startedUtc,true)||'—')+'　完成 '+(tt.finished?iautoFmtT(tt.finished,true):'—')+'　花費 '+(iautoFmtDur(tt.elapsed)||'—')+'（本地時間）　工作編號 '+esc(j.id)+'</div>';
                html+='<div>送出者：<b>'+esc(iautoOwner(j)||'—')+'</b>'+(mine?'（你）':'')+'　背景工具：'+(d.workerOnline?('在線'+(d.workerIautoHung?'<span class="iauto-hung">，iAUTO 沒有回應</span>':'')):'未連線')+(j.workerMachine?('　執行電腦 '+esc(j.workerMachine)):'')+((parseInt(j.retryCount||'0',10)||0)>0?('　自動重試 '+esc(j.retryCount)+' 次'):'')+'</div>';
                const f=j.fields||{},a=(j.actions||[])[0]||{};
                // 欄位用可換行的小標籤顯示（只列有值的；空白欄位省略），不用表格以免欄位多時超出視窗
                const kv=(title,o)=>{const ks=Object.keys(o).filter(k=>String(o[k]==null?'':o[k]).trim()!=='');if(!ks.length)return '';return '<div class="kv"><span class="t">'+esc(title)+'</span>'+ks.map(k=>'<span><b>'+esc(k)+'</b>'+esc(o[k])+'</span>').join('')+'</div>';};
                html+=kv('表單',f);
                (j.actions||[]).forEach((x,i)=>{html+=kv((j.actions.length>1?('ADD ACTION '+(i+1)):'ADD ACTION'),x);});
                if(j.hasImage)html+='<img class="shot" src="'+PAGE+'?op=iautoimage'+q+'&_='+Date.now()+'" alt="iAUTO 畫面">';
                html+='<details style="margin-top:6px;"><summary>工具紀錄</summary><pre class="log" id="iautoLogPre">讀取中…</pre></details>';
                body.innerHTML=html;
                const cbtn=document.getElementById('iautoJobCancel');
                cbtn.hidden=!mine||!(j.state==='queued'||(j.state==='running'&&!j.stopRequested));   // 只能取消 / 中止自己送的
                cbtn.textContent=(j.state==='running')?'中止執行中工作':'取消此工作';
                document.getElementById('iautoJobRetry').hidden=!(j.state==='failed'||j.state==='completed');
                // 移除紀錄：只有自己送的、而且已經結束的（完成 / 失敗 / 已中止）；排隊中或執行中要先取消 / 中止
                document.getElementById('iautoJobDelete').hidden=!mine||!(j.state==='failed'||j.state==='completed');
                body.querySelector('details').addEventListener('toggle',async function(){if(!this.open)return;try{const rr=await fetch(PAGE+'?op=iautolog'+q,{cache:'no-store'});const dd=await rr.json();document.getElementById('iautoLogPre').textContent=(dd&&dd.log)||'（尚無紀錄）';}catch(e){}});
                m.dataset.jobData=JSON.stringify(j);
            }catch(e){body.innerHTML='<span class="err">讀取失敗：'+e.message+'</span>';}
        }
        // 取消：排隊中直接作廢；執行中則放旗標檔，背景工具在下一個步驟前看到就停下、把 iAUTO 清回第一頁（第二頁 CANCEL → RESET），工作標成「已由使用者中止」
        async function iautoCancelJob(){
            const m=document.getElementById('iautoJobModal');const id=m.dataset.job;if(!id)return;
            let j=null;try{j=JSON.parse(m.dataset.jobData||'null');}catch(e){}
            if(j&&j.state==='running'&&!confirm('要中止這筆執行中的工作嗎？\n背景工具會在目前步驟做完後停下，按第二頁 CANCEL / 第一頁 RESET 把 iAUTO 畫面清掉，不會 SUBMIT。\n（已經按下 SUBMIT 的就來不及了）'))return;
            try{const r=await fetch(PAGE+'?op=iautocancel',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({user:schedUser,id})});const d=await r.json();
                if(!r.ok||!d.ok)throw new Error((d&&d.error)||('HTTP '+r.status));await iautoLoadJobs();iautoOpenJob(id,true);if(d.stopping)iautoStartPolling();}
            catch(e){alert('取消失敗：'+e.message);}
        }
        // 移除紀錄：請網站刪掉自己佇列裡這筆的 jobs\<id>.xml、截圖、紀錄；徽章與清單立刻消失（別人那邊下次更新也會消失）。
        // 不會動到 iAUTO 裡已建立的 NC（誤建的要到 iAUTO 處理）
        async function iautoDeleteJob(){
            const m=document.getElementById('iautoJobModal');const id=m.dataset.job;if(!id)return;
            let j=null;try{j=JSON.parse(m.dataset.jobData||'null');}catch(e){}
            const what=j?((j.action==='extend'?'延測':'加測')+' '+j.machine+' / '+j.item+' / '+j.date):id;
            if(!confirm('要移除這筆工作紀錄嗎？\n'+what+'\n\n格子裡的徽章、排程工作清單、截圖與工具紀錄都會刪掉，無法復原。\niAUTO 裡已建立的 NC 不受影響，誤建的請到 iAUTO 處理。'))return;
            try{const r=await fetch(PAGE+'?op=iautodelete',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({user:schedUser,id})});const d=await r.json();
                if(!r.ok||!d.ok)throw new Error((d&&d.error)||('HTTP '+r.status));m.hidden=true;await iautoLoadJobs();}
            catch(e){alert('移除失敗：'+e.message);}
        }
        function iautoRetryJob(){
            const m=document.getElementById('iautoJobModal');let j=null;try{j=JSON.parse(m.dataset.jobData||'null');}catch(e){}
            if(!j)return;m.hidden=true;
            const k=iautoKeyOf(j);const cb=document.querySelector('#downSchedule input[data-k="'+k.replace(/"/g,'\\"')+'"]');
            iautoOpenConfirm(k,cb||{});
            // 只重做這個 chamber：規則裡的 CHAMBERS 有這個名稱（AC / BC / CB …）就整個當一個勾選，否則（組合如 AB）拆成單一 chamber
            const sub=iautoSub(j.item);
            const {g:gr}=iautoLookup(j.machine,(j.item||'').replace(/#.*$/,''),j.action);
            const chList=String(gr('CHAMBERS')||'A,B,C').split(',').map(s=>s.trim()).filter(Boolean);
            if(sub&&_iautoCtx){_iautoCtx.chambers=(chList.indexOf(sub)>=0)?[sub]:sub.split('');_iautoCtx.chambersFor=j.action;}
            const act=document.querySelector('input[name=iautoAct][value='+j.action+']');if(act){act.checked=true;}iautoFillForm();
            const f=j.fields||{},a=(j.actions||[])[0]||{};
            if(f.START_DATE)document.getElementById('iautoStart').value=f.START_DATE;if(f.END_DATE)document.getElementById('iautoEnd').value=f.END_DATE;
            if(f.NC_TYPE)document.getElementById('iautoNc').value=f.NC_TYPE;if(f.PURPOSE!=null)document.getElementById('iautoPurpose').value=f.PURPOSE;
            document.querySelectorAll('#iautoFields input[data-head]').forEach(i=>{const k2=i.getAttribute('data-head');if(f[k2]!=null)i.value=f[k2];});
            // ADD ACTION 列：舊工作存的是展開後的值（MONITOR NAME 已是某個 chamber 的完整名稱、CHILD EQPID、KEEP_CHAMBERS、NEW MONITOR NAME 的 {after:…}），
            // 照抄回表單會讓規則失去 {CH}，重送時勾了幾個 chamber 也只會送一筆；這些欄位改由規則依勾選重新展開，只帶回使用者可能改過的其他欄位
            const hasChRule=iautoHasCh(gr('MONITOR_NAME')||'');
            const skip={KEEP_CHAMBERS:1,REQUIRE_EXTEND:1,PORT_FROM_EXTEND:1};if(hasChRule){skip.MONITOR_NAME=1;skip.CHILD_EQPID=1;}
            document.querySelectorAll('#iautoFields input[data-act]').forEach(i=>{const k2=i.getAttribute('data-act');if(skip[k2])return;if(a[k2]!=null&&!/^\{after:/.test(String(a[k2])))i.value=a[k2];});
        }
        (function iautoInit(){
            iautoSetUserLabel();
            document.getElementById('iautoHealthBtn').addEventListener('click',iautoRefreshHealth);
            document.getElementById('iautoUserBtn').addEventListener('click',()=>{const n=(window.prompt('請輸入你的名字（與背景工具設定的使用者名稱相同）',schedUser||'')||'').trim();if(n){schedUser=n;localStorage.setItem('npw.user',n);iautoSetUserLabel();iautoLoadJobs();}});
            document.querySelectorAll('input[name=iautoAct]').forEach(r=>r.addEventListener('change',iautoFillForm));
            document.getElementById('iautoCancel').addEventListener('click',iautoCloseConfirm);
            document.getElementById('iautoSubmit').addEventListener('click',iautoSubmit);
            document.getElementById('iautoJobClose').addEventListener('click',()=>{document.getElementById('iautoJobModal').hidden=true;});
            document.getElementById('iautoJobCancel').addEventListener('click',iautoCancelJob);
            document.getElementById('iautoJobRetry').addEventListener('click',iautoRetryJob);
            document.getElementById('iautoJobDelete').addEventListener('click',iautoDeleteJob);
            // 排程工作窗格：點列開詳細、切換範圍、重新整理；執行中 / 排隊中每秒重畫一次讓「花費 / 等待」會跳
            document.getElementById('iautoQueue').addEventListener('click',e=>{const tr=e.target.closest('tr[data-job]');if(tr)iautoOpenJob(tr.getAttribute('data-job'));});
            document.getElementById('iautoQueueRange').addEventListener('change',iautoRenderQueue);
            const whoSel=document.getElementById('iautoQueueWho');
            try{if(localStorage.getItem('npwIautoQueueWho')==='mine')whoSel.value='mine';}catch(e){}
            whoSel.addEventListener('change',iautoRenderQueue);
            document.getElementById('iautoQueueRefresh').addEventListener('click',iautoLoadJobs);
            document.getElementById('iautoQueueCancelAll').addEventListener('click',iautoCancelAllQueued);
            document.getElementById('iautoWorkersRefresh').addEventListener('click',iautoLoadWorkers);
            document.getElementById('iautoWorkersBox').addEventListener('toggle',iautoWorkersAuto);
            setInterval(()=>{const qb=document.getElementById('iautoQueueBox');if(qb&&!qb.open)return;if(_iautoJobList.some(j=>j.state==='running'||j.state==='queued'))iautoRenderQueue();},1000);   // 窗格收合時不用每秒重畫
            (function(){const qb=document.getElementById('iautoQueueBox');if(qb)qb.addEventListener('toggle',()=>{if(qb.open)iautoRenderQueue();});})();
            document.getElementById('iautoMapSave').addEventListener('click',iautoSaveMap);
            document.getElementById('iautoMapExample').addEventListener('click',()=>{document.getElementById('iautoMapText').value=JSON.stringify(IAUTO_EXAMPLE,null,2);});
            iautoLoadMap();iautoLoadJobs();
            // 有工作在跑時由 iautoStartPolling 每 5 秒更新，這裡只負責平常的更新；切回這個分頁時立刻更新一次
            setInterval(()=>{if(!document.hidden&&!_iautoPoll)iautoLoadJobs();},30000);
            document.addEventListener('visibilitychange',()=>{if(!document.hidden)iautoLoadJobs();});
        })();

        // down chart 作業區上方：各 entity 的 ADDER Target vs 本週 alarm 數
        function fmtMD(d){return String(d.getMonth()+1).padStart(2,'0')+'/'+String(d.getDate()).padStart(2,'0');}

        // 供 AI 聊天讀取：本週週報 + 作業區排程(含勾選人/時間) 的文字摘要
        function buildPageContext(){
            try{
                const picked=_schedPicked||new Date();
                const start=startTuesdayFor(picked);
                const end=new Date(start.getFullYear(),start.getMonth(),start.getDate()+6);
                const dates=[];for(let i=0;i<7;i++)dates.push(new Date(start.getFullYear(),start.getMonth(),start.getDate()+i));
                const wlabel='W'+getWeekNumber(start)+'（'+fmtMD(start)+'~'+fmtMD(end)+'）';
                let out='【目前頁面即時資料｜本週 '+wlabel+'；一週為週二~週一】\n';
                if(_lastStats){
                    out+='\n== NPW Alarm 週報（本週）==\n';
                    [['ADDER',true],['NON-ADDER',false]].forEach(function(p){
                        const blk=p[0],isA=p[1];
                        out+='['+blk+']\n';
                        ['NISACVD','SACVD'].forEach(function(ent){
                            const es=_lastStats[ent];
                            const ac=es?(isA?es.sum.alarmAdder:es.sum.alarmNonAdder):0;
                            const mon=es?(isA?es.sum.totalMonAdder:es.sum.totalMonNonAdder):0;
                            const rate=mon?((ac/mon*100).toFixed(2)+'%'):'0%';
                            out+='  '+ent+': Alarm '+ac+' / Monitor '+mon+'（rate '+rate+'），Weekly Target '+getWeeklyTargetCount(ent,isA)+'\n';
                            const key=fmtYMDDash(start)+'|'+ent+'|'+(isA?'ADDER':'NON_ADDER');
                            const cm=chartAlarmStats[key]||{},dm=chartAlarmDateStats[key]||{};
                            Object.keys(cm).forEach(function(ck){const a=ck.split('||');const ds=dm[ck]?Array.from(dm[ck]).sort().join(','):'';out+='    - '+a[1]+'（ID '+a[0]+'）次數'+cm[ck]+' 日期'+ds+'\n';});
                        });
                    });
                }
                out+='\n== 測機排程（作業區，本週）✓=已完成 ==\n';
                SCHEDULE.forEach(function(g){
                    out+='# '+g.title+'\n';
                    g.rows.forEach(function(r){
                        for(let i=0;i<7;i++){
                            const items=schedCell(r,dates[i],i);
                            if(!items.length)continue;
                            const iso=fmtYMDDash(dates[i]);
                            const parts=items.map(function(t){const v=schedChecks[r.name+'|'+iso+'|'+t];return t+(v?('[✓'+((v&&v.by)?v.by:'')+((v&&v.at)?(' '+v.at):'')+']'):'');});
                            out+='  '+r.name+'('+r.shift+') '+fmtMD(dates[i])+'：'+parts.join('、')+'\n';
                        }
                    });
                });
                return out;
            }catch(e){return '';}
        }
        window.__npwPageContext=buildPageContext;

        function renderDownAdderSummary(stats,picked){
            const box=document.getElementById('downAdderSummary');
            if(!box)return;
            const start=startTuesdayFor(picked);
            const end=new Date(start.getFullYear(),start.getMonth(),start.getDate()+6);
            const wk='W'+getWeekNumber(start)+'('+fmtMD(start)+'~'+fmtMD(end)+')';
            let html='';
            ['NISACVD','SACVD'].forEach(ent=>{
                const target=getWeeklyTargetCount(ent,true);
                const cnt=(stats[ent]&&stats[ent].sum.alarmAdder)||0;
                html+=`<table class="down-sum"><tbody>
                    <tr><th class="ds-title" colspan="3">${ent} Alarm Counts</th></tr>
                    <tr><td class="ds-corner"></td><td class="ds-h">Target</td><td class="ds-h">${wk}</td></tr>
                    <tr><td class="ds-rowh">ADDER</td><td class="ds-v">${target}</td><td class="ds-v">${cnt}</td></tr>
                </tbody></table>`;
            });
            box.innerHTML=html;
        }

        // ===== Chart Alarm Detail =====
        function escapeHtml(s){return String(s==null?'':s).replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('>','&gt;').replaceAll('"','&quot;').replaceAll("'",'&#39;');}
        function getChartAlarmDetail(start,entity,isAdder){return chartAlarmStats[fmtYMDDash(start)+'|'+entity+'|'+(isAdder?'ADDER':'NON_ADDER')]||null;}
        function getChartAlarmDateDetail(start,entity,isAdder){return chartAlarmDateStats[fmtYMDDash(start)+'|'+entity+'|'+(isAdder?'ADDER':'NON_ADDER')]||null;}
        function buildChartUrl(chartId){if(!chartId)return null;return 'http://10.10.101.170/projectsite/SPCTool/PreviewMultiSPCTypeChart.aspx?site=12AP58&ChartList=NPW:'+encodeURIComponent(chartId);}

        function buildInlineChartDetailHtml(picked,isAdder){
            const start=startTuesdayFor(picked);
            const blockLabel=isAdder?'ADDER':'NON-ADDER';
            const entities=['NISACVD','SACVD'];
            const chartNameFreq={};
            const allRows=[];

            for(const entity of entities){
                const chartMap=getChartAlarmDetail(start,entity,isAdder)||{};
                const dateMap=getChartAlarmDateDetail(start,entity,isAdder)||{};
                for(const ck in chartMap){
                    const cnt=chartMap[ck];
                    const [chartId,chartName]=ck.split('||');
                    const nameKey=(chartName||'').toString().trim().toUpperCase();
                    if(nameKey)chartNameFreq[nameKey]=(chartNameFreq[nameKey]||0)+1;
                    const dateSet=dateMap[ck];
                    const dates=dateSet?Array.from(dateSet).sort():[];
                    const mkey=fmtYMDDash(start)+'|'+entity+'|'+(isAdder?'ADDER':'NON_ADDER')+'|'+ck;
                    const measurePu=chartMeasurePu[mkey]||'';
                    const processUnit=chartProcUnit[mkey]||'';
                    const portSet=chartPort[mkey];
                    const ports=portSet?Array.from(portSet).sort().join(', '):'';
                    const seqSet=chartAlarmSeq[mkey];
                    const chartSeq=(seqSet&&seqSet.size)?Array.from(seqSet)[0]:'';
                    const pointValue=chartAlarmMean[mkey];
                    const wafer=chartAlarmWafer[mkey];
                    const parameter=chartParameter[mkey];
                    allRows.push({entity,chartId,chartName,cnt,nameKey,dates,ports,mkey,measurePu,processUnit,chartSeq,pointValue,wafer,parameter});
                }
            }

            if(allRows.length===0)return `<div class="inline-empty">${blockLabel}：本週 NISACVD / SACVD 無 Alarm 記錄。</div>`;

            function entityOrder(e){if(e==='NISACVD')return 0;if(e==='SACVD')return 1;return 99;}
            allRows.sort((a,b)=>{
                if(!isAdder){
                    const ak=/RANGE|U%/i.test(String(a.chartName||''))?0:1;
                    const bk=/RANGE|U%/i.test(String(b.chartName||''))?0:1;
                    if(ak!==bk)return ak-bk;
                }
                const ea=entityOrder(a.entity),eb=entityOrder(b.entity);
                if(ea!==eb)return ea-eb;
                if(b.cnt!==a.cnt)return b.cnt-a.cnt;
                return String(a.chartName||'').localeCompare(String(b.chartName||''));
            });

            const colCount=isAdder?11:10;
            let head=`<tr><th colspan="${colCount}">${blockLabel} - Chart Alarm Detail (W${getWeekNumber(start)})</th></tr>
                <tr><th style="width:80px;">Entity</th><th style="width:110px;">Tool_name</th><th style="width:80px;">CHART_ID</th><th class="cn-col">CHART_NAME</th>
                <th style="width:70px;text-align:center;">Alarm 次數</th><th style="width:160px;">ALARM 日期</th><th style="width:90px;">Port</th>`;
            if(isAdder)head+=`<th style="width:380px;text-align:center;">Trend_Chart</th><th style="width:200px;text-align:center;">PRE_Map</th><th style="width:200px;text-align:center;">ADDER_Map</th><th style="width:110px;">Measure_Tool</th>`;
            else head+=`<th style="width:380px;text-align:center;">Trend_Chart</th><th style="width:200px;text-align:center;">Profile</th><th style="width:110px;">Measure_Tool</th>`;
            head+=`</tr>`;

            let html=`<table class="chart-detail"><thead>${head}</thead><tbody>`;
            for(const r of allRows){
                const url=buildChartUrl(r.chartId);
                const nameHtml=url?`<a href="${url}" target="_blank" rel="noopener noreferrer">${escapeHtml(r.chartName||'')}</a>`:escapeHtml(r.chartName||'');
                const dupByName=r.nameKey&&(chartNameFreq[r.nameKey]>=2);
                const dupByMultiDay=Array.isArray(r.dates)&&r.dates.length>=2;
                const isDup=dupByName||dupByMultiDay;
                const datesText=(r.dates&&r.dates.length)?r.dates.join(', '):'';
                const nonAdderDim=(!isAdder)&&!/RANGE|U%/i.test(String(r.chartName||''));
                const rowClass=isDup?'dup-chart':(nonAdderDim?'dim-row':'');
                const cid=escapeHtml(r.chartId||''),cname=escapeHtml(r.chartName||'');
                const puUp=String(r.processUnit||'').trim().toUpperCase();
                const site=puUp.startsWith('OXSE-A')?'12AP14':'12AP58';
                const seq=escapeHtml(r.chartSeq||'');
                const pv=escapeHtml(r.pointValue==null?'':String(r.pointValue));
                const da=`data-site="${site}" data-uchart-id="${cid}" data-chart-seq="${seq}" data-point-value="${pv}"`;
                // 對角度用：帶 Tool_name / Port / CHART_NAME，供點 ADDER_map 開 Wafer Match Tool 推導參數
                const wmAttr=`data-wm-tool="${escapeHtml(r.processUnit||'')}" data-wm-port="${escapeHtml(r.ports||'')}" data-wm-cname="${escapeHtml(r.chartName||'')}"`;
                const puInit=escapeHtml(parseMeasurePu(r.measurePu));
                const previewCell=`<td class="npw-cell-preview"><div class="npw-spark" data-cid="${cid}" data-block="${isAdder?'A':'N'}"><canvas></canvas></div></td>`;
                const measureCell=`<td><span class="map-info" ${da}>${puInit||'<span style="color:#999;">...</span>'}</span></td>`;
                let extra='';
                if(isAdder){
                    extra=previewCell+
                          `<td class="npw-cell-map"><span class="pre-map" ${da} style="color:#999;">...</span></td>`+
                          `<td class="npw-cell-map"><span class="adder-map" ${da} ${wmAttr} style="color:#999;">...</span></td>`+
                          measureCell;
                }else{
                    const waferAttr=`data-wafer="${escapeHtml(r.wafer==null?'':String(r.wafer))}"`;
                    const profileCell=`<td class="npw-cell-map"><span class="profile-img" data-site="${site}" data-cid="${cid}" data-seq="${seq}" data-pv="${pv}" ${waferAttr} ${wmAttr} style="color:#999;">...</span></td>`;
                    extra=previewCell+profileCell+measureCell;
                }
                html+=`<tr class="${rowClass}"><td>${escapeHtml(r.entity)}</td><td>${escapeHtml(r.processUnit||'')}</td><td>${cid}</td><td class="cn-col">${nameHtml}</td>
                    <td style="text-align:center;">${escapeHtml(r.cnt)}</td><td>${escapeHtml(datesText)}</td><td class="port-cell" data-pk="${escapeHtml(r.mkey)}">${escapeHtml(r.ports||(_portsLoading?'...':''))}</td>${extra}</tr>`;
            }
            html+='</tbody></table>';
            return html;
        }

        // ===== Preview 趨勢圖（Chart.js）+ PRE/ADDER MAP / MeasurePU（沿用 refer.html proxy）=====
        let sparkInstances=[];
        // Map / MeasurePU 代理（與 refer.html 相同）。路徑相對於本頁，視部署位置調整。
        const MAP_PROXY = 'TF2api/SpcMapInfoProxy.ashx';

        // NON-ADDER profile 單張 RAW 圖：由後端 op=profileimg 抓 contour 頁、擷取單張圖網址。

        // MEASUREPU 顯示用：取 ^SP5^ 後面那段（如 KLA-Tencor^SP5^CUSFSCAN-B05 -> CUSFSCAN-B05）
        function parseMeasurePu(s){
            if(s==null)return '';
            const str=String(s);
            const m=str.match(/\^SP5\^([^\^\s<]+)/i);
            return m?m[1]:str;
        }

        // 趨勢圖 Y 軸範圍：上界 = 該 chart UCL×(1+pct)，下界 = LCL×(1-pct)
        const YBOUND_PCT = 0.10;      // ADDER：上限 UCL×(1+10%)（下限固定 0）
        const YBOUND_PCT_NON = 0.01;  // NON-ADDER：上限 UCL×(1+1%)、下限 LCL×(1-1%)

        // 代表 XBAR（取最後一個有效的 CL 值）
        function reprVal(pts,key){for(let i=pts.length-1;i>=0;i--){const v=pts[i]&&pts[i][key];if(v!=null&&isFinite(Number(v)))return Number(v);}return null;}

        // Chart.js 趨勢圖（Tool-ABC 樣式：MEAN_VALUE/UCL/XBAR(CL)/+1σ/+2σ + 圖例 + 軸）
        // opts: {yMin,yMax} 固定範圍；或 {uclLclPct} 以 UCL×(1+pct)/LCL×(1-pct) 卡上下界。
        function drawSpark(canvas,pts,days,cid,opts){
            if(!canvas||!window.Chart||!pts||!pts.length)return;
            opts=opts||{};
            let yMin=(opts.yMin!=null)?opts.yMin:null, yMax=(opts.yMax!=null)?opts.yMax:null;
            if(opts.uclLclPct!=null){
                const u=reprVal(pts,'ucl'), l=reprVal(pts,'lcl');
                if(u!=null)yMax=u*(1+opts.uclLclPct);
                // ADDER：Y 軸最小值固定 0；NON-ADDER 維持 LCL×(1-pct)
                yMin=(opts.block==='A')?0:((l!=null)?l*(1-opts.uclLclPct):0);
            }
            const hasMin=(yMin!=null),hasMax=(yMax!=null);
            const labels=pts.map(p=>String(p.d||'').replace('T',' '));
            const meanRaw=pts.map(p=>p.mean==null?null:Number(p.mean));
            const ucl=pts.map(p=>p.ucl==null?null:Number(p.ucl));
            const lcl=pts.map(p=>p.lcl==null?null:Number(p.lcl));
            const cl=pts.map(p=>p.xbar==null?null:Number(p.xbar));
            const set=new Set(days);
            const alarmPt=pts.map(p=>Number(p.alarm)>=1 && set.has(String(p.d||'').substring(0,10)));
            // 超出上下界的點裁到邊界並標紅（tooltip 仍顯示真值）
            const overTop=meanRaw.map(v=>hasMax&&Number.isFinite(v)&&v>yMax);
            const underBot=meanRaw.map(v=>hasMin&&Number.isFinite(v)&&v<yMin);
            const mean=meanRaw.map((v,i)=>v==null?null:(overTop[i]?yMax:(underBot[i]?yMin:v)));
            const ptColor=alarmPt.map((a,i)=>(a||overTop[i]||underBot[i])?'red':'#000');
            const ptRadius=alarmPt.map((a,i)=>(a||overTop[i]||underBot[i])?5:3);
            const yScale={ticks:{font:{size:9}}};
            if(hasMin)yScale.min=yMin;
            if(hasMax)yScale.max=yMax;
            if(!hasMin&&!hasMax)yScale.beginAtZero=true;

            const meanDs={label:'MEAN_VALUE',data:mean,borderColor:'#000',backgroundColor:'rgba(0,0,0,0.1)',pointStyle:'triangle',fill:false,tension:.2,borderWidth:1.5,pointBackgroundColor:ptColor,pointBorderColor:ptColor,pointRadius:ptRadius,pointHoverRadius:6};
            let datasets;
            if(opts.block==='N'){
                // NON-ADDER：7 條管制線（用 DB 帶值 AVG1STD/AVG_1STD/AVG2STD/AVG_2STD/UCL/LCL/XBAR）
                const avg1=pts.map(p=>p.avg1==null?null:Number(p.avg1));   // +1σ
                const avgn1=pts.map(p=>p.avgn1==null?null:Number(p.avgn1));// -1σ
                const avg2=pts.map(p=>p.avg2==null?null:Number(p.avg2));   // +2σ
                const avgn2=pts.map(p=>p.avgn2==null?null:Number(p.avgn2));// -2σ
                const line=(label,data,color,dash)=>({label,data,borderColor:color,borderDash:dash,fill:false,pointRadius:0,borderWidth:1.2,spanGaps:true});
                datasets=[meanDs,
                    line('UCL',ucl,'red',[4,2]),
                    line('+2σ',avg2,'orange',[6,2]),
                    line('+1σ',avg1,'#1976d2',[2,2]),
                    line('XBAR (CL)',cl,'#0f766e',[0,0]),
                    line('-1σ',avgn1,'#1976d2',[2,2]),
                    line('-2σ',avgn2,'orange',[6,2]),
                    line('LCL',lcl,'red',[4,2])
                ];
            }else{
                // ADDER：MEAN_VALUE/UCL/XBAR(CL)/+1σ/+2σ（單側）
                const p1=pts.map(p=>(p.xbar==null||p.sigma==null)?null:Number(p.xbar)+Number(p.sigma));
                const p2=pts.map(p=>(p.xbar==null||p.sigma==null)?null:Number(p.xbar)+2*Number(p.sigma));
                datasets=[meanDs,
                    {label:'UCL',data:ucl,borderColor:'red',borderDash:[4,2],fill:false,pointRadius:0,borderWidth:1.5,spanGaps:true},
                    {label:'XBAR (CL)',data:cl,borderColor:'#0f766e',fill:false,pointRadius:0,borderWidth:1.5,spanGaps:true},
                    {label:'+1σ (XBAR+σ)',data:p1,borderColor:'#1976d2',borderDash:[2,2],fill:false,pointRadius:0,borderWidth:1,spanGaps:true},
                    {label:'+2σ (XBAR+2σ)',data:p2,borderColor:'orange',borderDash:[6,2],fill:false,pointRadius:0,borderWidth:1,spanGaps:true}
                ];
            }
            const inst=new Chart(canvas.getContext('2d'),{
                type:'line',
                data:{labels,datasets},
                options:{animation:false,responsive:true,maintainAspectRatio:false,
                    layout:{padding:{top:4}},
                    plugins:{
                        legend:{display:true,position:'top',align:'end',labels:{usePointStyle:true,pointStyle:'line',boxWidth:26,boxHeight:8,padding:8,font:{size:9,weight:'700'}}},
                        tooltip:{callbacks:{label:c=>{
                            if(c.dataset.label==='MEAN_VALUE'){const rv=meanRaw[c.dataIndex];return 'MEAN_VALUE: '+(rv==null?'-':rv)+(overTop[c.dataIndex]?' (>上限)':(underBot[c.dataIndex]?' (<下限)':''));}
                            return c.dataset.label+': '+c.formattedValue;
                        }}}
                    },
                    scales:{
                        x:{ticks:{font:{size:8},maxRotation:90,minRotation:90,autoSkip:true,maxTicksLimit:14}},
                        y:yScale
                    }
                }
            });
            sparkInstances.push(inst);
        }

        // 畫 Preview/Chart 縮圖（Chart.js，資料來自 op=chartdata；ADDER 與 NON-ADDER 皆畫）
        async function hydratePreviews(picked){
            sparkInstances.forEach(c=>{try{c.destroy();}catch(e){}});sparkInstances=[];
            const sparks=[...document.querySelectorAll('#adderChartDetail .npw-spark[data-cid], #nonAdderChartDetail .npw-spark[data-cid]')];
            const cids=[...new Set(sparks.map(e=>e.getAttribute('data-cid')).filter(Boolean))];
            if(!cids.length)return;
            const start=startTuesdayFor(picked);
            const days=[];for(let i=0;i<7;i++){const d=new Date(start.getFullYear(),start.getMonth(),start.getDate());d.setDate(start.getDate()+i);days.push(fmtYMDDash(d));}
            const weekEnd=new Date(start.getFullYear(),start.getMonth(),start.getDate());weekEnd.setDate(start.getDate()+6);
            let series={};
            try{
                const qs=new URLSearchParams({op:'chartdata',cids:cids.join(','),end:fmtYMDDash(weekEnd),days:'60'});
                const res=await fetch(PAGE+'?'+qs.toString(),{cache:'no-store'});
                const data=await res.json();
                if(data.ok)series=data.series||{};
            }catch(e){console.error(e);}
            sparks.forEach(el=>{
                const cid=el.getAttribute('data-cid');
                const block=el.getAttribute('data-block');
                const opts={block:block==='A'?'A':'N',uclLclPct:block==='A'?YBOUND_PCT:YBOUND_PCT_NON};
                drawSpark(el.querySelector('canvas'),series[cid]||[],days,cid,opts);
            });
        }

        // 共用：以併發方式對一組節點查 MAP 代理，再交給 apply 回填
        // extraQuery：額外附加在 URL 後（如 profile 的 &keyword=RAW）
        function mapThumbHtml(imgUrl,alt){
            return `<a href="openie:${encodeURIComponent(imgUrl)}" target="_blank" rel="noopener noreferrer" title="Open ${alt} (IE)">`
                + `<img class="adder-map-thumb" src="${escapeHtml(imgUrl)}" alt="${alt}" loading="lazy" /></a>`;
        }
        // NON-ADDER Profile 縮圖：點擊開啟 Wafer Match Tool（對角度）。
        // side/chamber/offset 由 CHART_NAME 推導（wmOpenFromProfile）。
        function profileThumbHtml(imgUrl,tool,port,cname){
            return `<a href="javascript:void(0)" title="點擊對角度（Wafer Match）" `
                + `onclick="wmOpenFromProfile(this)" data-img="${escapeHtml(imgUrl)}" `
                + `data-tool="${escapeHtml(tool||'')}" data-port="${escapeHtml(port||'')}" data-cname="${escapeHtml(cname||'')}">`
                + `<img class="adder-map-thumb" src="${escapeHtml(imgUrl)}" alt="Profile RAW" loading="lazy" /></a>`;
        }
        // ADDER MAP 縮圖：點擊開啟 Wafer Match Tool（對角度），把此 map 當 wafer 貼上並轉到對好的角度。
        // tool/port/cname 來自該列 data-wm-*，用來推導 mode/CASS/side/station。
        function adderMapThumbHtml(imgUrl,tool,port,cname){
            return `<a href="javascript:void(0)" title="點擊對角度（Wafer Match）" `
                + `onclick="wmOpenFromMap(this)" data-img="${escapeHtml(imgUrl)}" `
                + `data-tool="${escapeHtml(tool||'')}" data-port="${escapeHtml(port||'')}" data-cname="${escapeHtml(cname||'')}">`
                + `<img class="adder-map-thumb" src="${escapeHtml(imgUrl)}" alt="ADDER MAP" loading="lazy" /></a>`;
        }

        // ===== Map/Profile：捲到才載入 + 去重 + 快取 + 限流 =====
        const MAP_CONC = 3;                 // 對目標伺服器的最大同時請求數
        let _mapActive = 0; const _mapQueue = [];
        function _mapSchedule(fn){ return new Promise(res=>{ _mapQueue.push({fn,res}); _mapPump(); }); }
        function _mapPump(){
            while(_mapActive<MAP_CONC && _mapQueue.length){
                const job=_mapQueue.shift(); _mapActive++;
                Promise.resolve().then(job.fn).then(r=>{_mapActive--;job.res(r);_mapPump();},()=>{_mapActive--;job.res(null);_mapPump();});
            }
        }
        const _enc=encodeURIComponent;
        const _proxyCache={};   // SpcMapInfoProxy 結果（PRE/ADDER/MeasurePU 共用）
        const _profileCache={}; // op=profileimg 結果
        function fetchProxy(site,uchartId,chartSeq,pv){
            const key=site+'|'+uchartId+'|'+chartSeq+'|'+pv;
            if(_proxyCache[key])return _proxyCache[key];
            const url=MAP_PROXY+`?site=${_enc(site)}&uchart_id=${_enc(uchartId)}&chart_seq=${_enc(chartSeq)}&PointValue=${_enc(pv!==''?pv:'10')}`;
            _proxyCache[key]=_mapSchedule(()=>fetch(url,{credentials:'include'}).then(r=>r.ok?r.json():null).catch(()=>null));
            return _proxyCache[key];
        }
        function fetchProfile(site,cid,seq,pv,wafer){
            const key=site+'|'+cid+'|'+seq+'|'+pv+'|'+wafer;
            if(_profileCache[key])return _profileCache[key];
            const u=PAGE+'?op=profileimg&chartId='+_enc(cid)+'&chartSeq='+_enc(seq)+'&pointValue='+_enc(pv)+'&site='+_enc(site)+'&wafer='+_enc(wafer);
            _profileCache[key]=_mapSchedule(()=>fetch(u,{cache:'no-store'}).then(r=>r.ok?r.json():null).catch(()=>null));
            return _profileCache[key];
        }

        function applyProxy(el,d){
            if(el.classList.contains('map-info')){
                if(!d){el.textContent=(el.textContent&&el.textContent!=='...')?el.textContent:'-';return;}
                el.style.color='#111';
                el.textContent=d.measurePU?parseMeasurePu(d.measurePU):((el.textContent&&el.textContent!=='...')?el.textContent:'-');
            }else if(el.classList.contains('pre-map')){
                el.innerHTML=(d&&d.preMapImgUrl)?mapThumbHtml(String(d.preMapImgUrl),'PRE MAP'):'-';
            }else if(el.classList.contains('adder-map')){
                el.innerHTML=(d&&d.adderMapImgUrl)?adderMapThumbHtml(String(d.adderMapImgUrl),el.getAttribute('data-wm-tool'),el.getAttribute('data-wm-port'),el.getAttribute('data-wm-cname')):'-';
            }
        }
        async function hydrateOne(el){
            if(el.dataset.hydrated)return; el.dataset.hydrated='1';
            const site=el.getAttribute('data-site')||'12AP58';
            if(el.classList.contains('profile-img')){
                const cid=el.getAttribute('data-cid')||'',seq=el.getAttribute('data-seq')||'',pv=el.getAttribute('data-pv')||'',wafer=el.getAttribute('data-wafer')||'';
                if(!cid||!seq){el.textContent='-';return;}
                const d=await fetchProfile(site,cid,seq,pv,wafer);
                if(d&&d.ok&&d.imgUrl)el.innerHTML=profileThumbHtml(String(d.imgUrl),el.getAttribute('data-wm-tool'),el.getAttribute('data-wm-port'),el.getAttribute('data-wm-cname')); else el.textContent='-';
            }else{
                const uchartId=el.getAttribute('data-uchart-id')||'',chartSeq=el.getAttribute('data-chart-seq')||'',pv=el.getAttribute('data-point-value')||'';
                if(!chartSeq){el.textContent='-';return;}
                const d=await fetchProxy(site,uchartId,chartSeq,pv);
                applyProxy(el,(d&&d.ok)?d:null);
            }
        }
        let _mapObserver=null;
        function setupLazyMaps(){
            const els=[...document.querySelectorAll('#adderChartDetail .map-info, #adderChartDetail .pre-map, #adderChartDetail .adder-map, #nonAdderChartDetail .map-info, #nonAdderChartDetail .profile-img')];
            if(_mapObserver)_mapObserver.disconnect();
            if(!('IntersectionObserver' in window)){ els.forEach(hydrateOne); return; } // 後備：一次載入
            _mapObserver=new IntersectionObserver((entries)=>{
                entries.forEach(en=>{ if(en.isIntersecting){ _mapObserver.unobserve(en.target); hydrateOne(en.target); } });
            },{rootMargin:'250px'});
            els.forEach(el=>_mapObserver.observe(el));
        }

        function renderInlineChartDetails(picked){
            const a=document.getElementById('adderChartDetail');
            const n=document.getElementById('nonAdderChartDetail');
            if(a)a.innerHTML=buildInlineChartDetailHtml(picked,true);
            if(n)n.innerHTML=buildInlineChartDetailHtml(picked,false);
            hydratePreviews(picked);  // Chart.js 趨勢縮圖（chartdata 單次批次查詢）
            setupLazyMaps();          // PRE/ADDER/Profile/MeasurePU：捲到才載入+去重+快取+限流
        }

        // ===== 初始化 =====
        (function init(){
            const input=document.getElementById('pickDate');
            const weekHint=document.getElementById('weekHint');
            function updateWeekHint(d){weekHint.textContent='W'+getWeekNumber(startTuesdayFor(d));}

            const today=new Date();
            input.value=toISODateLocal(today);
            setHeadersByPickedDate(today);
            updateWeekHint(today);

            const dcDate=document.getElementById('dcDate');
            const dcWeek=document.getElementById('dcWeek');
            // 報表日期選擇器與作業區週別選擇器同步同一週
            function syncWeekControls(picked){
                const iso=toISODateLocal(picked);
                if(input.value!==iso)input.value=iso;
                if(dcDate&&dcDate.value!==iso)dcDate.value=iso;
                if(dcWeek){const s=startTuesdayFor(picked);const e=new Date(s.getFullYear(),s.getMonth(),s.getDate()+6);dcWeek.textContent='W'+getWeekNumber(s)+'（'+fmtMD(s)+'~'+fmtMD(e)+'）';}
            }

            async function reload(picked){
                setHeadersByPickedDate(picked);
                updateWeekHint(picked);
                syncWeekControls(picked);
                _portsLoading=true;  // 主表渲染時 Port 欄先顯示 ...（查詢在渲染後才發出）
                try{await loadFromDb(picked);refreshTables(picked);}catch(e){/* 已顯示 */}
                // Port 跨庫查詢等主表渲染完才啟動：即使伺服器將同一使用者的
                // 請求序列化（ASP.NET session 鎖），主載入也不會排在慢查詢後面
                loadPorts(picked);
            }

            const calBtn=document.getElementById('calBtn');
            if(calBtn)calBtn.addEventListener('click',()=>{
                if(typeof input.showPicker==='function'){try{input.showPicker();return;}catch(e){}}
                input.focus();
            });

            document.getElementById('reloadBtn').addEventListener('click',()=>{
                const picked=input.value?new Date(input.value+'T00:00:00'):new Date();
                reload(picked);
            });
            input.addEventListener('change',()=>{
                if(!input.value)return;
                reload(new Date(input.value+'T00:00:00'));
            });

            // 作業區週別選擇
            const curWeek=()=>{const v=(dcDate&&dcDate.value)||input.value;return v?new Date(v+'T00:00:00'):new Date();};
            if(dcDate)dcDate.addEventListener('change',()=>{if(dcDate.value)reload(new Date(dcDate.value+'T00:00:00'));});
            const dcPrev=document.getElementById('dcPrev'),dcNext=document.getElementById('dcNext');
            if(dcPrev)dcPrev.addEventListener('click',()=>{const d=curWeek();d.setDate(d.getDate()-7);reload(d);});
            if(dcNext)dcNext.addEventListener('click',()=>{const d=curWeek();d.setDate(d.getDate()+7);reload(d);});

            // 切到作業區時重抓共用勾選狀態（看別人最新的勾選）
            const dcTab=document.querySelector('.seg-btn[data-sec="downchart"]');
            if(dcTab)dcTab.addEventListener('click',()=>loadSchedChecksServer());

            // ===== 齒輪：Weekly Target Count 設定 =====
            const curPicked=()=>input.value?new Date(input.value+'T00:00:00'):new Date();
            const redrawTargets=()=>{try{if(_lastStats)refreshTables(curPicked());}catch(e){}};
            async function loadTargetCfg(){
                try{const r=await fetch(PAGE+'?op=iautoshared&name=alarm_targets.json',{cache:'no-store'});const d=await r.json();
                    if(!d||!d.ok||!d.text)return;const o=JSON.parse(d.text);
                    if(o&&typeof o==='object'){_targetCfg={adder:o.adder||{},nonAdder:o.nonAdder||{},by:o.by||'',at:o.at||''};redrawTargets();}
                }catch(e){}
            }
            (function(){
                const modal=document.getElementById('targetCfgModal'),tbl=document.getElementById('targetCfgTable'),err=document.getElementById('targetCfgErr'),info=document.getElementById('targetCfgInfo');
                const btn=document.getElementById('targetCfgBtn');if(!modal||!btn)return;
                const ents=()=>Array.from(document.querySelectorAll('#tblAdder tbody tr[data-entity]')).map(tr=>tr.getAttribute('data-entity'));
                const fill=useDefault=>{
                    tbl.innerHTML='<tr><th>Entity</th><th>ADDER</th><th>NON-ADDER</th></tr>'+ents().map(e=>'<tr><td class="ent">'+escapeHtml(e)+'</td>'
                        +[true,false].map(a=>'<td><input type="number" min="0" step="1" data-ent="'+escapeHtml(e)+'" data-adder="'+(a?'1':'0')+'" value="'+(useDefault?getWeeklyTargetDefault(e,a):getWeeklyTargetCount(e,a))+'" title="預設 '+getWeeklyTargetDefault(e,a)+'"></td>').join('')+'</tr>').join('');
                };
                btn.addEventListener('click',async()=>{err.textContent='';await loadTargetCfg();fill(false);
                    info.textContent=_targetCfg.at?('上次修改：'+(_targetCfg.by||'')+'　'+_targetCfg.at):'目前使用程式內建的預設值';modal.hidden=false;});
                document.getElementById('targetCfgCancel').addEventListener('click',()=>{modal.hidden=true;});
                document.getElementById('targetCfgReset').addEventListener('click',()=>{fill(true);});
                modal.addEventListener('click',e=>{if(e.target===modal)modal.hidden=true;});
                document.getElementById('targetCfgSave').addEventListener('click',async()=>{
                    err.textContent='';
                    const cfg={adder:Object.assign({},_targetCfg.adder),nonAdder:Object.assign({},_targetCfg.nonAdder)};let bad='';
                    tbl.querySelectorAll('input[data-ent]').forEach(i=>{const v=String(i.value).trim(),n=Number(v);
                        if(v===''||!isFinite(n)||n<0||Math.floor(n)!==n){bad=i.getAttribute('data-ent');return;}
                        (i.getAttribute('data-adder')==='1'?cfg.adder:cfg.nonAdder)[i.getAttribute('data-ent')]=n;});
                    if(bad){err.textContent=bad+' 的 target 要填 0 以上的整數';return;}
                    const by=(typeof ensureUser==='function'?ensureUser():'')||'';const now=new Date();
                    cfg.by=by;cfg.at=fmtYMDDash(now)+' '+String(now.getHours()).padStart(2,'0')+':'+String(now.getMinutes()).padStart(2,'0');
                    try{const r=await fetch(PAGE+'?op=iautoshared',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({name:'alarm_targets.json',text:JSON.stringify(cfg)})});
                        const d=await r.json();if(!r.ok||!d.ok)throw new Error((d&&d.error)||('HTTP '+r.status));
                        _targetCfg=cfg;modal.hidden=true;redrawTargets();
                    }catch(e){err.textContent='儲存失敗：'+e.message+'（伺服器的 NPW_Alarm.aspx.cs 要一起更新）';}
                });
            })();

            reload(today);
            loadTargetCfg();
            loadSchedChecksServer(); // 載入共用勾選狀態，完成後會重繪排程
            // 多人即時同步：作業區開著時每 30 秒重抓一次別人的勾選（分頁在背景時不抓）
            setInterval(()=>{
                const sec=document.getElementById('sec-downchart');
                if(!document.hidden&&sec&&!sec.hidden)loadSchedChecksServer();
            },30000);
        })();
    })();
    </script>

    <!-- ============================================================
         對角度（Wafer Match）：點 ADDER_map 時彈窗，iframe 載入 WaferMatch.html
         並以推導出的 mode/CASS/side/station + 該 map 圖自動帶入。
         ============================================================ -->
    <div id="wmatchModal" style="display:none;position:fixed;z-index:1200;left:0;top:0;width:100%;height:100%;background:rgba(0,0,0,0.6);">
        <div style="position:absolute;left:50%;top:50%;transform:translate(-50%,-50%);width:96vw;height:92vh;background:#fff;border-radius:10px;box-shadow:0 20px 60px rgba(0,0,0,0.4);overflow:hidden;">
            <div style="display:flex;align-items:center;justify-content:space-between;padding:8px 14px;background:#1976d2;color:#fff;">
                <span id="wmatchTitle" style="font-weight:700;font-size:14px;">對角度 · Wafer Match</span>
                <span onclick="wmClose()" style="cursor:pointer;font-size:24px;line-height:1;">&times;</span>
            </div>
            <iframe id="wmatchFrame" title="Wafer Match Tool" style="border:0;width:100%;height:calc(100% - 40px);" src="about:blank"></iframe>
        </div>
    </div>
    <script>
        // 由 ADDER_map 縮圖 onclick 呼叫（全域）。從 data-* 推導對角度參數並開啟 iframe。
        function wmMode(entity, bnum){
            entity=String(entity||'').toUpperCase();
            const n=parseInt(bnum,10);
            if(entity==='NISACVD'){
                if((n>=1&&n<=5)||(n>=9&&n<=14))return 'FI5.X';
                if(n>=6&&n<=8)return 'FI6.4';
            }else if(entity==='SACVD'){
                if((n>=1&&n<=5)||n===7)return 'FI5.X';
                if(n===6||(n>=8&&n<=12)||n===81)return 'FI6.4';
            }
            return 'FI5.X';  // 未列入者的預設
        }
        function wmDeriveParams(tool, portStr, cname){
            const m=String(tool||'').toUpperCase().match(/(NISACVD|SACVD)-B(\d+)\s*([A-Z]*)/);
            if(!m)return null;
            const entity=m[1], bnum=m[2], letter=m[3]||'';
            const mode=wmMode(entity,bnum);
            const firstPort=(String(portStr||'').split(',')[0]||'').trim();
            const pnum=parseInt(firstPort,10);
            const cass=(pnum>=1&&pnum<=4)?String.fromCharCode(64+pnum):'A';  // 1->A..4->D
            const side=/W2/i.test(String(cname||''))?'S2':'S1';              // W1->S1, W2->S2
            // 尾碼可含多個 chamber 字母（如 CB = CHC+CHB、CA = CHC+CHA），
            // 每個字母都要對位置；無字母(XFER NG) -> LL
            const stMap={A:'CHA',B:'CHB',C:'CHC'};
            const parts=[];
            for(const ch of letter){ if(stMap[ch]) parts.push(stMap[ch]); }
            const station=parts.length?parts.join('+'):'LL';
            return {mode, cass, side, station, entity, bnum, letter};
        }
        function wmOpenFromMap(a){
            const img=a.getAttribute('data-img')||'';
            // Port 為背景載入，可能晚於 map 縮圖出現：以點擊當下該列 Port 欄的值為準
            let port=a.getAttribute('data-port')||'';
            try{
                const tr=a.closest('tr');
                const pc=tr&&tr.querySelector('td.port-cell');
                const t=pc?pc.textContent.trim():'';
                if(t&&t!=='...')port=t;
            }catch(e){}
            const p=wmDeriveParams(a.getAttribute('data-tool'), port, a.getAttribute('data-cname'));
            if(!p){ alert('無法從 Tool_name / Port / CHART_NAME 推導對角度參數'); return; }
            const qs='mode='+encodeURIComponent(p.mode)+'&cass='+encodeURIComponent(p.cass)
                    +'&side='+encodeURIComponent(p.side)+'&station='+encodeURIComponent(p.station)
                    +'&offset=0&img='+encodeURIComponent(img);
            document.getElementById('wmatchTitle').textContent=
                `對角度 · ${p.entity}-B${p.bnum}${p.letter}｜${p.mode}｜CASS ${p.cass}｜${p.side}｜${p.station}`;
            document.getElementById('wmatchFrame').src='WaferMatch.html?'+qs;
            document.getElementById('wmatchModal').style.display='block';
        }
        // NON-ADDER Profile 對角度：side / chamber / offset 由 CHART_NAME 推導
        //   side/chamber：名稱中 dash 分隔、形如 AC2/BC2/B2 的段落 ——
        //     字母=chamber（可多個，A/B/C -> CHA/CHB/CHC），尾數 1/2 -> S1/S2
        //   offset：含 HTN430D4 -> 300；符合 HTN%D1（%萬用）-> 0；其他 -> 180
        //   mode/CASS 與 ADDER 相同（Tool_name 對照表 / Port 1~4 -> A~D）
        function wmDeriveProfileParams(tool, portStr, cname){
            const m=String(tool||'').toUpperCase().match(/(NISACVD|SACVD)-B(\d+)/);
            if(!m)return null;
            const entity=m[1], bnum=m[2];
            const mode=wmMode(entity,bnum);
            const firstPort=(String(portStr||'').split(',')[0]||'').trim();
            const pnum=parseInt(firstPort,10);
            const cass=(pnum>=1&&pnum<=4)?String.fromCharCode(64+pnum):'A';
            const name=String(cname||'').toUpperCase();
            let side='S1', station='LL';
            const seg=name.split('-').find(s=>/^[ABC]{1,3}[12]$/.test(s));
            if(seg){
                const letters=seg.slice(0,-1), digit=seg.slice(-1);
                side=(digit==='2')?'S2':'S1';
                const stMap={A:'CHA',B:'CHB',C:'CHC'};
                const parts=[];
                for(const ch of letters){ if(stMap[ch]) parts.push(stMap[ch]); }
                if(parts.length)station=parts.join('+');
            }
            let offset=180;
            if(name.indexOf('HTN430D4')>=0)offset=300;
            else if(/HTN[A-Z0-9_]*D1(?![0-9])/.test(name))offset=0;
            return {mode, cass, side, station, offset, entity, bnum};
        }
        function wmOpenFromProfile(a){
            const img=a.getAttribute('data-img')||'';
            // Port 為背景載入，可能晚於縮圖出現：以點擊當下該列 Port 欄的值為準
            let port=a.getAttribute('data-port')||'';
            try{
                const tr=a.closest('tr');
                const pc=tr&&tr.querySelector('td.port-cell');
                const t=pc?pc.textContent.trim():'';
                if(t&&t!=='...')port=t;
            }catch(e){}
            const p=wmDeriveProfileParams(a.getAttribute('data-tool'), port, a.getAttribute('data-cname'));
            if(!p){ alert('無法從 Tool_name / Port / CHART_NAME 推導對角度參數'); return; }
            const qs='mode='+encodeURIComponent(p.mode)+'&cass='+encodeURIComponent(p.cass)
                    +'&side='+encodeURIComponent(p.side)+'&station='+encodeURIComponent(p.station)
                    +'&offset='+encodeURIComponent(p.offset)+'&img='+encodeURIComponent(img);
            document.getElementById('wmatchTitle').textContent=
                `對角度 · ${p.entity}-B${p.bnum}｜${p.mode}｜CASS ${p.cass}｜${p.side}｜${p.station}｜offset ${p.offset}°`;
            document.getElementById('wmatchFrame').src='WaferMatch.html?'+qs;
            document.getElementById('wmatchModal').style.display='block';
        }
        function wmClose(){
            document.getElementById('wmatchModal').style.display='none';
            document.getElementById('wmatchFrame').src='about:blank';  // 停止 iframe、釋放
        }
        document.getElementById('wmatchModal').addEventListener('click', function(e){ if(e.target===this) wmClose(); });
        document.addEventListener('keydown', function(e){ if(e.key==='Escape') wmClose(); });
    </script>

    <!-- ============================================================
         AI chat widget
         ============================================================ -->
    <button id="aiBubble" type="button" title="AI 助理">AI</button>
    <div id="aiPanel" hidden>
        <div class="ai-sidebar">
            <button type="button" id="aiNewChat" class="ai-new-btn">+ 新聊天</button>
            <div id="aiSessionList" class="ai-sess-list"></div>
        </div>
        <div class="ai-main">
            <div class="ai-head">
                <input type="text" id="aiTitle" class="ai-title-input" placeholder="對話標題" />
                <button type="button" id="aiClose" title="關閉">×</button>
            </div>
            <div id="aiMessages" class="ai-msgs"></div>
            <div id="aiPreview" class="ai-preview" hidden>
                <img id="aiPreviewImg" alt="附加圖片" />
                <span class="ai-prev-meta" id="aiPreviewMeta"></span>
                <button type="button" class="ai-prev-remove" id="aiPreviewRemove">移除</button>
            </div>
            <div class="ai-input-wrap">
                <button type="button" id="aiAttach" class="ai-icon-btn" title="附加圖片">
                    <svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M21.44 11.05l-9.19 9.19a6 6 0 0 1-8.49-8.49l9.19-9.19a4 4 0 0 1 5.66 5.66l-9.2 9.19a2 2 0 0 1-2.83-2.83l8.49-8.48"/>
                    </svg>
                </button>
                <input type="file" id="aiFile" accept="image/*" hidden />
                <textarea id="aiInput" placeholder="輸入問題,Enter 送出,Shift+Enter 換行" rows="2"></textarea>
                <button type="button" id="aiSend">送出</button>
            </div>
        </div>
    </div>

    <script>
        // ============================================================
        //  AI Chat Widget -- talks to NPW_Alarm.aspx?op=chat (no auth).
        // ============================================================
        (function () {
            const PROXY_URL = (location.pathname.split('/').pop() || 'NPW_Alarm.aspx') + '?op=chat';
            const STORAGE_KEY = 'webTemplateLite.aiSessions';
            const ACTIVE_KEY  = 'webTemplateLite.aiActiveId';

            const $ = id => document.getElementById(id);
            const bubble = $('aiBubble'), panel = $('aiPanel'), closeBtn = $('aiClose');
            const msgs = $('aiMessages'), input = $('aiInput'), sendBtn = $('aiSend');
            const attachBtn = $('aiAttach'), fileInput = $('aiFile');
            const previewBox = $('aiPreview'), previewImg = $('aiPreviewImg');
            const previewMeta = $('aiPreviewMeta'), previewRemove = $('aiPreviewRemove');
            const newChatBtn = $('aiNewChat'), sessionListEl = $('aiSessionList');
            const titleInput = $('aiTitle');

            let sessions = [], activeId = null, busy = false, attachedImage = null;

            // ---- Overlay for image zoom ----
            let overlay = null;
            function openOverlay(src) {
                closeOverlay();
                overlay = document.createElement('div');
                overlay.className = 'img-overlay';
                const img = document.createElement('img');
                const sizeIt = () => {
                    const nw = img.naturalWidth, nh = img.naturalHeight;
                    if (!nw || !nh) return;
                    const s = Math.min(2, innerWidth*0.95/nw, innerHeight*0.95/nh);
                    img.style.width  = (nw*s) + 'px';
                    img.style.height = (nh*s) + 'px';
                };
                img.onload = sizeIt; img.src = src; if (img.complete) sizeIt();
                overlay.appendChild(img);
                overlay.addEventListener('click', closeOverlay);
                document.body.appendChild(overlay);
            }
            function closeOverlay() { if (overlay && overlay.parentNode) overlay.parentNode.removeChild(overlay); overlay = null; }
            document.addEventListener('keydown', e => { if (e.key === 'Escape') closeOverlay(); });

            // ---- Sessions ----
            function uid() { return 'sess-' + Date.now() + '-' + Math.random().toString(36).slice(2, 6); }
            function loadSessions() {
                try { sessions = JSON.parse(localStorage.getItem(STORAGE_KEY) || '[]'); activeId = localStorage.getItem(ACTIVE_KEY) || null; }
                catch (e) { sessions = []; activeId = null; }
                if (!Array.isArray(sessions)) sessions = [];
                if (sessions.length === 0) createSession(false);
                else if (!sessions.find(s => s.id === activeId)) activeId = sessions[0].id;
            }
            function saveSessions() {
                try { localStorage.setItem(STORAGE_KEY, JSON.stringify(sessions)); if (activeId) localStorage.setItem(ACTIVE_KEY, activeId); }
                catch (e) {}
            }
            function getActive() { return sessions.find(s => s.id === activeId); }
            function createSession(rerender) {
                const s = { id: uid(), title: '新對話', tags: [], history: [], createdAt: Date.now() };
                sessions.unshift(s); activeId = s.id;
                saveSessions();
                if (rerender !== false) { renderSessionList(); renderActiveSession(); clearAttachment(); input.focus(); }
            }
            function switchSession(id) { if (busy) return; activeId = id; saveSessions(); renderSessionList(); renderActiveSession(); clearAttachment(); }
            function deleteSession(id) {
                if (busy) return;
                const s = sessions.find(x => x.id === id);
                if (!s) return;
                if (!confirm('刪除「' + (s.title || '新對話') + '」?')) return;
                sessions = sessions.filter(x => x.id !== id);
                if (activeId === id) activeId = sessions.length > 0 ? sessions[0].id : null;
                if (sessions.length === 0) createSession(false);
                saveSessions(); renderSessionList(); renderActiveSession();
            }
            function maybeAutoTitle(s, text) {
                if (s.title === '新對話' && text) {
                    const t = text.replace(/\s+/g, ' ').trim();
                    s.title = t.length > 26 ? t.slice(0, 26) + '...' : t;
                    titleInput.value = s.title;
                }
            }

            // ---- Render ----
            function renderSessionList() {
                sessionListEl.innerHTML = '';
                sessions.forEach(s => {
                    const item = document.createElement('div');
                    item.className = 'ai-sess' + (s.id === activeId ? ' active' : '');
                    const t = document.createElement('div'); t.className = 'ai-sess-title'; t.textContent = s.title || '新對話';
                    item.appendChild(t);
                    const del = document.createElement('button'); del.type = 'button'; del.className = 'ai-sess-del'; del.textContent = '×';
                    del.addEventListener('click', e => { e.stopPropagation(); deleteSession(s.id); });
                    item.appendChild(del);
                    item.addEventListener('click', () => switchSession(s.id));
                    sessionListEl.appendChild(item);
                });
            }
            function renderActiveSession() {
                const s = getActive();
                msgs.innerHTML = '';
                if (!s) return;
                titleInput.value = s.title || '';
                if (s.history.length === 0) appendMessage('assistant', '你好,有什麼可以幫你的?');
                else s.history.forEach(m => {
                    if (m.role === 'user') {
                        if (Array.isArray(m.content)) {
                            const t = (m.content.find(p => p.type === 'text') || {}).text || '';
                            const u = (m.content.find(p => p.type === 'image_url') || {}).image_url;
                            appendUserMessage(t, u ? u.url : null);
                        } else appendUserMessage(m.content, null);
                    } else if (m.role === 'assistant') appendMessage('assistant', m.content);
                });
            }
            function appendMessage(role, text, cls) {
                const div = document.createElement('div');
                div.className = 'ai-msg ' + (cls || role); div.textContent = text;
                msgs.appendChild(div); msgs.scrollTop = msgs.scrollHeight; return div;
            }
            function appendUserMessage(text, imgUrl) {
                const div = document.createElement('div'); div.className = 'ai-msg user';
                if (text) { const t = document.createElement('div'); t.textContent = text; div.appendChild(t); }
                if (imgUrl) {
                    const im = document.createElement('img'); im.className = 'ai-msg-img'; im.src = imgUrl;
                    im.addEventListener('click', () => openOverlay(imgUrl));
                    div.appendChild(im);
                }
                msgs.appendChild(div); msgs.scrollTop = msgs.scrollHeight; return div;
            }
            function appendTyping() {
                const div = document.createElement('div'); div.className = 'ai-msg typing';
                div.innerHTML = '<span class="dot"></span><span class="dot"></span><span class="dot"></span>';
                msgs.appendChild(div); msgs.scrollTop = msgs.scrollHeight; return div;
            }

            titleInput.addEventListener('blur', () => {
                const s = getActive(); if (!s) return;
                const v = titleInput.value.trim() || '新對話';
                if (v !== s.title) { s.title = v; saveSessions(); renderSessionList(); }
            });
            titleInput.addEventListener('keydown', e => { if (e.key === 'Enter') { e.preventDefault(); titleInput.blur(); } });

            function open() { panel.hidden = false; bubble.classList.add('open'); renderSessionList(); renderActiveSession(); setTimeout(() => input.focus(), 0); }
            function close() { panel.hidden = true; bubble.classList.remove('open'); }
            bubble.addEventListener('click', () => panel.hidden ? open() : close());
            closeBtn.addEventListener('click', close);
            newChatBtn.addEventListener('click', () => { if (!busy) createSession(true); });

            // ---- Image attach ----
            function downsizeImage(dataUrl) {
                return new Promise(resolve => {
                    const img = new Image();
                    img.onload = () => {
                        const MAX = 1024; const longest = Math.max(img.width, img.height);
                        if (longest <= MAX) return resolve(dataUrl);
                        const ratio = MAX / longest;
                        const w = Math.round(img.width * ratio), h = Math.round(img.height * ratio);
                        const c = document.createElement('canvas'); c.width = w; c.height = h;
                        c.getContext('2d').drawImage(img, 0, 0, w, h);
                        try { resolve(c.toDataURL('image/jpeg', 0.85)); } catch (e) { resolve(dataUrl); }
                    };
                    img.onerror = () => resolve(dataUrl);
                    img.src = dataUrl;
                });
            }
            function approxKB(dataUrl) {
                const i = dataUrl.indexOf(',');
                const b64 = i >= 0 ? dataUrl.slice(i + 1) : dataUrl;
                return Math.round((b64.length * 3 / 4) / 1024);
            }
            function setAttachedFromFile(file) {
                if (!file || !file.type || file.type.indexOf('image/') !== 0) return;
                if (file.size > 20*1024*1024) { alert('圖片太大 (>20MB)'); return; }
                const reader = new FileReader();
                reader.onload = async () => {
                    const small = await downsizeImage(reader.result);
                    attachedImage = small;
                    previewImg.src = small;
                    previewMeta.textContent = '已附圖 (' + approxKB(small) + ' KB)';
                    previewBox.hidden = false;
                    input.focus();
                };
                reader.readAsDataURL(file);
            }
            function clearAttachment() { attachedImage = null; previewBox.hidden = true; previewImg.removeAttribute('src'); previewMeta.textContent = ''; }
            attachBtn.addEventListener('click', () => fileInput.click());
            fileInput.addEventListener('change', () => { const f = fileInput.files && fileInput.files[0]; fileInput.value = ''; if (f) setAttachedFromFile(f); });
            previewRemove.addEventListener('click', clearAttachment);
            previewImg.addEventListener('click', () => { if (previewImg.src) openOverlay(previewImg.src); });
            input.addEventListener('paste', ev => {
                const items = (ev.clipboardData && ev.clipboardData.items) || [];
                for (const it of items) {
                    if (it.kind === 'file' && it.type && it.type.indexOf('image/') === 0) {
                        const blob = it.getAsFile();
                        if (blob) { ev.preventDefault(); setAttachedFromFile(blob); return; }
                    }
                }
            });

            // ---- Send ----
            async function send() {
                if (busy) return;
                const text = input.value.trim();
                const img = attachedImage;
                if (!text && !img) return;
                const s = getActive(); if (!s) return;

                let userContent, displayText = text;
                if (img) {
                    if (!displayText) displayText = '請看這張圖';
                    userContent = [
                        { type: 'text', text: displayText },
                        { type: 'image_url', image_url: { url: img } }
                    ];
                } else { userContent = text; }

                input.value = '';
                clearAttachment();
                if (s.history.length === 0) maybeAutoTitle(s, displayText);
                appendUserMessage(displayText, img);
                s.history.push({ role: 'user', content: userContent });
                saveSessions(); renderSessionList();
                busy = true; sendBtn.disabled = true;
                const typing = appendTyping();
                try {
                    let msgs = s.history;
                    try {
                        const ctx = (window.__npwPageContext && window.__npwPageContext()) || '';
                        if (ctx) msgs = [{ role: 'system', content: '以下是使用者目前畫面上的即時資料（NPW Alarm 週報與測機排程作業區）。回答相關問題時請以此為依據：\n' + ctx }].concat(s.history);
                    } catch (e) { }
                    const res = await fetch(PROXY_URL, {
                        method: 'POST',
                        headers: { 'Content-Type': 'application/json; charset=utf-8' },
                        body: JSON.stringify({ messages: msgs })
                    });
                    const data = await res.json();
                    typing.remove();
                    if (!res.ok || data.ok === false) {
                        const err = (data && (data.error || data.detail)) || ('HTTP ' + res.status);
                        appendMessage('assistant', '錯誤: ' + err, 'error');
                        s.history.pop(); saveSessions(); return;
                    }
                    const reply = (data.choices && data.choices[0] && data.choices[0].message && data.choices[0].message.content) || '(空回應)';
                    appendMessage('assistant', reply);
                    s.history.push({ role: 'assistant', content: reply });
                    saveSessions();
                } catch (e) {
                    typing.remove();
                    appendMessage('assistant', '網路錯誤: ' + e.message, 'error');
                    s.history.pop(); saveSessions();
                } finally { busy = false; sendBtn.disabled = false; input.focus(); }
            }
            sendBtn.addEventListener('click', send);
            input.addEventListener('keydown', e => { if (e.key === 'Enter' && !e.shiftKey) { e.preventDefault(); send(); } });

            // ---- Boot ----
            loadSessions(); renderSessionList();
        })();
    </script>
</body>
</html>
