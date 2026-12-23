<%@ Page Language="C#" AutoEventWireup="true" Inherits="NPW_Alarm" CodeFile="EQ_NPW_all_dashboard.aspx.cs" EnableSessionState="false" %>
<!DOCTYPE html>
<html lang="zh-Hant">
<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>TF2/T_EQ1 AMAT daily all NPW alarm dashboard</title>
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
        <h1>TF2/T_EQ1 AMAT daily all NPW alarm dashboard</h1>
        <div class="seg-tabs">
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
        .npw-report-card #reloadBtn{padding:6px 14px;border:0;border-radius:6px;background:#1976d2;color:#fff;cursor:pointer;}
        /* Entity 篩選（全部 / NISACVD / SACVD） */
        .npw-report-card .npw-ent-filter{display:inline-flex;border:1px solid #1976d2;border-radius:6px;overflow:hidden;}
        .npw-report-card .npw-ent-filter button{padding:5px 12px;border:0;background:#fff;color:#1976d2;cursor:pointer;font-weight:700;font-size:13px;}
        .npw-report-card .npw-ent-filter button+button{border-left:1px solid #1976d2;}
        .npw-report-card .npw-ent-filter button.on{background:#1976d2;color:#fff;}
        .npw-report-card .chart-detail tr.ent-empty td{color:#888;text-align:center;padding:10px;}
        /* 排序（Tool_name / Alarm 時間）：工具列下拉 + 表頭可點 */
        .npw-report-card .npw-sort{display:inline-flex;align-items:center;gap:4px;font-size:13px;}
        .npw-report-card .npw-sort select{padding:4px 6px;border:1px solid #1976d2;border-radius:6px;color:#1976d2;font-weight:700;background:#fff;}
        .npw-report-card .npw-sort button{padding:4px 8px;border:1px solid #1976d2;border-radius:6px;background:#fff;color:#1976d2;cursor:pointer;font-weight:700;}
        .npw-report-card .chart-detail th.sortable{cursor:pointer;user-select:none;}
        .npw-report-card .chart-detail th.sortable:hover{background:#e8f0fb;}
        .npw-report-card .chart-detail th.sortable .sort-ind{margin-left:4px;color:#1976d2;}
        .npw-report-card .npw-week-hint{color:#0f4aa8;font-weight:700;}
        .npw-report-card .npw-port-meta{color:#6b7280;font-size:12px;}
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
        /* 浮動橫向捲軸：固定在視窗底部，與目前看得到的表格容器同步捲動，不必拉到表格最下面 */
        #hscrollFloat{position:fixed;bottom:0;height:16px;overflow-x:auto;overflow-y:hidden;background:rgba(255,255,255,.95);border-top:1px solid #bbb;box-shadow:0 -2px 6px rgba(0,0,0,.12);z-index:900;display:none;}
        #hscrollFloat>div{height:1px;}
        .npw-report-card .chart-detail{width:100%;border-collapse:collapse;background:#fff;border:2px solid #222;margin:-6px 0 18px;}
        /* 表格內文字一律不換行；表格過寬時由外層容器（overflow-x:auto）水平捲動 */
        .npw-report-card .chart-detail th,.npw-report-card .chart-detail td{border:1px solid #222;font-size:12px;padding:4px 6px;line-height:1.2;vertical-align:middle;color:#111;text-align:left;white-space:nowrap;word-break:normal;}
        .npw-report-card .chart-detail th{background:#f5f5f5;font-weight:700;}
        .npw-report-card .chart-detail .cn-col{min-width:260px;}
        .npw-report-card .chart-detail a{color:#1d4ed8;}
        .npw-report-card .npw-mini-btn{font-size:11px;padding:2px 6px;border:1px solid #1976d2;border-radius:4px;background:#fff;color:#1976d2;cursor:pointer;}
        .npw-report-card .npw-mini-btn:hover{background:#1976d2;color:#fff;}
        .npw-report-card .npw-cell-preview{padding:2px!important;}
        .npw-report-card .npw-spark{position:relative;width:372px;height:208px;}
        .npw-report-card .npw-spark canvas{display:block;width:100%!important;height:100%!important;}
        .npw-report-card .npw-cell-map{text-align:center;padding:2px!important;}
        .npw-report-card .adder-map-thumb{width:184px;max-width:184px;height:auto;border:1px solid #bbb;background:#fafafa;object-fit:contain;display:block;margin:0 auto;cursor:zoom-in;}
        .emst-btn{padding:4px 12px;border:1px solid #1976d2;border-radius:6px;background:#fff;color:#1976d2;font-size:12px;font-weight:700;cursor:pointer;}
        .emst-btn:hover{background:#1976d2;color:#fff;}
        /* ===== EMST 明細（照抄 OCAP.aspx 的 CSS，全部限定在 #detail-modal，避免與本頁 .card/.status 衝突）===== */
        #detail-modal[hidden], #detail-modal [hidden] { display: none !important; }
        #detail-modal .card { margin: 0; }
#detail-modal button.ghost {
  background: #fff;
  color: #1e88e5;
  border: 1px solid #cfd7e3;
  padding: 6px 12px;
}
#detail-modal button.ghost:hover { background: #f0f6fd; }

/* ===== 狀態訊息 ===== */
#detail-modal .status { font-size: 13px; color: #6b7684; }
#detail-modal .status.error { color: #c62828; }
#detail-modal .status.ok { color: #2e7d32; }
#detail-modal .status.warn { color: #b26a00; }
#detail-modal {
  position: fixed; inset: 0; z-index: 1000;
  background: rgba(15, 23, 42, .55);
  display: flex; align-items: flex-start; justify-content: center;
  padding: 24px 16px; overflow: auto;
}
#detail-modal .modal {
  background: #fff; border-radius: 12px; width: 100%; max-width: 1400px;
  box-shadow: 0 24px 64px rgba(2, 6, 23, .35);
  overflow: hidden;
}
#detail-modal .modal-head {
  display: flex; align-items: center; justify-content: space-between; gap: 12px;
  padding: 12px 18px; background: linear-gradient(135deg, #1e88e5, #1565c0); color: #fff;
}
#detail-modal .modal-head h3 { margin: 0; font-size: 16px; font-weight: 600; word-break: break-all; }
#detail-modal .modal-head .sub { font-size: 12px; opacity: .9; }
#detail-modal .modal-head .block {
  display: inline-block; font-size: 11px; font-weight: 700; letter-spacing: .5px;
  padding: 1px 8px; border-radius: 999px; margin-right: 8px; vertical-align: middle;
  background: rgba(255,255,255,.22); color: #fff;
}
#detail-modal .modal-head .block.non-adder { background: #ffd54f; color: #4a3200; }
#detail-modal .modal-close {
  background: transparent; border: 0; color: #fff; font-size: 26px; line-height: 1;
  padding: 0 4px; cursor: pointer;
}
#detail-modal .modal-close:hover { background: rgba(255,255,255,.15); }
/* 打包並下載：按鈕與狀態文字放在標題列右側 */
#detail-modal .modal-tools { display: flex; align-items: center; gap: 10px; flex-shrink: 0; }
#detail-modal .pack-btn {
  background: #fff; color: #1565c0; border: 0; border-radius: 6px; padding: 6px 12px;
  font-size: 13px; font-weight: 700; cursor: pointer; white-space: nowrap;
}
#detail-modal .pack-btn:hover { background: #e3f2fd; }
#detail-modal .pack-btn:disabled { opacity: .6; cursor: wait; }
#detail-modal .pack-status { font-size: 12px; max-width: 320px; text-align: right; }
#detail-modal .pack-status.warn { color: #ffe082; }
#detail-modal .modal-body { padding: 16px 18px 20px; }

#detail-modal .info-grid {
  display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
  gap: 10px 18px; margin-bottom: 16px;
}
#detail-modal .info-grid .k { font-size: 11px; color: #6b7684; letter-spacing: .3px; }
#detail-modal .info-grid .v { font-size: 13px; color: #26303d; word-break: break-all; min-height: 20px; }
#detail-modal .info-grid .v.pending { color: #98a2b3; }
#detail-modal .info-grid .wide { grid-column: span 2; }
#detail-modal .wc-line { display: flex; gap: 8px; align-items: baseline; font-size: 12px; white-space: nowrap; }
#detail-modal .wc-line .wc-eq { font-family: Consolas, "Courier New", monospace; color: #45505f; min-width: 128px; }
#detail-modal .wc-line .wc-meter { color: #6b7684; min-width: 120px; }
#detail-modal .wc-line .wc-val { font-weight: 600; }
#detail-modal .wc-line .wc-spec { color: #6b7684; }
#detail-modal .wc-line.hit .wc-eq { color: #1565c0; font-weight: 600; }   /* 該筆 chart 經過的 chamber */
#detail-modal .wc-line.over .wc-val { color: #c62828; }                    /* 已達或超過 SPEC */
#detail-modal .wc-note { font-size: 11px; color: #98a2b3; margin-top: 4px; }

#detail-modal .detail-grid {
  display: grid; grid-template-columns: minmax(0, 1.5fr) minmax(0, 1fr) minmax(0, 1fr);
  gap: 14px;
}
#detail-modal .detail-grid.non-adder { grid-template-columns: minmax(0, 1.5fr) minmax(0, 1fr); }
/* 有對位置卡片時多一欄 */
#detail-modal .detail-grid.with-wm { grid-template-columns: minmax(0, 1.4fr) minmax(0, 1fr) minmax(0, 1fr) minmax(0, 1fr); }
#detail-modal .detail-grid.non-adder.with-wm { grid-template-columns: minmax(0, 1.4fr) minmax(0, 1fr) minmax(0, 1fr); }
@media (max-width: 1100px) { #detail-modal .detail-grid.with-wm, #detail-modal .detail-grid.non-adder.with-wm { grid-template-columns: 1fr 1fr; } }
@media (max-width: 960px) { #detail-modal .detail-grid, #detail-modal .detail-grid.non-adder, #detail-modal .detail-grid.with-wm, #detail-modal .detail-grid.non-adder.with-wm { grid-template-columns: 1fr; } }

/* 內嵌的對位置圖：WaferMatch.html?embed=1，畫面是 600x850 直式 */
#detail-modal .wm-inline { width: 100%; aspect-ratio: 600 / 850; border: 1px solid #e3e8ef; border-radius: 8px; background: #fafbfd; display: block; }
#detail-modal .wm-inline.blank { display: none; }
#detail-modal .card {
  border: 1px solid #e3e8ef; border-radius: 10px; padding: 12px; background: #fff;
  display: flex; flex-direction: column; min-width: 0;
}
#detail-modal .card h4 {
  margin: 0 0 8px; font-size: 13px; font-weight: 600; color: #45505f;
  display: flex; align-items: center; justify-content: space-between; gap: 8px;
}
#detail-modal .card h4 small { font-weight: 400; color: #98a2b3; font-size: 11px; }
#detail-modal .spark { position: relative; width: 100%; height: 260px; }
#detail-modal .spark-title { font-size: 12px; font-weight: 700; color: #0f4aa8; margin: 6px 0 2px; }
#detail-modal .spark-title .cn { color: #555; font-weight: 400; margin-left: 6px; }
#detail-modal .spark-title .me { color: #c00; margin-left: 6px; }
#detail-modal .spark canvas { display: block; width: 100% !important; height: 100% !important; }
#detail-modal .map-box {
  display: flex; align-items: center; justify-content: center;
  min-height: 320px; background: #fafbfd; border: 1px dashed #dfe5ee; border-radius: 8px;
  color: #98a2b3; font-size: 13px; text-align: center; padding: 8px;
}
#detail-modal .map-box img {
  max-width: 100%; max-height: 420px; display: block; border: 1px solid #cfd7e3; background: #fff;
}
#detail-modal .map-box a { display: block; }
#detail-modal .map-box a.zoom img { cursor: zoom-in; }
#detail-modal .map-box a.wm img { cursor: crosshair; }
/* S1 左、S2 右；同一個 side 裡各批次由左往右排，放不下才換行 */
#detail-modal .rt-pair { display: flex; flex-wrap: wrap; gap: 12px 20px; }
#detail-modal .rt-pair + .rt-pair { margin-top: 12px; }
#detail-modal .rt-part-title { margin: 14px 0 4px; padding-top: 10px; border-top: 1px solid #e4e7ec; font-size: 13px; font-weight: 700; color: #344054; }
#detail-modal .rt-group { flex: 1 1 480px; min-width: 0; }
#detail-modal .rt-group + .rt-group { border-left: 1px solid #e4e7ec; padding-left: 20px; }
@media (max-width: 1100px) { #detail-modal .rt-group + .rt-group { border-left: 0; padding-left: 0; } }
#detail-modal .rt-batches { display: flex; flex-wrap: wrap; gap: 6px 16px; }
#detail-modal .rt-batch { font-size: 11px; font-weight: 700; color: #475467; margin: 6px 0 3px; }
#detail-modal .rt-row { display: flex; flex-wrap: wrap; gap: 10px; }
#detail-modal .rt-item { margin: 0; width: 145px; overflow-wrap: anywhere; text-align: center; font-size: 11px; color: #475467; line-height: 1.5; }
#detail-modal .rt-item img { width: 100%; display: block; border: 1px solid #e4e7ec; border-radius: 6px; cursor: zoom-in; }
#detail-modal .rt-item .ng { color: #c00; }
#detail-modal .rt-empty { height: 120px; display: flex; align-items: center; justify-content: center; background: #f5f7fa; border: 1px dashed #d0d5dd; border-radius: 6px; color: #98a2b3; }
#detail-modal .map-hint { font-size: 11px; color: #98a2b3; margin-top: 6px; text-align: center; }
/* EMST 填寫區塊 */
#detail-modal .emst { margin-top: 14px; }
#detail-modal .emst-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 10px 14px; }
@media (max-width: 960px) { #detail-modal .emst-grid { grid-template-columns: 1fr; } }
#detail-modal .emst-grid label { display: flex; flex-direction: column; gap: 4px; font-size: 12px; color: #6b7684; }
#detail-modal .emst-grid label.full { grid-column: 1 / -1; }
#detail-modal .emst-grid input, #detail-modal .emst-grid textarea {
  font: inherit; font-size: 13px; padding: 7px 10px;
  border: 1px solid #cfd7e3; border-radius: 6px; color: #26303d; background: #fff;
}
#detail-modal .emst-grid textarea { resize: vertical; min-height: 64px; }
#detail-modal .emst-grid input:focus, #detail-modal .emst-grid textarea:focus { outline: none; border-color: #1e88e5; box-shadow: 0 0 0 3px rgba(30,136,229,.12); }
#detail-modal .emst-actions { display: flex; align-items: center; gap: 10px; margin-top: 10px; flex-wrap: wrap; }
#detail-modal .emst-actions .status { margin-left: auto; }
        #detail-modal .emst { margin-top: 14px; }
        .npw-report-card .dup-chart{background:#ffe19a!important;}
        .npw-report-card .dim-row{background:#d9d9d9!important;}
        .npw-report-card .inline-empty{padding:8px 10px;color:#666;font-size:12px;background:#fff;border:1px dashed #999;}
        </style>
        <section id="sec-weekly">
        <div class="card npw-report-card">
            <div class="npw-toolbar">
                <h2 style="margin:0;">TF2/T_EQ1 AMAT daily all NPW alarm dashboard</h2>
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
                <span class="npw-ent-filter" id="entFilter" title="只顯示指定 Entity 的 alarm">
                    <button type="button" data-ent="" class="on">全部</button>
                    <button type="button" data-ent="NISACVD">NISACVD</button>
                    <button type="button" data-ent="SACVD">SACVD</button>
                </span>
                <span class="npw-sort" id="sortBox" title="表格排序（也可直接點表頭 Tool_name / ALARM 日期）">
                    排序
                    <select id="sortKey">
                        <option value="">預設（次數多→少）</option>
                        <option value="tool">Tool_name</option>
                        <option value="ts">Alarm 時間</option>
                    </select>
                    <button type="button" id="sortDir" title="切換升冪 / 降冪">▲ 升冪</button>
                </span>
                <button id="reloadBtn" type="button">重新整理</button>
                <span id="status" class="npw-status">資料載入中...</span>
                <span id="portMeta" class="npw-port-meta" title="Port 對應結果由伺服器快取，按「重新整理」會強制重新查詢"></span>
            </div>
            <div id="error" class="npw-error" style="display:none;"></div>

            <div id="adderChartDetail"></div>

            <div id="nonAdderChartDetail"></div>
        </div>
        </section>
    </div>

    <script>
    // NPW Alarm 週報：沿用原工具(TF2_NPW.html)的判讀邏輯，資料來源改為
    // EQ_NPW_all_dashboard.aspx?op=alarm（DB: GPTDB_USPC.dbo.TF2_NPW_CHART）。
    (function () {
        // 自我參照目前頁面（EQ_NPW_all_dashboard.aspx；TF1 版為 NPW_Alarm_TF1.aspx），讓 TF1/TF2 各自打自己的後端
        const PAGE = location.pathname.split('/').pop() || 'EQ_NPW_all_dashboard.aspx';
        // ===== 日期工具 =====
        function toISODateLocal(d){const y=d.getFullYear(),m=String(d.getMonth()+1).padStart(2,'0'),dd=String(d.getDate()).padStart(2,'0');return `${y}-${m}-${dd}`;}
        function fmtYMD(d){const y=d.getFullYear(),m=String(d.getMonth()+1).padStart(2,'0'),dd=String(d.getDate()).padStart(2,'0');return `${y}/${m}/${dd}`;}
        function fmtYMDDash(d){const y=d.getFullYear(),m=String(d.getMonth()+1).padStart(2,'0'),dd=String(d.getDate()).padStart(2,'0');return `${y}-${m}-${dd}`;}
        // 以「選擇日往前的禮拜二」為第一天
        // 資料區間改為「每日」：起點即所選日期本身（原為該週的週二）。
        // 後端 op=alarm / op=port 也改為單日範圍，其餘沿用週版的迴圈皆無害。
        function startTuesdayFor(sel){return new Date(sel.getFullYear(),sel.getMonth(),sel.getDate());}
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
        function getWeeklyTargetCount(e,isAdder){const t=isAdder?WEEKLY_TARGET_ADDER:WEEKLY_TARGET_NON_ADDER;return t[e]!=null?t[e]:0;}
        const WEEKLY_TARGET_RATE_ADDER={ULKCVD:1.49,TEOSPE:1.26,SACVD:1.35,BLOKCVD:1.95,CUSILPE:1.09,CUTTOX:0.52,NISACVD:1.17,HKG:1.46,DARC:1.84,SILPE:2.10,APF:0.62,OXSE:2.22,TTOX:0.68,CULKCVD:0.00};
        const WEEKLY_TARGET_RATE_NON_ADDER={TEOSPE:0.90,SACVD:0.60,ULKCVD:0.90,CUSILPE:0.60,HKG:0.60,NISACVD:0.60,TTOX:0.60,SILPE:0.60,DARC:0.60,BLOKCVD:0.60,CUTTOX:0.60,APF:0.60,OXSE:0.60,CULKCVD:0.60,CUKVALUE:0.60,ALDOX:0.60};
        function getWeeklyTargetRate(e,isAdder){const t=isAdder?WEEKLY_TARGET_RATE_ADDER:WEEKLY_TARGET_RATE_NON_ADDER;return t[e]!=null?t[e]:0;}

        // ===== 狀態 =====
        let rawData=[];
        // ===== 重測判定（表格與 alarm count 都不算重測）=====
        // 例測間隔最短 2 天，所以同一張 chart 的例測 NG（ALARM_COUNT>=1）之後 36 小時內的進點
        // 都是重測 / 加測 / trouble shooting 測機，不管 MONITOR_TYPE、也不管它本身有沒有 NG：
        // 表格與 alarm count 都不算。36 小時內的 NG 不會重新起算，超過 36 小時後的第一筆 NG 才是新的一次。
        const RT_GAP_MS=3600000;          // 相差 1 小時內算同一批（明細的重測 Map 分批用）
        const RT_WINDOW_MS=36*3600000;
        let _retestKeys=new Set();   // 'CHART_ID|CHART_SEQ'
        function rtTs(s){const t=Date.parse(String(s||'').replace(' ','T'));return isNaN(t)?null:t;}
        // ===== Partition PA chart =====
        //   NISACVD-B03/B12/B13/B14：NT-NISACVD-Bxx-A/B/C-LTPA…-PA009-ADDER-W1/2…
        //   其餘 NISACVD：NT-NISACVD-Bxx-A/B/C-PAR_…-PA009-ADDER-W1/2…；SACVD：NT-SACVD-Bxx-A/B/C-PAR_…-PA012-ADDER-W1/2…
        // 回傳 { tool, ch, side, key }（key = 去掉 W1/W2 與後面字尾，同一個 step 的 S1/S2 會相同），不是 partition 回傳 null
        const PART_LTPA=['NISACVD-B03','NISACVD-B12','NISACVD-B13','NISACVD-B14'];
        function partInfo(name){
            const m=String(name||'').toUpperCase().match(/^(NT-((?:NI)?SACVD-B\d{2})-([ABC])-(LTPA|PAR_).*-PA(009|012)-ADDER)-W([12])(?!\d)/);
            if(!m)return null;
            const ni=m[2].indexOf('NISACVD')===0;
            if(m[5]!==(ni?'009':'012')||m[4]!==(PART_LTPA.indexOf(m[2])>=0?'LTPA':'PAR_'))return null;
            return {tool:m[2],ch:m[3],side:'S'+m[6],key:m[1]};
        }
        // 一般 chart 對應的機台與 chamber：先看 CHART_NAME（…-B12-A-…），沒有再看 Tool_name 尾碼；都沒有（XFER 之類）視為 A/B/C 全部
        function partTarget(name,processUnit){
            const n=String(name||'').toUpperCase().match(/((?:NI)?SACVD-B\d{2})(?:-([ABC]{1,3})(?=-))?/);
            const u=String(processUnit||'').toUpperCase().match(/((?:NI)?SACVD-B\d{2})\s*([ABC]*)/);
            const tool=(u&&u[1])||(n&&n[1]);
            if(!tool)return null;
            return {tool,ch:(n&&n[2])||(u&&u[2])||'ABC'};
        }
        // prevRows：前幾天的 alarm 點（用來判斷當天的進點是不是落在前面某次例測 NG 的 36 小時內）
        function computeRetestKeys(rows,prevRows){
            const by={};
            const add=(r,isPrev)=>{
                const cid=String(r.CHART_ID==null?'':r.CHART_ID),t=rtTs(r.UPDATE_TS);
                if(!cid||t==null)return;
                (by[cid]=by[cid]||[]).push({t,name:r.CHART_NAME,pu:r.PROCESSUNIT,seq:String(r.CHART_SEQ==null?'':r.CHART_SEQ).trim(),alarm:Number(r.ALARM_COUNT)>=1,shown:Number(r.ALARM_COUNT)>=1||String(r.MONITOR_TYPE||'').toUpperCase()==='DOWN',prev:isPrev});
            };
            (prevRows||[]).forEach(r=>add(r,true));
            (rows||[]).forEach(r=>add(r,false));
            const keys=new Set();
            const paNg={};   // 'NISACVD-B12|A' -> 例測 PA NG 的時間（partition 加測用）
            Object.keys(by).forEach(cid=>{
                const pts=by[cid].sort((a,b)=>a.t-b.t||(Number(a.seq)-Number(b.seq)));
                let origin=null;
                pts.forEach(p=>{
                    if(origin!=null&&p.t>origin&&p.t-origin<=RT_WINDOW_MS){if(!p.prev&&p.shown)keys.add(cid+'|'+p.seq);return;}   // 只記原本會列出的點（NG 或 DOWN）
                    if(p.alarm&&(origin==null||p.t-origin>RT_WINDOW_MS)){
                        origin=p.t;
                        if(/ADDER/i.test(String(p.name||''))&&!partInfo(p.name)){
                            const tg=partTarget(p.name,p.pu);
                            if(tg)tg.ch.split('').forEach(c=>{const k=tg.tool+'|'+c;(paNg[k]=paNg[k]||[]).push(p.t);});
                        }
                    }
                });
            });
            // partition PA：同機台同 chamber 的例測 PA NG 之後 36 小時內的進點，也是加測，不列入表格與 alarm count
            Object.keys(by).forEach(cid=>by[cid].forEach(p=>{
                if(p.prev||!p.shown)return;
                const pi=partInfo(p.name);
                if(pi&&(paNg[pi.tool+'|'+pi.ch]||[]).some(o=>p.t>o&&p.t-o<=RT_WINDOW_MS))keys.add(cid+'|'+p.seq);
            }));
            return keys;
        }
        function isRetestRow(row){return _retestKeys.has(String(row.CHART_ID==null?'':row.CHART_ID)+'|'+String(row.CHART_SEQ==null?'':row.CHART_SEQ).trim());}
        let chartAlarmStats={};
        let chartAlarmDateStats={};
        let chartMeasurePu={}; // key|chartKey -> MEASUREPU
        let chartAlarmSeq={};  // key|chartKey -> Set(CHART_SEQ)
        let chartProcUnit={};  // key|chartKey -> PROCESSUNIT
        let chartPort={};      // key|chartKey -> Set(PORTID)（來自 ews_lothist，背景載入）
        let chartMon={};       // key|chartKey -> Set(MONITOR_TYPE)（欄位顯示用）
        let chartAlarmMean={}; // key|chartKey -> MEAN_VALUE (代表 alarm 點，與 CHART_SEQ 同一筆)
        let chartAlarmWafer={};// key|chartKey -> WAFER (同一筆代表 alarm 點)
        let chartParameter={}; // key|chartKey -> PARAMETER (profile myParaList 用)
        let chartAlarmTotal={};// key -> { CHART_ID||CHART_NAME -> 當天該 chart 的 alarm 筆數 }（表格列已拆到 CHART_SEQ，次數仍顯示整張 chart 的合計）
        let chartAlarmTs={};   // key|chartKey -> UPDATE_TIME 完整時間 yyyy-MM-dd HH:mm:ss（排序與顯示用）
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
                _retestKeys=computeRetestKeys(rawData,data.prevRows);
                setStatus('資料載入完成（'+(data.week?data.week.label:'')+'　'+rawData.length+' 筆'+(_retestKeys.size?'，已濾掉重測 '+_retestKeys.size+' 點':'')+'）','#006400');
            }catch(err){
                console.error(err);
                setStatus('','');
                showError('讀取資料發生錯誤：\n'+err.message);
                rawData=[];_retestKeys=new Set();
                throw err;
            }
        }

        // ===== 統計（沿用原工具，欄位改為 DB）=====
        function buildStats(picked){
            const start=startTuesdayFor(picked);
            const days=[];
            for(let i=0;i<7;i++){const d=new Date(start.getFullYear(),start.getMonth(),start.getDate());d.setDate(start.getDate()+i);days.push(fmtYMDDash(d));}
            const stats={};
            chartAlarmStats={};chartAlarmDateStats={};chartMeasurePu={};chartAlarmSeq={};chartProcUnit={};chartAlarmMean={};chartAlarmWafer={};chartParameter={};chartPort={};chartMon={};chartAlarmTotal={};chartAlarmTs={};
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
                // CHART_DESC = Engineering 的 chart 一律列入（ADDER / NON-ADDER 都不排除）
                const alarmCnt=Number(row.ALARM_COUNT)||0;

                if(!stats[entity])stats[entity]={daily:{},sum:{alarmAdder:0,alarmNonAdder:0,totalMonAdder:0,totalMonNonAdder:0}};
                const es=stats[entity];
                if(!es.daily[ut])es.daily[ut]={alarmAdder:0,alarmNonAdder:0,totalMonAdder:0,totalMonNonAdder:0};
                const ds=es.daily[ut];

                const MON=1; // DB 無 MON_CNT，一列算 1（同原工具預設）

                // Total Monitor Count（MONITOR_TYPE=NORMAL/PM）
                if(MT==='NORMAL'||MT==='PM'){
                    if(CT==='C-C'){ds.totalMonAdder+=MON;es.sum.totalMonAdder+=MON;}
                    else if(CT==='XBAR'){ds.totalMonNonAdder+=MON;es.sum.totalMonNonAdder+=MON;}
                }

                // Alarm 條件（MONITOR_TYPE 改為 all，不再篩選；型別另以欄位顯示）
                // DOWN 紀錄的 ALARM_COUNT 多為 0，但仍要列出：DOWN 一律視為要顯示的列
                if(!(alarmCnt>=1)&&MT!=='DOWN')continue;
                if(isRetestRow(row))continue;   // 重測：表格與 alarm count 都不算

                let isAdder;
                if(CT==='C-C'){isAdder=true;ds.alarmAdder+=1;es.sum.alarmAdder+=1;}
                else if(CT==='XBAR'){isAdder=false;ds.alarmNonAdder+=1;es.sum.alarmNonAdder+=1;}
                else continue;

                // Chart 層級 alarm 統計
                const key=fmtYMDDash(start)+'|'+entity+'|'+(isAdder?'ADDER':'NON_ADDER');
                if(!chartAlarmStats[key])chartAlarmStats[key]={};
                // 同一張 chart 當天可能 alarm 多次（不同 CHART_SEQ）：每一筆各自一列，key 含 CHART_SEQ
                const SEQ=String(row.CHART_SEQ==null?'':row.CHART_SEQ).trim();
                const ck=CID+'||'+CN+'||'+SEQ;
                chartAlarmStats[key][ck]=(chartAlarmStats[key][ck]||0)+1;
                {if(!chartAlarmTotal[key])chartAlarmTotal[key]={};const tk=CID+'||'+CN;chartAlarmTotal[key][tk]=(chartAlarmTotal[key][tk]||0)+1;}
                if(!chartAlarmDateStats[key])chartAlarmDateStats[key]={};
                if(!chartAlarmDateStats[key][ck])chartAlarmDateStats[key][ck]=new Set();
                chartAlarmDateStats[key][ck].add(ut);
                {const ts=String(row.UPDATE_TS||'').replace('T',' ');if(ts&&(!chartAlarmTs[key+'|'+ck]||ts>chartAlarmTs[key+'|'+ck]))chartAlarmTs[key+'|'+ck]=ts;}
                {const mk=key+'|'+ck;if(!chartMon[mk])chartMon[mk]=new Set();if(MT)chartMon[mk].add(MT);}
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
            if(!tbl)return;  // 計數表格已移除，安全略過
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
        // 伺服器端有快取（cache/port/<日期>.json）：第一個人查完，其他人直接拿；
        // force=true（按「重新整理」）帶 nocache=1 強制重查 DB 並更新快取
        function setPortMeta(data){
            const el=document.getElementById('portMeta');if(!el)return;
            if(!data){el.textContent='';return;}
            const t=String(data.cachedAt||'').substring(11,16);
            el.textContent='Port：'+(data.cached?'快取 '+t+(data.stale?'（背景更新中）':''):'即時查詢 '+t);
        }
        async function loadPorts(picked,force){
            const seq=++_portSeq;
            _portLookup={};_portsLoading=true;
            setPortMeta(null);
            try{
                const qs=new URLSearchParams({op:'port',date:toISODateLocal(picked)});
                if(force)qs.set('nocache','1');
                const res=await fetch(PAGE+'?'+qs.toString(),{cache:'no-store'});
                const data=await res.json();
                if(seq!==_portSeq)return;
                if(data.ok)setPortMeta(data);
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
                if(!(Number(row.ALARM_COUNT)>=1)&&String(row.MONITOR_TYPE||'').toUpperCase()!=='DOWN')continue;
                if(isRetestRow(row))continue;
                const CT=String(row.CHART_TYPE||'').trim().toUpperCase();
                let isAdder;if(CT==='C-C')isAdder=true;else if(CT==='XBAR')isAdder=false;else continue;
                const plk=_portLookup[String(row.LOT||'')+'|'+ut+'|'+(isAdder?'A':'N')];
                if(!plk||!plk.size)continue;
                const pk=fmtYMDDash(start)+'|'+entity+'|'+(isAdder?'ADDER':'NON_ADDER')+'|'+(row.CHART_ID||'')+'||'+(row.CHART_NAME||'')+'||'+String(row.CHART_SEQ==null?'':row.CHART_SEQ).trim();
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
        const ITEM_ORDER=['HTSIN130_11','PEOX50A','5.5K','USG50','CHC 2K','DAILY2_PA','DAILY4_PA','D2_PA','D4_PA','DAILY_PA','FSPA','XFER','Weekly PA'];
        function itemRank(t){const i=ITEM_ORDER.indexOf(t);return i<0?ITEM_ORDER.length-0.5:i;}
        const SCHEDULE=[
            { title:'NISACVD', rows:[
                { name:'NISACVD-B01', shift:'日', ev:[ {items:'Weekly PA',every:7,from:'2026-06-17'}, {items:'XFER',every:2,from:'2026-06-17'}, {items:'HTSIN130_11+PEOX50A',every:3,from:'2026-06-17'} ] },
                { name:'NISACVD-B06', shift:'日', ev:[ {items:'HTSIN130_11+PEOX50A+XFER',every:3,from:'2026-06-16'}, {items:'Weekly PA',every:7,from:'2026-06-16'} ] },
                { name:'NISACVD-B07', shift:'日', ev:[ {items:'HTSIN130_11+PEOX50A+XFER',every:3,from:'2026-06-16'}, {items:'Weekly PA',every:7,from:'2026-06-18'} ] },
                { name:'NISACVD-B08', shift:'夜', ev:[ {items:'HTSIN130_11+PEOX50A+XFER',every:3,from:'2026-06-17'}, {items:'Weekly PA',every:7,from:'2026-06-21'} ] },
                { name:'NISACVD-B03', shift:'夜', ev:[ {items:'XFER',every:3,from:'2026-06-16'}, {items:'DAILY_PA',every:3,from:'2026-06-17'} ] },
                { name:'NISACVD-B12', shift:'日', ev:[ {items:'XFER',every:3,from:'2026-06-17'}, {items:'DAILY_PA',every:3,from:'2026-06-17'} ] },
                { name:'NISACVD-B13', shift:'夜', ev:[ {items:'XFER',every:3,from:'2026-06-16'}, {items:'DAILY_PA',every:3,from:'2026-06-16'} ] },
                { name:'NISACVD-B14', shift:'日', ev:[ {items:'XFER',every:3,from:'2026-06-16'}, {items:'DAILY_PA',every:3,from:'2026-06-16'} ] },
                { name:'NISACVD-B02', shift:'夜', ev:[ {items:'XFER',every:3,from:'2026-08-17'}, {items:'FSPA',every:3,from:'2026-08-18'}, {items:'Weekly PA',every:7,from:'2026-08-14'} ] },
                { name:'NISACVD-B04', shift:'夜', ev:[ {items:'XFER',every:3,from:'2026-08-15'}, {items:'FSPA',every:3,from:'2026-08-17'}, {items:'Weekly PA',every:7,from:'2026-08-17'} ] },
                { name:'NISACVD-B05', shift:'日', ev:[ {items:'XFER',every:3,from:'2026-08-18'}, {items:'FSPA',every:3,from:'2026-08-18'}, {items:'Weekly PA',every:7,from:'2026-08-17'} ] },
                { name:'NISACVD-B09', shift:'夜', ev:[ {items:'XFER',every:3,from:'2026-08-17'}, {items:'FSPA',every:3,from:'2026-08-17'}, {items:'Weekly PA',every:7,from:'2026-08-17'} ] },
                { name:'NISACVD-B10', shift:'日', ev:[ {items:'XFER',every:3,from:'2026-08-19'}, {items:'FSPA',every:3,from:'2026-08-19'}, {items:'Weekly PA',every:7,from:'2026-08-17'} ] },
                { name:'NISACVD-B11', shift:'日', ev:[ {items:'XFER',every:3,from:'2026-08-17'}, {items:'FSPA',every:3,from:'2026-08-17'}, {items:'Weekly PA',every:7,from:'2026-08-18'} ] }
            ]},
            { title:'SACVD (5.5K)', rows:[
                { name:'SACVD-B01', shift:'日', ev:[ {items:'5.5K',every:3,from:'2026-06-17'}, {items:'XFER',every:3,from:'2026-06-17'} ] },
                { name:'SACVD-B04', shift:'夜', ev:[ {items:'5.5K',every:3,from:'2026-06-18'}, {items:'XFER',every:3,from:'2026-06-18'} ] },
                { name:'SACVD-B06', shift:'夜', ev:[ {items:'5.5K',every:3,from:'2026-06-16'}, {items:'XFER',every:3,from:'2026-06-16'} ] },
                { name:'SACVD-B08', shift:'日', ev:[ {items:'5.5K',every:3,from:'2026-06-18'}, {items:'XFER',every:3,from:'2026-06-18'} ] },
                { name:'SACVD-B09', shift:'日', ev:[ {items:'5.5K',every:3,from:'2026-06-16'}, {items:'XFER',every:3,from:'2026-06-16'} ] },
                { name:'SACVD-B10', shift:'日', ev:[ {items:'5.5K',every:3,from:'2026-06-16'}, {items:'XFER',every:3,from:'2026-06-16'} ] }
            ]},
            { title:'SACVD (USG50)', rows:[
                { name:'SACVD-B02', shift:'夜', ev:[ {items:'USG50',every:2,from:'2026-06-17'}, {items:'XFER',every:3,from:'2026-06-18'}, {items:'CHC 2K',every:3,from:'2026-06-18'} ] },
                { name:'SACVD-B11', shift:'日', ev:[ {items:'USG50',every:2,from:'2026-06-16'}, {items:'XFER',every:3,from:'2026-06-17'} ] },
                { name:'SACVD-B12', shift:'夜', ev:[ {items:'USG50',every:2,from:'2026-06-16'}, {items:'XFER',every:3,from:'2026-06-16'} ] }
            ]},
            { title:'SACVD-B03B / B03C / B07A 只測 SABOX110 PA', rows:[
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
            if(!box.dataset.bound){
                box.dataset.bound='1';
                box.addEventListener('change',e=>{
                    const cb=e.target;
                    if(!cb||!cb.matches||!cb.matches('input[type=checkbox][data-k]'))return;
                    const k=cb.getAttribute('data-k');
                    if(cb.checked)schedChecks[k]=1; else delete schedChecks[k];
                    saveSchedCheck(k,cb.checked);
                });
            }
        }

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
                            Object.keys(cm).forEach(function(ck){const a=ck.split('||');const ds=dm[ck]?Array.from(dm[ck]).sort().join(','):'';out+='    - '+a[1]+'（ID '+a[0]+(a[2]?' SEQ '+a[2]:'')+'）次數'+cm[ck]+' 日期'+ds+'\n';});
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
            const chartNameIds={};   // CHART_NAME -> Set(CHART_ID)：同名不同 ID 才算重複 chart
            const allRows=[];

            for(const entity of entities){
                const key=fmtYMDDash(start)+'|'+entity+'|'+(isAdder?'ADDER':'NON_ADDER');
                const chartMap=getChartAlarmDetail(start,entity,isAdder)||{};
                const dateMap=getChartAlarmDateDetail(start,entity,isAdder)||{};
                const totalMap=chartAlarmTotal[key]||{};
                for(const ck in chartMap){
                    // ck = CHART_ID||CHART_NAME||CHART_SEQ：同一 chart 當天多次 alarm 各自一列
                    const [chartId,chartName,seqOfKey]=ck.split('||');
                    const cnt=totalMap[chartId+'||'+chartName]||chartMap[ck];   // 次數 = 該 chart 當天合計
                    const nameKey=(chartName||'').toString().trim().toUpperCase();
                    if(nameKey){if(!chartNameIds[nameKey])chartNameIds[nameKey]=new Set();chartNameIds[nameKey].add(String(chartId||''));}
                    const dateSet=dateMap[ck];
                    const dates=dateSet?Array.from(dateSet).sort():[];
                    const mkey=key+'|'+ck;
                    const measurePu=chartMeasurePu[mkey]||'';
                    const processUnit=chartProcUnit[mkey]||'';
                    const portSet=chartPort[mkey];
                    const ports=portSet?Array.from(portSet).sort().join(', '):'';
                    const seqSet=chartAlarmSeq[mkey];
                    const chartSeq=seqOfKey||((seqSet&&seqSet.size)?Array.from(seqSet)[0]:'');
                    const pointValue=chartAlarmMean[mkey];
                    const wafer=chartAlarmWafer[mkey];
                    const parameter=chartParameter[mkey];
                    const monTypes=chartMon[mkey]?Array.from(chartMon[mkey]).sort():[];
                    const ts=chartAlarmTs[mkey]||'';
                    allRows.push({entity,chartId,chartName,cnt,nameKey,dates,ports,monTypes,mkey,measurePu,processUnit,chartSeq,pointValue,wafer,parameter,ts});
                }
            }

            // NON-ADDER 只保留 CHART_NAME 含 U% 或 RANGE 的 chart，其餘不列出
            if(!isAdder)for(let i=allRows.length-1;i>=0;i--){if(!/RANGE|U%/i.test(String(allRows[i].chartName||'')))allRows.splice(i,1);}
            if(allRows.length===0)return `<div class="inline-empty">${blockLabel}：本日 NISACVD / SACVD 無 Alarm 記錄。</div>`;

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
                const nc=String(a.chartName||'').localeCompare(String(b.chartName||''));
                if(nc!==0)return nc;
                return (Number(a.chartSeq)||0)-(Number(b.chartSeq)||0);   // 同一 chart 多筆 alarm 依 CHART_SEQ 排
            });

            const colCount=12;   // ADDER：…Trend/ADDER_Map/Measure/EMST；NON-ADDER：…Trend/Profile/Measure/EMST
            let head=`<tr><th colspan="${colCount}">${blockLabel} - Chart Alarm Detail (${fmtYMDDash(start)})</th></tr>
                <tr><th style="width:80px;">Entity</th><th style="width:110px;" class="sortable" data-sort="tool" title="點擊依 Tool_name 排序">Tool_name<span class="sort-ind"></span></th><th style="width:80px;">CHART_ID</th><th class="cn-col">CHART_NAME</th>
                <th style="width:90px;text-align:center;">Monitor type</th><th style="width:70px;text-align:center;">Alarm 次數</th><th style="width:160px;" class="sortable" data-sort="ts" title="點擊依 Alarm 時間排序">ALARM 日期<span class="sort-ind"></span></th><th style="width:90px;">Port</th>`;
            if(isAdder)head+=`<th style="width:380px;text-align:center;">Trend_Chart</th><th style="width:200px;text-align:center;">ADDER_Map</th><th style="width:110px;">Measure_Tool</th><th style="width:70px;text-align:center;">EMST 填寫</th>`;
            else head+=`<th style="width:380px;text-align:center;">Trend_Chart</th><th style="width:200px;text-align:center;">Profile</th><th style="width:110px;">Measure_Tool</th><th style="width:70px;text-align:center;">EMST 填寫</th>`;
            head+=`</tr>`;

            let html=`<table class="chart-detail"><thead>${head}</thead><tbody>`;
            for(const r of allRows){
                const url=buildChartUrl(r.chartId);
                const nameHtml=url?`<a href="${url}" target="_blank" rel="noopener noreferrer">${escapeHtml(r.chartName||'')}</a>`:escapeHtml(r.chartName||'');
                const dupByName=r.nameKey&&chartNameIds[r.nameKey]&&(chartNameIds[r.nameKey].size>=2);
                const dupByMultiDay=Array.isArray(r.dates)&&r.dates.length>=2;
                const isDup=dupByName||dupByMultiDay;
                // ALARM 日期：有完整時間就顯示到秒（每列已是單筆 alarm），否則只顯示日期
                const datesText=r.ts?r.ts:((r.dates&&r.dates.length)?r.dates.join(', '):'');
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
                // EMST 填寫區：每筆 alarm 一顆按鈕，點擊以彈窗開 OCAP 明細頁（OCAP/OCAP.aspx 深連結）
                const emstCell=`<td style="text-align:center;"><button type="button" class="emst-btn" data-pk="${escapeHtml(r.mkey)}" onclick="emstOpen(this)">EMST</button></td>`;
                let extra='';
                if(isAdder){
                    // 主頁不顯示 PRE_Map（明細彈窗內仍有）
                    extra=previewCell+
                          `<td class="npw-cell-map"><span class="adder-map" ${da} ${wmAttr} style="color:#999;">...</span></td>`+
                          measureCell+emstCell;
                }else{
                    const waferAttr=`data-wafer="${escapeHtml(r.wafer==null?'':String(r.wafer))}"`;
                    const profileCell=`<td class="npw-cell-map"><span class="profile-img" data-site="${site}" data-cid="${cid}" data-seq="${seq}" data-pv="${pv}" ${waferAttr} ${wmAttr} style="color:#999;">...</span></td>`;
                    extra=previewCell+profileCell+measureCell+emstCell;
                }
                _emstRows[r.mkey]=Object.assign({isAdder},r);  // 供 EMST 明細彈窗取用該列資料
                // Monitor type：PM/NORMAL 藍色、DOWN（及其他）黑色
                const mtHtml=(r.monTypes||[]).map(t=>{
                    const up=String(t).toUpperCase();
                    const col=(up==='PM'||up==='NORMAL')?'#1976d2':'#111';
                    return `<span style="color:${col};font-weight:700;">${escapeHtml(t)}</span>`;
                }).join(', ');
                html+=`<tr class="${rowClass}" data-entity="${escapeHtml(r.entity)}" data-tool="${escapeHtml(r.processUnit||'')}" data-ts="${escapeHtml(r.ts||(r.dates&&r.dates[0])||'')}" data-order="${allRows.indexOf(r)}"><td>${escapeHtml(r.entity)}</td><td>${escapeHtml(r.processUnit||'')}</td><td>${cid}</td><td class="cn-col">${nameHtml}</td>
                    <td style="text-align:center;">${mtHtml}</td>
                    <td style="text-align:center;">${escapeHtml(r.cnt)}</td><td>${escapeHtml(datesText)}</td><td class="port-cell" data-pk="${escapeHtml(r.mkey)}">${escapeHtml(r.ports||(_portsLoading?'...':''))}</td>${extra}</tr>`;
            }
            html+='</tbody></table>';
            return html;
        }

        // ===== Preview 趨勢圖（Chart.js）+ PRE/ADDER MAP / MeasurePU（沿用 refer.html proxy）=====
        let sparkInstances=[];
        // Map / MeasurePU 代理（與 refer.html 相同）。路徑相對於本頁，視部署位置調整。
        // PRE/ADDER map + MeasurePU 改走本頁 op=mapinfo（同 SpcMapInfoProxy.ashx 的解析，
        // 但結果在伺服器端快取：第一個人抓到後，其他人/重新整理都不再打 SPC）
        const MAP_PROXY = PAGE + '?op=mapinfo';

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
        // front=true：插隊（明細彈窗要的圖優先於表格背景載入）
        function _mapSchedule(fn,front){ return new Promise(res=>{ if(front)_mapQueue.unshift({fn,res}); else _mapQueue.push({fn,res}); _mapPump(); }); }
        function _mapPump(){
            while(_mapActive<MAP_CONC && _mapQueue.length){
                const job=_mapQueue.shift(); _mapActive++;
                Promise.resolve().then(job.fn).then(r=>{_mapActive--;job.res(r);_mapPump();},()=>{_mapActive--;job.res(null);_mapPump();});
            }
        }
        const _enc=encodeURIComponent;
        const _proxyCache={};   // SpcMapInfoProxy 結果（PRE/ADDER/MeasurePU 共用）
        const _profileCache={}; // op=profileimg 結果
        // 表格與明細彈窗共用：同一張圖只向伺服器要一次（伺服器端另有跨使用者快取）
        function fetchProxy(site,uchartId,chartSeq,pv,front){
            const key=site+'|'+uchartId+'|'+chartSeq+'|'+pv;
            if(_proxyCache[key])return _proxyCache[key];
            const url=MAP_PROXY+`&site=${_enc(site)}&uchart_id=${_enc(uchartId)}&chart_seq=${_enc(chartSeq)}&PointValue=${_enc(pv!==''?pv:'10')}`;
            _proxyCache[key]=_mapSchedule(()=>fetch(url,{credentials:'include'}).then(r=>r.ok?r.json():null).catch(()=>null),front);
            return _proxyCache[key];
        }
        function fetchProfile(site,cid,seq,pv,wafer,front){
            const key=site+'|'+cid+'|'+seq+'|'+pv+'|'+wafer;
            if(_profileCache[key])return _profileCache[key];
            const u=PAGE+'?op=profileimg&chartId='+_enc(cid)+'&chartSeq='+_enc(seq)+'&pointValue='+_enc(pv)+'&site='+_enc(site)+'&wafer='+_enc(wafer);
            _profileCache[key]=_mapSchedule(()=>fetch(u,{cache:'no-store'}).then(r=>r.ok?r.json():null).catch(()=>null),front);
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
            const els=[...document.querySelectorAll('#adderChartDetail .map-info, #adderChartDetail .adder-map, #nonAdderChartDetail .map-info, #nonAdderChartDetail .profile-img')];
            if(_mapObserver)_mapObserver.disconnect();
            if(!('IntersectionObserver' in window)){ els.forEach(hydrateOne); return; } // 後備：一次載入
            _mapObserver=new IntersectionObserver((entries)=>{
                entries.forEach(en=>{ if(en.isIntersecting){ _mapObserver.unobserve(en.target); hydrateOne(en.target); } });
            },{rootMargin:'250px'});
            els.forEach(el=>_mapObserver.observe(el));
        }

        // ===== EMST 填寫明細（照抄 OCAP.aspx 的明細 JS；資料源改接本頁 op；命名避免與本頁函式衝突）=====
        const TREND_DAYS = 60;
        const WM_VERSION = '3';
        const EMST_NOTE_URL = PAGE + '?op=emst';
        function $(id) { return document.getElementById(id); }
        function dSetStatus(el, text, kind) { el.textContent = text; el.className = 'status' + (kind ? ' ' + kind : ''); }
        // OCAP 的 callApi(action, params) → 本頁 op；回傳形狀對齊 OCAP 的期待
        function callApi(action, params) {
            params = params || {};
            var enc = encodeURIComponent, url;
            if (action === 'detail') url = PAGE + '?op=ocapdetail&uchart_id=' + enc(params.uchart_id) + '&chart_seq=' + enc(params.chart_seq);
            else if (action === 'port') {
                // 本頁的 Port 是整日批次背景載入：直接用表格該列已對到的 Port
                var t = (_currentDetail && _currentDetail.row && _currentDetail.row.__tablePorts) || '';
                return Promise.resolve({ ports: String(t).split(',').map(function (s) { return s.trim(); }).filter(Boolean) });
            }
            else if (action === 'chartdata') url = PAGE + '?op=chartdata&cids=' + enc(params.cid) + '&end=' + enc(params.end) + '&days=' + enc(params.days);
            else if (action === 'profileimg') url = PAGE + '?op=profileimg&chartId=' + enc(params.uchart_id) + '&chartSeq=' + enc(params.chart_seq) + '&pointValue=' + enc(params.pointValue) + '&site=' + enc(params.site) + '&wafer=' + enc(params.wafer);
            else if (action === 'wafercount') url = PAGE + '?op=wafercount&tool=' + enc(params.tool) + '&scope=' + enc(params.scope);
            else return Promise.reject(new Error('unknown action ' + action));
            url += '&_=' + Date.now();
            return fetch(url, { cache: 'no-store' }).then(function (res) {
                return res.json().catch(function () { throw new Error('HTTP ' + res.status + '：回應不是 JSON'); }).then(function (data) {
                    if (!res.ok || data.error || data.ok === false) throw new Error(data.error || ('HTTP ' + res.status));
                    if (action === 'chartdata') {
                        var pts = (data.series && data.series[String(params.cid)]) || [];
                        var endD = new Date(String(params.end) + 'T00:00:00'); var startD = new Date(endD); startD.setDate(endD.getDate() - Number(params.days || 60));
                        return { series: pts, start: fmtYMDDash(startD), end: String(params.end), elapsedMs: data.elapsedMs };
                    }
                    return data;
                });
            });
        }
        function fmtMs(ms) {
          if (ms == null || ms === '') return '—';
          ms = Number(ms);
          if (!isFinite(ms)) return '—';
          return ms >= 1000 ? (ms / 1000).toFixed(1) + ' s' : Math.round(ms) + ' ms';
        }


        var _detailSeq = 0;        // 防止快速切換時舊回應蓋掉新資料
        var _sparkInstance = null; // 目前的 Chart.js 實例（本筆 alarm 的 chart）
        var _sparkInstance2 = null; // S1/S2 對應 chart 的 Chart.js 實例
        function dDestroySparks() {
          if (_sparkInstance) { try { _sparkInstance.destroy(); } catch (e) {} _sparkInstance = null; }
          if (_sparkInstance2) { try { _sparkInstance2.destroy(); } catch (e) {} _sparkInstance2 = null; }
        }
        // 由 CHART_NAME 推導 side 與 S1/S2 對應 chart 名稱：
        //   ADDER：W1 <-> W2；NON-ADDER：dash 分隔、形如 AC2/BC2/B2 的段落尾數 1 <-> 2
        function dSideOfName(name) {
          var s = String(name || '').toUpperCase();
          var m = s.match(/(^|[-_])W([12])(?=[-_]|$)/);
          if (m) return 'S' + m[2];
          var seg = s.split('-').find(function (x) { return /^[ABC]{1,3}[12]$/.test(x); });
          return seg ? 'S' + seg.slice(-1) : '';
        }
        function dSiblingName(name) {
          var s = String(name || '');
          var m = s.match(/(^|[-_])W([12])(?=[-_]|$)/i);
          if (m) { var o = m[2] === '1' ? '2' : '1'; return s.substring(0, m.index + m[1].length) + 'W' + o + s.substring(m.index + m[0].length); }
          var parts = s.split('-');
          for (var i = 0; i < parts.length; i++) {
            if (/^[ABC]{1,3}[12]$/i.test(parts[i])) { parts[i] = parts[i].slice(0, -1) + (parts[i].slice(-1) === '1' ? '2' : '1'); return parts.join('-'); }
          }
          return '';
        }
        // 對應 chart 的 CHART_ID：先找當天主表資料，沒有再問伺服器（op=chartid）
        function dFindChartId(name) {
          try {
            for (var i = 0; i < rawData.length; i++) if (String(rawData[i].CHART_NAME || '') === name && rawData[i].CHART_ID != null) return Promise.resolve(String(rawData[i].CHART_ID));
          } catch (e) {}
          return fetch(PAGE + '?op=chartid&name=' + encodeURIComponent(name) + '&_=' + Date.now(), { cache: 'no-store' })
            .then(function (r) { return r.json(); })
            .then(function (d) { return (d && d.ok && d.chartId) ? String(d.chartId) : null; })
            .catch(function () { return null; });
        }
        var _currentDetail = null; // 目前明細（含 NPW 對應欄位），對角度時要用

        function setText(id, value, pendingWhenEmpty) {
          var el = $(id);
          var text = value == null || String(value).trim() === '' ? '' : String(value);
          el.textContent = text || (pendingWhenEmpty ? '—' : '—');
          el.classList.remove('pending');
        }

        // MEASUREPU 顯示用：取 ^SP5^ 後面那段（如 KLA-Tencor^SP5^CUSFSCAN-B05 → CUSFSCAN-B05）；沿用 NPW
        function parseMeasurePuDetail(s) {
          if (s == null) return '';
          var str = String(s);
          var m = str.match(/\^SP5\^([^\^\s<]+)/i);
          if (m) return m[1];
          var i = str.lastIndexOf('^');
          return i >= 0 ? str.substring(i + 1) : str;
        }

        // NPW 的 NON-ADDER：CHART_NAME 含 U% 或 RANGE（與 NPW 的判定相同；後面可能還接 -[Partition Eng] 之類的尾綴）
        function isNonAdderName(chartName) {
          return /U%|RANGE/i.test(String(chartName || ''));
        }

        // EMST 的 Tool 名稱：
        //   ADDER     → Tool_name 原樣
        //   NON-ADDER → Tool_name + RECIPE 最後一個 '-' 之後的尾碼（限 1~3 個英文字母），例如 SACVD-B06 + STIUSG5.5K_6.0-A → SACVD-B06A
        //               Tool_name 本身已有 chamber 尾碼時不再加
        function emstToolName(tool, recipe, block) {
          tool = String(tool || '').trim().toUpperCase();
          if (block !== 'N' || !tool) return tool;
          if (/^[A-Z0-9]+-[A-Z]\d{1,2}[A-Z]+$/.test(tool)) return tool;
          var r = String(recipe || '').trim();
          var i = r.lastIndexOf('-');
          if (i < 0) return tool;
          var suffix = r.substring(i + 1).trim().toUpperCase();
          if (!/^[A-Z]{1,3}$/.test(suffix)) return tool;
          return tool + suffix;
        }

        // Tool_name 欄位：NON-ADDER 且 EMST Tool 不同時，一併標出
        function setToolCell(baseTool, emstTool) {
          var el = $('d-tool');
          el.classList.remove('pending');
          el.textContent = baseTool || '—';
          if (emstTool && emstTool !== String(baseTool || '').toUpperCase()) {
            el.textContent += '（EMST / wafer count 用 ' + emstTool + '）';
          }
        }

        // 給 EMST 公版用的 wafer count 字串：一筆就只給數字，多筆用「EQPID: 數字」分號串起
        // EMST 公版用的 wafer count 列：NISACVD 的計數器會同時列出 A-PM 與 B-PM，公版只填 B-PM 片數；
        // 沒有 B-PM 列（非 NISACVD 或 MF）就照原本全部列
        function emstWaferRows(rows) {
          var b = (rows || []).filter(function (r) { return String(r.DISP_METERTYPE || '').toUpperCase() === 'B-PM'; });
          return b.length ? b : (rows || []);
        }

        function waferCountSummary(rows) {
          if (!rows || !rows.length) return '';
          if (rows.length === 1) return fmtNum(rows[0].DATA_VAL);
          return rows.map(function (r) { return r.DISP_EQPID + ': ' + fmtNum(r.DATA_VAL); }).join('; ');
        }

        // SPC 系統 site：OXSE-A 系列在 12AP14，其餘 12AP58（沿用 NPW）
        function siteOf(processUnit) {
          return String(processUnit || '').trim().toUpperCase().indexOf('OXSE-A') === 0 ? '12AP14' : '12AP58';
        }

        function openDetail(row) {
          var seq = ++_detailSeq;
          var block = (row.__isAdder === true) ? 'A' : (row.__isAdder === false ? 'N' : (isNonAdderName(row.CHART_NAME) ? 'N' : 'A'));  // 以表格的 ADDER/NON-ADDER 為準
          var wmEnabled = true;  // 本頁無 section 概念：一律開對位置
          _currentDetail = { row: row, npw: null, ports: [], block: block, wm: wmEnabled };

          // 不開對角度的 section 把「點擊可對角度」提示藏起來
          var hints = document.querySelectorAll('#detail-modal .wm-hint');
          for (var h = 0; h < hints.length; h++) hints[h].hidden = !wmEnabled;

          // ADDER 顯示 PRE_Map + ADDER_Map；NON-ADDER 顯示 Profile
          $('d-block').textContent = block === 'N' ? 'NON-ADDER' : 'ADDER';
          $('d-block').className = 'block' + (block === 'N' ? ' non-adder' : '');
          $('d-grid').className = 'detail-grid' + (block === 'N' ? ' non-adder' : '') + (wmEnabled ? ' with-wm' : '');
          $('d-card-premap').hidden = block === 'N';
          $('d-card-addermap').hidden = block === 'N';
          $('d-card-profile').hidden = block !== 'N';
          $('d-card-wm').hidden = !wmEnabled;
          _currentDetail.wmImg = null;
          wmResetInline();

          // 先用清單已有的資料填，等 API 回來再補
          $('d-title').textContent = row.CHART_NAME || '(無 CHART_NAME)';
          $('d-subtitle').textContent = (row.OWNERDEPT || '') + ' · ' + (row.CREATE_TIME || '');
          setText('d-tool', row.PROCESSINGUNIT);
          setText('d-ids', row.UCHART_ID + ' / ' + row.CHART_SEQ);
          setText('d-lot', row.LOT);
          setText('d-recipe', row.RECIPE);
          setText('d-parameter', row.PARAMETER);
          setText('d-status', row.STATUS);
          setText('d-create', row.CREATE_TIME);
          setText('d-owner', row.CHART_OWNER);

          ['d-port', 'd-measure', 'd-wafer', 'd-mean', 'd-wafercount'].forEach(function (id) {
            $(id).textContent = '載入中…';
            $(id).className = 'v pending';
          });
          var wcEnabled = true;  // 一律查 wafer count
          _currentDetail.wc = wcEnabled;
          if (!wcEnabled) { $('d-wafercount').textContent = '—（此 section 尚未啟用）'; }
          $('d-premap').innerHTML = '載入中…';
          $('d-addermap').innerHTML = '載入中…';
          $('d-profile').innerHTML = '載入中…';
          $('d-trend-status').textContent = '載入中…';
          $('d-trend-range').textContent = '';
          $('d-trend2-status').textContent = '';
          $('d-spark-title').textContent = '';
          $('d-spark2-title').textContent = '';
          $('d-spark2-wrap').hidden = true;
          emstReset(row, block);

          dDestroySparks();

          $('detail-modal').hidden = false;
          document.body.style.overflow = 'hidden';

          var ids = { uchart_id: row.UCHART_ID, chart_seq: row.CHART_SEQ };
          var endDate = String(row.CREATE_TIME || '').substring(0, 10);
          // 打包並下載用：記下 alarm 日期，trend 的點位也留一份（cd.trendPts / cd.sibPts）
          var cd = _currentDetail;
          cd.endDate = endDate;
          dpkSetStatus('');
          $('d-pack').disabled = false;

          // 各來源耗時（伺服器端 / 含網路），用來判斷慢在哪一段
          _currentDetail.timing = {};
          _currentDetail.markTiming = null;
          $('d-timing').textContent = '';
          var tStart = Date.now();
          function markTiming(name, data) {
            if (seq !== _detailSeq) return;
            _currentDetail.timing[name] = { server: data && data.elapsedMs, total: Date.now() - tStart };
            $('d-timing').textContent = '耗時：' + Object.keys(_currentDetail.timing).map(function (k) {
              var t = _currentDetail.timing[k];
              return k + ' ' + fmtMs(t.server) + '/' + fmtMs(t.total);
            }).join(' · ') + '（伺服器/含等待）';
          }
          _currentDetail.markTiming = markTiming;

          // 從表格開啟時已知 PointValue / site / wafer（與表格縮圖相同的 key），
          // 不等明細查詢就先載 Map / Profile：直接命中表格已抓好的結果，立即顯示
          _currentDetail.mapsStarted = false;
          if (row.__pv !== undefined) {
            _currentDetail.mapsStarted = true;
            loadMaps(seq, {
              UCHART_ID: row.UCHART_ID, CHART_SEQ: row.CHART_SEQ,
              MEAN_VALUE: row.__pv, WAFER: row.__wafer, PROCESSUNIT: row.PROCESSINGUNIT
            });
          }

          // 明細（含 NPW 對應欄位）；沒有表格資料時才在這之後叫 Map 代理
          callApi('detail', ids)
            .then(function (data) {
              if (seq !== _detailSeq) return;
              markTiming('明細', data);
              var d = data.row || {};
              _currentDetail.npw = d;
              // 本頁的列資料沒有 LOT/RECIPE/STATUS/OWNER，改由明細回填（OCAP 是清單列自帶）
              row.LOT = d.LOT; row.RECIPE = d.RECIPE; row.STATUS = d.STATUS; row.CREATE_TIME = d.CREATE_TIME || d.NPW_UPDATE_TIME;
              row.CHART_OWNER = d.CHART_OWNER; row.OWNERDEPT = d.OWNERDEPT; row.PROCESSINGUNIT = row.PROCESSINGUNIT || d.PROCESSINGUNIT || d.PROCESSUNIT;
              setText('d-lot', row.LOT); setText('d-recipe', row.RECIPE); setText('d-parameter', d.PARAMETER || row.PARAMETER);
              setText('d-status', data.ocapFound ? row.STATUS : '（無 OCAP 紀錄）'); setText('d-create', row.CREATE_TIME); setText('d-owner', row.CHART_OWNER);
              $('d-subtitle').textContent = (row.OWNERDEPT || '') + ' · ' + (row.CREATE_TIME || '');

              // NPW 的 PROCESSUNIT 比 OCAP 的 PROCESSINGUNIT 完整（含 chamber 字母），有就用它
              setText('d-wafer', d.WAFER);
              setText('d-mean', d.MEAN_VALUE);

              // EMST 用的 Tool：ADDER 直接用 Tool_name；NON-ADDER 用 Tool_name + RECIPE 最後一段尾碼（SACVD-B06 + …-A → SACVD-B06A）
              var baseTool = d.PROCESSUNIT || d.PROCESSINGUNIT || row.PROCESSINGUNIT || '';
              var recipe = d.RECIPE || row.RECIPE || '';
              _currentDetail.emstTool = emstToolName(baseTool, recipe, block);
              setToolCell(baseTool, _currentDetail.emstTool);
              emstSetTool(_currentDetail.emstTool);

              // Measure_Tool：OCAP 的 MEAS_EQUIPMENT 優先，其次 NPW 的 MEASUREPU，最後等 Map 代理
              var meas = d.MEAS_EQUIPMENT || parseMeasurePuDetail(d.MEASUREPU);
              if (meas) setText('d-measure', meas);

              if (!_currentDetail.mapsStarted) loadMaps(seq, d);
              // wafer count 也用 EMST Tool 查（NON-ADDER 會查到 RECIPE 尾碼那個 chamber）
              if (wcEnabled) loadWaferCount(seq, _currentDetail.emstTool, recipe);
              emstLoadSaved(seq);
              cd.recipeReady = true; emstFillRemon(cd);
            })
            .catch(function (err) {
              if (seq !== _detailSeq) return;
              $('d-premap').textContent = '明細載入失敗：' + err.message;
              $('d-profile').textContent = '明細載入失敗：' + err.message;
              $('d-addermap').textContent = '—';
              ['d-measure', 'd-wafer', 'd-mean'].forEach(function (id) { setText(id, ''); });
              // 明細失敗時退回用清單上的 PROCESSINGUNIT / RECIPE
              _currentDetail.emstTool = emstToolName(row.PROCESSINGUNIT || '', row.RECIPE || '', block);
              setToolCell(row.PROCESSINGUNIT || '', _currentDetail.emstTool);
              emstSetTool(_currentDetail.emstTool);
              if (wcEnabled) loadWaferCount(seq, _currentDetail.emstTool, row.RECIPE);
              emstLoadSaved(seq);
              cd.recipeReady = true; emstFillRemon(cd);
            });

          // Port（跨庫查詢較慢）與 Trend chart 不依賴明細，平行載入
          callApi('port', ids)
            .then(function (data) {
              if (seq !== _detailSeq) return;
              markTiming('Port', data);
              _currentDetail.ports = data.ports || [];
              setText('d-port', _currentDetail.ports.join(', '));
              wmRefreshInline();
            })
            .catch(function () {
              if (seq !== _detailSeq) return;
              setText('d-port', '');
            });

          // Trend：本筆 alarm 的 chart（上）＋ S1/S2 對應 chart（下），同時載入
          var mySide = dSideOfName(row.CHART_NAME);
          var sibName = dSiblingName(row.CHART_NAME);
          var sibSide = sibName ? dSideOfName(sibName) : '';
          $('d-spark-title').innerHTML = (mySide ? escapeHtml(mySide) : 'Chart') + '<span class="cn">' + escapeHtml(row.CHART_NAME || '') + '</span><span class="me">（本筆 alarm）</span>';
          var sparkOpts = { block: block, uclLclPct: block === 'A' ? 0.10 : 0.01 };
          loadRetest(seq, cd, row, sibName, endDate);

          cd.pTrend = callApi('chartdata', { cid: row.UCHART_ID, end: endDate, days: TREND_DAYS })
            .then(function (data) {
              cd.trendPts = data.series || [];
              if (seq !== _detailSeq) return;
              markTiming('Trend', data);
              var pts = data.series || [];
              $('d-trend-range').textContent = data.start + ' ~ ' + data.end + '（' + pts.length + ' 點）';
              if (!pts.length) { $('d-trend-status').textContent = '此區間沒有趨勢資料'; return; }
              $('d-trend-status').textContent = '';
              _sparkInstance = drawSparkDetail($('d-spark'), pts, Object.assign({
                alarmSeq: String(row.CHART_SEQ),
                alarmDay: endDate
              }, sparkOpts));
            })
            .catch(function (err) {
              if (seq !== _detailSeq) return;
              $('d-trend-status').textContent = 'Trend chart 載入失敗：' + err.message;
            });

          if (sibName) {
            $('d-spark2-title').innerHTML = escapeHtml(sibSide) + '<span class="cn">' + escapeHtml(sibName) + '</span>';
            $('d-spark2-wrap').hidden = false;
            $('d-trend2-status').textContent = '載入中…';
            cd.pSib = dFindChartId(sibName)
              .then(function (cid2) {
                if (seq !== _detailSeq) return null;
                if (!cid2) { $('d-trend2-status').textContent = '找不到對應 chart（' + sibName + '）'; $('d-spark2-wrap').hidden = true; return null; }
                return callApi('chartdata', { cid: cid2, end: endDate, days: TREND_DAYS });
              })
              .then(function (data) {
                if (data) cd.sibPts = data.series || [];
                if (!data || seq !== _detailSeq) return;
                var pts = data.series || [];
                if (!pts.length) { $('d-trend2-status').textContent = '此區間沒有趨勢資料'; $('d-spark2-wrap').hidden = true; return; }
                $('d-trend2-status').textContent = '';
                _sparkInstance2 = drawSparkDetail($('d-spark2'), pts, Object.assign({ alarmDay: endDate }, sparkOpts));
              })
              .catch(function (err) {
                if (seq !== _detailSeq) return;
                $('d-trend2-status').textContent = '對應 chart 載入失敗：' + err.message;
              });
          }
        }

        // ===== EMST 填寫區塊 =====
        // 狀態：_emst.saved = 已有儲存過的內容（此時預填不覆蓋 Tool / Wafer count）；
        //       _emst.touched = 使用者已動過的欄位（自動預填不覆蓋使用者手打的值）
        var _emst = { saved: false, touched: {} };

        function emstReset(row, block) {
          _emst = { saved: false, touched: {} };
          $('emst-tool').value = String(row.PROCESSINGUNIT || '').toUpperCase();
          $('emst-wc').value = '';
          $('emst-item').value = '';
          $('emst-action').value = '4-1.';     // 公版 4/5 項預填編號，Enter 自動帶下一號（見 emstNumberedEnter）
          $('emst-followup').value = '5-1.';
          $('emst-meta').textContent = block === 'N' ? 'NON-ADDER：Tool 取 Tool_name + RECIPE 尾碼' : 'ADDER：Tool 取 Tool_name';
          dSetStatus($('emst-status'), '');
          $('emst-save').disabled = false;
        }

        function emstSetTool(tool) {
          if (_emst.saved || _emst.touched.tool) return;
          $('emst-tool').value = tool || '';
        }

        // Follow up 第一項自動帶重測 data：5-1.Remon (RECIPE) data (S1第一片,S2第一片; S1第二片,S2第二片; ...)
        //   值是重測 Map 那幾點的 MEAN_VALUE（ADDER 就是 PA 顆數），S1 / S2 依進點順序一對一配對；
        //   已有儲存內容、或使用者動過 Follow up 就不覆蓋。重測資料與明細（RECIPE）都到了才填。
        // 有加測 partition PA 時接著列 5-2、5-3…，每個 partition 一項，格式相同
        function emstRemonPairs(groups) {
          var cols = (groups || []).map(function (g) { return g.vals || []; });
          var n = cols.length ? Math.max.apply(null, cols.map(function (c) { return c.length; })) : 0;
          var pairs = [];
          for (var i = 0; i < n; i++) pairs.push(cols.map(function (c) { return (c[i] == null || c[i] === '') ? '-' : String(c[i]); }).join(','));
          return pairs.join('; ');
        }
        function emstRemonLine(cd) {
          if (!cd) return '';
          var items = [], main = emstRemonPairs(cd.retest);
          var recipe = String((cd.npw && cd.npw.RECIPE) || (cd.row && cd.row.RECIPE) || '').trim();
          if (main) items.push([recipe, main]);
          (cd.retestPart || []).forEach(function (pr) {
            var v = emstRemonPairs(pr);
            if (v) items.push([pr[0].recipe || pr[1].recipe || pr[0].part, v]);
          });
          return items.map(function (it, i) { return '5-' + (i + 1) + '.Remon (' + it[0] + ') data (' + it[1] + ')'; }).join('\n');
        }

        // 自動填：重測資料與明細（RECIPE）都到了才填
        function emstFillRemon(cd) {
          if (!cd || cd !== _currentDetail || _emst.saved || _emst.touched.followup) return;
          if (!cd.recipeReady) return;
          var line = emstRemonLine(cd);
          if (!line) return;
          var ta = $('emst-followup'), cur = ta.value.trim();
          // 只在還是預設值、或上一次自動填的內容時才寫入
          if (cur !== '' && cur !== '5-1.' && cur !== (_emst.remonAuto || '')) return;
          ta.value = line;
          _emst.remonAuto = line;
        }

        function emstSetWaferCount(text) {
          if (_emst.saved || _emst.touched.wc) return;
          $('emst-wc').value = text || '';
        }

        // 儲存檔以「alarm 日期」分檔（emst_data/yyyy-MM-dd EMST.json，一天所有 alarm 同一檔）
        function emstNoteUrl(row) {
          var d = String(row.CREATE_TIME || '').substring(0, 10);
          if (!/^\d{4}-\d{2}-\d{2}$/.test(d)) { var pick = document.getElementById('pickDate'); d = (pick && pick.value) || toISODateLocal(new Date()); }
          return EMST_NOTE_URL + '&uchart_id=' + encodeURIComponent(row.UCHART_ID) + '&chart_seq=' + encodeURIComponent(row.CHART_SEQ) + '&date=' + encodeURIComponent(d);
        }

        // 讀已儲存的內容；有的話四個欄位都用儲存值
        function emstLoadSaved(seq) {
          var row = _currentDetail && _currentDetail.row;
          if (!row) return;
          var url = emstNoteUrl(row) + '&_=' + Date.now();
          fetch(url, { method: 'GET' })
            .then(function (res) { return res.json(); })
            .then(function (data) {
              if (seq !== _detailSeq) return;
              if (!data || !data.ok) throw new Error((data && data.error) || 'HTTP 錯誤');
              if (!data.exists || !data.note) { dSetStatus($('emst-status'), '尚未儲存'); return; }
              var n = data.note;
              _emst.saved = true;
              $('emst-tool').value = n.tool || '';
              $('emst-wc').value = n.waferCount || '';
              $('emst-item').value = n.item || '';
              // 舊版公版 Action/Follow up 是 3-x./4-x.，載入時改成現行的 4-x./5-x.
              $('emst-action').value = emstRenumber(n.action, '3', '4') || '4-1.';
              $('emst-followup').value = emstRenumber(n.followUp, '4', '5') || '5-1.';
              dSetStatus($('emst-status'), '上次儲存：' + (n.updatedAt || ''), 'ok');
            })
            .catch(function (err) {
              if (seq !== _detailSeq) return;
              dSetStatus($('emst-status'), '讀取儲存內容失敗：' + err.message, 'error');
            });
        }

        function emstSave() {
          var row = _currentDetail && _currentDetail.row;
          if (!row) return;
          var seq = _detailSeq;
          var payload = {
            chart_name: row.CHART_NAME || '',
            block: _currentDetail.block === 'N' ? 'NON-ADDER' : 'ADDER',
            tool: $('emst-tool').value.trim(),
            waferCount: $('emst-wc').value.trim(),
            item: $('emst-item').value.trim(),
            action: $('emst-action').value.trim(),
            followUp: $('emst-followup').value.trim()
          };
          var url = emstNoteUrl(row);
          $('emst-save').disabled = true;
          dSetStatus($('emst-status'), '儲存中…');
          fetch(url, { method: 'POST', headers: { 'Content-Type': 'application/json; charset=utf-8' }, body: JSON.stringify(payload) })
            .then(function (res) { return res.json().then(function (d) { if (!res.ok || !d.ok) throw new Error(d.error || ('HTTP ' + res.status)); return d; }); })
            .then(function (data) {
              if (seq !== _detailSeq) return;
              _emst.saved = true;
              dSetStatus($('emst-status'), '已儲存：' + (data.note && data.note.updatedAt || '') + (data.file ? '（' + data.file + '）' : ''), 'ok');
            })
            .catch(function (err) {
              if (seq !== _detailSeq) return;
              dSetStatus($('emst-status'), '儲存失敗：' + err.message, 'error');
            })
            .then(function () { if (seq === _detailSeq) $('emst-save').disabled = false; });
        }

        // 組成公版文字並複製到剪貼簿
        // 4/5 項為多列內容：標題自成一列，4-1./5-1. 等每一列都放在標題下方
        function emstBlockLines(text) {
          var s = String(text || '').replace(/\r\n?/g, '\n').trim();
          return s ? '\n' + s : '';
        }
        // 3 Item 為自由文字：單列就接在標題後面，多列則和 4/5 一樣放在標題下方
        function emstItemText(text) {
          var s = String(text || '').replace(/\r\n?/g, '\n').trim();
          return s.indexOf('\n') >= 0 ? '\n' + s : (s ? ' ' + s : '');
        }
        // 把舊版儲存的 from-x. 列首編號改成 to-x.（如 3-1. → 4-1.）
        function emstRenumber(text, from, to) {
          return String(text || '').replace(new RegExp('^' + from + '-(\\d+)\\.', 'gm'), to + '-$1.');
        }
        function emstTemplateText() {
          return '1.Tool: ' + $('emst-tool').value.trim()
            + '\n2.Wafer count: ' + $('emst-wc').value.trim()
            + '\n3.Item:' + emstItemText($('emst-item').value)
            + '\n4.Action:' + emstBlockLines($('emst-action').value)
            + '\n5.Follow up:' + emstBlockLines($('emst-followup').value);
        }

        function emstCopy() {
          var text = emstTemplateText();
          var done = function () { dSetStatus($('emst-status'), '已複製公版文字', 'ok'); };
          var fail = function () { dSetStatus($('emst-status'), '複製失敗，請手動選取', 'error'); };
          if (navigator.clipboard && navigator.clipboard.writeText) {
            navigator.clipboard.writeText(text).then(done, function () { legacyCopy(text) ? done() : fail(); });
          } else {
            legacyCopy(text) ? done() : fail();
          }
        }

        function legacyCopy(text) {
          try {
            var ta = document.createElement('textarea');
            ta.value = text;
            ta.style.position = 'fixed'; ta.style.opacity = '0';
            document.body.appendChild(ta);
            ta.select();
            var ok = document.execCommand('copy');
            document.body.removeChild(ta);
            return ok;
          } catch (e) { return false; }
        }

        // PRE_Map / ADDER_Map / MeasurePU：透過本頁 op=mapinfo（伺服器端快取）抓 SPC 系統頁面
        // NON-ADDER 只用它補 Measure_Tool，圖改走 loadProfile
        // 走 fetchProxy / fetchProfile：與表格縮圖共用同一份 promise 快取，
        // 表格已載過的圖在明細裡立即出現；沒載過的插隊優先抓
        function loadMaps(seq, d) {
          var site = siteOf(d.PROCESSUNIT || d.PROCESSINGUNIT);
          var pv = d.MEAN_VALUE == null ? '' : String(d.MEAN_VALUE);
          var isNonAdder = _currentDetail && _currentDetail.block === 'N';
          // 打包並下載會用同一組條件再取一次（命中快取）
          if (_currentDetail) _currentDetail.mapArgs = { site: site, cid: String(d.UCHART_ID || ''), seq: String(d.CHART_SEQ || ''), pv: pv, wafer: d.WAFER == null ? '' : String(d.WAFER) };
          if (isNonAdder) loadProfile(seq, d, site, pv);

          fetchProxy(site, String(d.UCHART_ID || ''), String(d.CHART_SEQ || ''), pv, true)
            .then(function (p) {
              if (seq !== _detailSeq) return;
              if (!p || !p.ok) throw new Error((p && p.error) || 'proxy 回傳失敗');

              // Measure_Tool 若前面沒填到，用代理抓到的 MeasurePU
              if ($('d-measure').classList.contains('pending') || $('d-measure').textContent === '—') {
                setText('d-measure', p.measurePU ? parseMeasurePuDetail(p.measurePU) : '');
              }

              if (isNonAdder) return;  // NON-ADDER 沒有 PRE/ADDER Map

              $('d-premap').innerHTML = p.preMapImgUrl
                ? dMapThumbHtml(String(p.preMapImgUrl), 'PRE MAP')
                : '無 PRE_Map';

              if (p.adderMapImgUrl) {
                if (_currentDetail.wm) {
                  _currentDetail.wmImg = String(p.adderMapImgUrl);
                  wmRefreshInline();
                  $('d-addermap').innerHTML = dAdderMapThumbHtml(String(p.adderMapImgUrl));
                  $('d-addermap').querySelector('a.wm').addEventListener('click', function () {
                    wmOpenPopup(String(p.adderMapImgUrl));
                  });
                } else {
                  $('d-addermap').innerHTML = dPlainThumbHtml(String(p.adderMapImgUrl), 'ADDER MAP');
                }
              } else {
                $('d-addermap').textContent = '無 ADDER_Map';
                wmResetInline('無 ADDER_Map，無法對位置');
              }
            })
            .catch(function (err) {
              if (seq !== _detailSeq) return;
              if ($('d-measure').classList.contains('pending')) setText('d-measure', '');
              if (isNonAdder) return;
              $('d-premap').textContent = 'Map 載入失敗：' + err.message;
              $('d-addermap').textContent = '—';
            });
        }

        // RECIPE 含 XFER → 只看母機台（MF）；不含 → 只看 chamber
        function waferCountScope(recipe) {
          return /XFER/i.test(String(recipe || '')) ? 'MF' : 'CHAMBER';
        }

        // Wafer count：依 Tool_name 拆 chamber，列出累計片數 / SPEC（沿用 wafer_count 網站規則）；範圍由 RECIPE 決定
        function loadWaferCount(seq, tool, recipe) {
          if (!tool) { setText('d-wafercount', ''); return; }
          var scope = waferCountScope(recipe);
          callApi('wafercount', { tool: tool, scope: scope })
            .then(function (data) {
              if (seq !== _detailSeq) return;
              if (_currentDetail.markTiming) _currentDetail.markTiming('WaferCount', data);
              var el = $('d-wafercount');
              el.classList.remove('pending');
              if (!data.supported) { el.textContent = '—（無法解析 Tool_name：' + tool + '）'; return; }
              var finalScope = data.scope || scope;   // 後端可能因為沒有 chamber 字母而改成 MF
              var scopeText = finalScope === 'MF'
                ? (data.noSuffixAsMf ? 'MF，Tool_name 沒有 chamber 字母' : 'MF，RECIPE 含 XFER')
                : 'chamber';
              if (!data.rows || !data.rows.length) {
                el.textContent = '—（查無計數器資料，範圍：' + scopeText + '，查的是 ' + (data.mom || tool) + '）';
                return;
              }
              var notes = [];
              if (data.noSuffixAsMf) notes.push('Tool_name 沒有 chamber 字母，視為 MF');
              el.innerHTML = renderWaferCount(data) + (notes.length ? '<div class="wc-note">' + escapeHtml(notes.join('；')) + '</div>' : '');
              emstSetWaferCount(waferCountSummary(emstWaferRows(data.rows)));  // NISACVD 只填 B-PM 片數
            })
            .catch(function (err) {
              if (seq !== _detailSeq) return;
              var el = $('d-wafercount');
              el.classList.remove('pending');
              el.textContent = '載入失敗：' + err.message;
            });
        }

        function fmtNum(v) {
          if (v == null || v === '') return '';
          var n = Number(String(v).replace(/,/g, ''));
          return isFinite(n) ? n.toLocaleString() : String(v);
        }

        // 一行一個計數器：EQPID · METERTYPE  現值 / SPEC；經過的 chamber 標藍、達 SPEC 標紅
        function renderWaferCount(data) {
          var hit = {};
          (data.chambers || []).forEach(function (c) { hit[c] = true; });
          return data.rows.map(function (r) {
            var val = Number(String(r.DATA_VAL == null ? '' : r.DATA_VAL).replace(/,/g, ''));
            var spec = Number(String(r.SPEC_VAL == null ? '' : r.SPEC_VAL).replace(/,/g, ''));
            var over = isFinite(val) && isFinite(spec) && r.SPEC_VAL != null && r.SPEC_VAL !== '' && val >= spec;
            var cls = 'wc-line' + (hit[r.EQPID] ? ' hit' : '') + (over ? ' over' : '');
            return '<div class="' + cls + '">'
              + '<span class="wc-eq">' + escapeHtml(r.DISP_EQPID) + '</span>'
              + '<span class="wc-meter">' + escapeHtml(r.DISP_METERTYPE) + '</span>'
              + '<span class="wc-val">' + escapeHtml(fmtNum(r.DATA_VAL)) + '</span>'
              + '<span class="wc-spec">/ ' + (r.SPEC_VAL == null || r.SPEC_VAL === '' ? '—' : escapeHtml(fmtNum(r.SPEC_VAL))) + '</span>'
              + '</div>';
          }).join('');
        }

        // NON-ADDER Profile RAW 圖：後端 profileimg 抓 SPC 的 contour 頁，優先挑該 WAFER 的圖（沿用 NPW）
        function loadProfile(seq, d, site, pv) {
          fetchProfile(site, String(d.UCHART_ID || ''), String(d.CHART_SEQ || ''), pv, d.WAFER == null ? '' : String(d.WAFER), true)
            .then(function (p) {
              if (seq !== _detailSeq) return;
              if (!p || !p.ok) throw new Error((p && p.error) || 'profile 回傳失敗');
              if (!p.imgUrl) { $('d-profile').textContent = '無 Profile 圖'; wmResetInline('無 Profile 圖，無法對位置'); return; }
              if (_currentDetail.wm) {
                _currentDetail.wmImg = String(p.imgUrl);
                wmRefreshInline();
                $('d-profile').innerHTML = dProfileThumbHtml(String(p.imgUrl));
                $('d-profile').querySelector('a.wm').addEventListener('click', function () {
                  wmOpenPopup(String(p.imgUrl));
                });
              } else {
                $('d-profile').innerHTML = dPlainThumbHtml(String(p.imgUrl), 'Profile RAW');
              }
            })
            .catch(function (err) {
              if (seq !== _detailSeq) return;
              $('d-profile').textContent = 'Profile 載入失敗：' + err.message;
            });
        }

        // PRE_Map：點擊以 openie: 協定用 IE 開原圖（沿用 NPW 的做法，SPC 系統圖頁需要 IE）
        function dMapThumbHtml(imgUrl, alt) {
          return '<a class="zoom" href="openie:' + encodeURIComponent(imgUrl) + '" target="_blank" rel="noopener noreferrer" title="Open ' + escapeHtml(alt) + ' (IE)">'
            + '<img src="' + escapeHtml(imgUrl) + '" alt="' + escapeHtml(alt) + '" loading="lazy"></a>';
        }

        // 只顯示圖、不可點（不開對角度的 section 用）
        function dPlainThumbHtml(imgUrl, alt) {
          return '<img src="' + escapeHtml(imgUrl) + '" alt="' + escapeHtml(alt) + '" loading="lazy">';
        }

        // ADDER_Map：點擊開 Wafer Match 對角度
        function dAdderMapThumbHtml(imgUrl) {
          return '<a class="wm" href="javascript:void(0)" title="點擊對角度（Wafer Match）">'
            + '<img src="' + escapeHtml(imgUrl) + '" alt="ADDER MAP" loading="lazy"></a>';
        }

        // Profile：點擊開 Wafer Match 對角度（side / chamber / offset 由 CHART_NAME 推導）
        function dProfileThumbHtml(imgUrl) {
          return '<a class="wm" href="javascript:void(0)" title="點擊對角度（Wafer Match）">'
            + '<img src="' + escapeHtml(imgUrl) + '" alt="Profile RAW" loading="lazy"></a>';
        }

        function closeDetail() {
          _detailSeq++;
          wmResetInline();
          $('detail-modal').hidden = true;
          document.body.style.overflow = '';
          dDestroySparks();
        }

        // ===== Trend chart（Chart.js）：沿用 NPW 網站 drawSpark 的畫法 =====
        // 代表值（取最後一個有效的 CL 值）
        function reprValDetail(pts, key) {
          for (var i = pts.length - 1; i >= 0; i--) {
            var v = pts[i] && pts[i][key];
            if (v != null && isFinite(Number(v))) return Number(v);
          }
          return null;
        }

        // opts: { block:'A'|'N', uclLclPct, alarmSeq, alarmDay }
        //   ADDER(A)：MEAN_VALUE/UCL/XBAR(CL)/+1σ/+2σ，Y 軸 0 ~ UCL×(1+pct)
        //   NON-ADDER(N)：MEAN_VALUE/UCL/±2σ/±1σ/XBAR/LCL，Y 軸 LCL×(1-pct) ~ UCL×(1+pct)
        //   alarm 點（CHART_SEQ 相同、或當天 ALARM_COUNT>=1）標紅放大
        function drawSparkDetail(canvas, pts, opts) {
          if (!canvas || !window.Chart || !pts || !pts.length) return null;
          opts = opts || {};

          var yMin = null, yMax = null;
          if (opts.uclLclPct != null) {
            var u = reprValDetail(pts, 'ucl'), l = reprValDetail(pts, 'lcl');
            if (u != null) yMax = u * (1 + opts.uclLclPct);
            yMin = (opts.block === 'A') ? 0 : ((l != null) ? l * (1 - opts.uclLclPct) : 0);
          }
          var hasMin = yMin != null, hasMax = yMax != null;

          var labels = pts.map(function (p) { return String(p.d || '').replace('T', ' '); });
          var meanRaw = pts.map(function (p) { return p.mean == null ? null : Number(p.mean); });
          var ucl = pts.map(function (p) { return p.ucl == null ? null : Number(p.ucl); });
          var lcl = pts.map(function (p) { return p.lcl == null ? null : Number(p.lcl); });
          var cl  = pts.map(function (p) { return p.xbar == null ? null : Number(p.xbar); });

          var alarmPt = pts.map(function (p) {
            var sameSeq = opts.alarmSeq && String(p.seq) === String(opts.alarmSeq);
            var sameDay = opts.alarmDay && String(p.d || '').substring(0, 10) === opts.alarmDay && Number(p.alarm) >= 1;
            return !!(sameSeq || sameDay);
          });

          // 超出上下界的點裁到邊界並標紅（tooltip 仍顯示真值）
          var overTop  = meanRaw.map(function (v) { return hasMax && isFinite(v) && v !== null && v > yMax; });
          var underBot = meanRaw.map(function (v) { return hasMin && isFinite(v) && v !== null && v < yMin; });
          var mean = meanRaw.map(function (v, i) { return v == null ? null : (overTop[i] ? yMax : (underBot[i] ? yMin : v)); });
          var ptColor  = alarmPt.map(function (a, i) { return (a || overTop[i] || underBot[i]) ? 'red' : '#000'; });
          var ptRadius = alarmPt.map(function (a, i) { return (a || overTop[i] || underBot[i]) ? 5 : 3; });

          var yScale = { ticks: { font: { size: 9 } } };
          if (hasMin) yScale.min = yMin;
          if (hasMax) yScale.max = yMax;
          if (!hasMin && !hasMax) yScale.beginAtZero = true;

          var meanDs = {
            label: 'MEAN_VALUE', data: mean, borderColor: '#000', backgroundColor: 'rgba(0,0,0,0.1)',
            pointStyle: 'triangle', fill: false, tension: .2, borderWidth: 1.5,
            pointBackgroundColor: ptColor, pointBorderColor: ptColor, pointRadius: ptRadius, pointHoverRadius: 6
          };
          function line(label, data, color, dash, width) {
            return { label: label, data: data, borderColor: color, borderDash: dash, fill: false, pointRadius: 0, borderWidth: width || 1.2, spanGaps: true };
          }

          var datasets;
          if (opts.block === 'N') {
            var avg1  = pts.map(function (p) { return p.avg1  == null ? null : Number(p.avg1); });
            var avgn1 = pts.map(function (p) { return p.avgn1 == null ? null : Number(p.avgn1); });
            var avg2  = pts.map(function (p) { return p.avg2  == null ? null : Number(p.avg2); });
            var avgn2 = pts.map(function (p) { return p.avgn2 == null ? null : Number(p.avgn2); });
            datasets = [meanDs,
              line('UCL', ucl, 'red', [4, 2]),
              line('+2σ', avg2, 'orange', [6, 2]),
              line('+1σ', avg1, '#1976d2', [2, 2]),
              line('XBAR (CL)', cl, '#0f766e', [0, 0]),
              line('-1σ', avgn1, '#1976d2', [2, 2]),
              line('-2σ', avgn2, 'orange', [6, 2]),
              line('LCL', lcl, 'red', [4, 2])
            ];
          } else {
            var p1 = pts.map(function (p) { return (p.xbar == null || p.sigma == null) ? null : Number(p.xbar) + Number(p.sigma); });
            var p2 = pts.map(function (p) { return (p.xbar == null || p.sigma == null) ? null : Number(p.xbar) + 2 * Number(p.sigma); });
            datasets = [meanDs,
              line('UCL', ucl, 'red', [4, 2], 1.5),
              line('XBAR (CL)', cl, '#0f766e', [0, 0], 1.5),
              line('+1σ (XBAR+σ)', p1, '#1976d2', [2, 2], 1),
              line('+2σ (XBAR+2σ)', p2, 'orange', [6, 2], 1)
            ];
          }

          return new Chart(canvas.getContext('2d'), {
            type: 'line',
            data: { labels: labels, datasets: datasets },
            options: {
              animation: false, responsive: true, maintainAspectRatio: false,
              layout: { padding: { top: 4 } },
              plugins: {
                legend: { display: true, position: 'top', align: 'end', labels: { usePointStyle: true, pointStyle: 'line', boxWidth: 26, boxHeight: 8, padding: 8, font: { size: 9, weight: '700' } } },
                tooltip: { callbacks: { label: function (c) {
                  if (c.dataset.label === 'MEAN_VALUE') {
                    var rv = meanRaw[c.dataIndex];
                    var p = pts[c.dataIndex] || {};
                    return 'MEAN_VALUE: ' + (rv == null ? '-' : rv)
                      + (overTop[c.dataIndex] ? ' (>上限)' : (underBot[c.dataIndex] ? ' (<下限)' : ''))
                      + (p.lot ? '  LOT ' + p.lot : '') + (p.wafer ? '  W' + p.wafer : '');
                  }
                  return c.dataset.label + ': ' + c.formattedValue;
                } } }
              },
              scales: {
                x: { ticks: { font: { size: 8 }, maxRotation: 90, minRotation: 90, autoSkip: true, maxTicksLimit: 14 } },
                y: yScale
              }
            }
          });
        }

        // ===== 對角度（Wafer Match）：沿用 NPW 網站的參數推導 =====

        function wmParamsFor(imgUrl) {
          if (!_currentDetail) return null;
          var npw = _currentDetail.npw || {};
          var row = _currentDetail.row || {};
          var tool = npw.PROCESSUNIT || row.PROCESSINGUNIT || '';
          var port = (_currentDetail.ports || []).join(', ');
          var cname = row.CHART_NAME || '';
          return wmParamsCore(tool, port, cname, _currentDetail.block === 'N', imgUrl);
        }

        // 參數推導本體：明細目前這筆、以及打包時的另一個 side 都用它
        function wmParamsCore(tool, port, cname, isProfile, imgUrl) {
          var p = isProfile ? wmDeriveProfileParams(tool, port, cname) : wmDeriveParams(tool, port, cname);
          if (!p) return { error: '無法從 Tool_name / Port / CHART_NAME 推導對角度參數（Tool_name：' + tool + '）' };

          var offset = isProfile ? p.offset : 0;
          var qs = 'mode=' + encodeURIComponent(p.mode) + '&cass=' + encodeURIComponent(p.cass)
            + '&side=' + encodeURIComponent(p.side) + '&station=' + encodeURIComponent(p.station)
            + '&offset=' + encodeURIComponent(offset) + '&img=' + encodeURIComponent(imgUrl);
          var title = p.entity + '-B' + p.bnum + (p.letter || '') + '｜' + p.mode + '｜CASS ' + p.cass + '｜' + p.side + '｜' + p.station
            + (isProfile ? '｜offset ' + offset + '°' : '');
          return { qs: qs, title: title };
        }

        // 開完整的對位置視窗
        function wmOpenPopup(imgUrl) {
          var w = wmParamsFor(imgUrl);
          if (!w) return;
          if (w.error) { alert(w.error); return; }
          $('wmatchTitle').textContent = '對角度 · ' + w.title;
          $('wmatchFrame').src = 'WaferMatch.html?v=' + WM_VERSION + '&' + w.qs;
          $('wmatchModal').style.display = 'block';
        }

        // 內嵌在明細頁的小圖：圖片網址或 Port 有變就重算一次；src 沒變就不重載
        function wmResetInline(message) {
          var frame = $('d-wm-frame');
          frame.src = 'about:blank';
          frame.className = 'wm-inline blank';
          $('d-wm-placeholder').hidden = false;
          $('d-wm-placeholder').textContent = message || '等待 Map 載入…';
          $('d-wm-title').textContent = '點擊可放大';
        }

        function wmRefreshInline() {
          if (!_currentDetail || !_currentDetail.wm || !_currentDetail.wmImg) return;
          var w = wmParamsFor(_currentDetail.wmImg);
          if (!w || w.error) { wmResetInline(w ? w.error : ''); return; }
          var src = 'WaferMatch.html?v=' + WM_VERSION + '&embed=1&' + w.qs;
          var frame = $('d-wm-frame');
          if (frame.getAttribute('data-src') !== src) {
            frame.setAttribute('data-src', src);
            frame.src = src;
          }
          frame.className = 'wm-inline';
          wmFixInlineHeight();
          $('d-wm-placeholder').hidden = true;
          $('d-wm-title').textContent = w.title + '｜點擊可放大';
        }

        // 舊瀏覽器不支援 aspect-ratio 時，用 JS 依寬度算高度（版面圖是 600x850）
        function wmFixInlineHeight() {
          var frame = $('d-wm-frame');
          var supportsAspect = window.CSS && CSS.supports && CSS.supports('aspect-ratio', '1 / 1');
          if (supportsAspect || !frame.clientWidth) { frame.style.height = ''; return; }
          frame.style.height = Math.round(frame.clientWidth * 850 / 600) + 'px';
        }

        // iframe 載入後，由父頁直接整理裡面的畫面（同網域可以存取）：
        //   不管伺服器上的 WaferMatch.html 是不是有 embed 模式的新版，都把設定區與即時放大圖藏掉、重算縮放，
        //   並把點畫面接到開完整視窗。偵測到舊版時在卡片標題提醒重新部署。
        function wmInlineLoaded() {
          var frame = $('d-wm-frame');
          if (!frame.getAttribute('data-src') || !frame.src || /about:blank$/.test(frame.src)) return;
          var doc, win;
          try { doc = frame.contentDocument; win = frame.contentWindow; } catch (e) { return; }
          if (!doc || !doc.body) return;

          var isNew = doc.documentElement.classList.contains('embed');
          ['toolbar', 'live-panel'].forEach(function (id) {
            var el = doc.getElementById(id);
            if (el) { el.hidden = true; el.style.display = 'none'; }
          });
          var wrap = doc.getElementById('main-wrap');
          if (wrap) { wrap.style.margin = '0'; wrap.style.gap = '0'; }
          var box = doc.getElementById('canvas-container');
          if (box) { box.style.boxShadow = 'none'; box.style.borderRadius = '0'; box.style.cursor = 'pointer'; }
          doc.body.style.background = 'transparent';
          doc.body.style.overflow = 'hidden';
          try { if (typeof win.applyResponsiveScale === 'function') win.applyResponsiveScale(); } catch (e) {}

          if (!isNew) {
            // 舊版不會 postMessage，自己接點擊；並提醒伺服器上的檔案要更新
            var canvas = doc.getElementById('mainCanvas');
            if (canvas && !canvas.getAttribute('data-ocap-click')) {
              canvas.setAttribute('data-ocap-click', '1');
              canvas.addEventListener('click', function () { if (_currentDetail && _currentDetail.wmImg) wmOpenPopup(_currentDetail.wmImg); });
            }
            $('d-wm-title').textContent += '｜伺服器上的 WaferMatch.html 是舊版，請重新部署';
          }
        }

        // ===== 重測 Map：alarm 點之後 36 小時內的進點（S1 / S2 都列）=====
        //   例測間隔最短 2 天，36 小時內的進點都是重測 / 加測 / trouble shooting；相差 1 小時內算同一批
        //   另一個 side 沒有 alarm 時，以時間最接近本筆 alarm 的那一點當基準
        var RT_MAX = 12;   // 每個 side 最多顯示幾點

        function rtDayPlus(day, n) { var d = new Date(day + 'T00:00:00'); d.setDate(d.getDate() + n); return toISODateLocal(d); }

        function rtPickAfter(pts, startIdx, originT) {
          var out = [];
          for (var i = Math.max(0, startIdx); i < pts.length; i++) {
            var t = rtTs(pts[i].d);
            if (t == null) continue;
            if (t - originT > RT_WINDOW_MS) break;
            out.push(pts[i]);
          }
          return out;
        }

        function rtAnchorMine(pts, row, day) {
          var i;
          for (i = 0; i < pts.length; i++) if (String(pts[i].seq) === String(row.CHART_SEQ)) return i;
          for (i = pts.length - 1; i >= 0; i--) if (String(pts[i].d || '').substring(0, 10) === day && Number(pts[i].alarm) >= 1) return i;
          return -1;
        }

        // 回傳基準點的 index；-1 表示所有點都在 alarm 之後（從第一點開始算）
        function rtAnchorSib(pts, sibRow, T) {
          var i;
          if (sibRow) for (i = 0; i < pts.length; i++) if (String(pts[i].seq) === String(sibRow.chartSeq)) return i;
          var best = -1, bd = Infinity;
          for (i = 0; i < pts.length; i++) {
            var t = rtTs(pts[i].d);
            if (t == null) continue;
            var d = Math.abs(t - T);
            if (d <= RT_GAP_MS && d < bd) { bd = d; best = i; }
          }
          if (best >= 0) return best;
          for (i = pts.length - 1; i >= 0; i--) { var t2 = rtTs(pts[i].d); if (t2 != null && t2 <= T) return i; }
          return -1;
        }

        function rtIsNg(p, isN) {
          if (Number(p.alarm) >= 1) return true;
          var m = p.mean == null ? NaN : Number(p.mean);
          if (!isFinite(m)) return false;
          if (p.ucl != null && isFinite(Number(p.ucl)) && m > Number(p.ucl)) return true;
          if (isN && p.lcl != null && isFinite(Number(p.lcl)) && m < Number(p.lcl)) return true;
          return false;
        }

        function rtGroup(side, name, cid, site, pts, note, isN) {
          var batch = 1;
          return {
            side: side, name: name, cid: cid, site: site, note: note || '',
            more: Math.max(0, pts.length - RT_MAX),
            vals: pts.map(function (p) { return p.mean; }),   // 全部重測點的值（EMST Follow up 用，不受顯示上限影響）
            points: pts.slice(0, RT_MAX).map(function (p, i, arr) {
              // 批次：和前一點相差超過 1 小時就算下一批
              if (i === 0) batch = 1;
              else if (rtTs(p.d) - rtTs(arr[i - 1].d) > RT_GAP_MS) batch++;
              return {
                batch: batch,
                seq: String(p.seq), d: String(p.d || '').replace('T', ' '), mean: p.mean, lot: p.lot, wafer: p.wafer,
                ng: rtIsNg(p, isN), mt: String(p.mt || '').toUpperCase(), url: '', img: null
              };
            })
          };
        }

        function rtCaption(p) {
          var mean = p.mean == null ? '-' : String(p.mean);
          return {
            l1: String(p.d).substring(5, 16) + '　' + mean,
            l2: [p.lot ? 'LOT ' + p.lot : '', (p.wafer != null && p.wafer !== '') ? (/^\d+$/.test(String(p.wafer)) ? 'W' : '') + p.wafer : '', p.mt].filter(Boolean).join(' · ')
          };
        }

        // 依批次切成一行一行（每行最多 per 點）；每批第一行帶標題
        function rtLines(g, per) {
          var lines = [], cur = null;
          g.points.forEach(function (p) {
            if (!cur || cur.batch !== p.batch || cur.points.length >= per) {
              var first = !cur || cur.batch !== p.batch;
              cur = { batch: p.batch, label: first ? '第 ' + p.batch + ' 批　' + String(p.d).substring(5, 16) : '', points: [] };
              lines.push(cur);
            }
            cur.points.push(p);
          });
          return lines;
        }

        // 打包圖片用：各批次由左往右排進 per 欄的格子，整批放不下才換行（和明細卡片的排法一樣）
        function rtGrid(g, per) {
          var cells = [], row = 0, col = 0;
          rtLines(g, 99).forEach(function (ln) {
            if (col > 0 && col + ln.points.length > per) { row++; col = 0; }
            ln.points.forEach(function (p, i) {
              if (col >= per) { row++; col = 0; }
              cells.push({ p: p, row: row, col: col, label: i === 0 ? ln.label : '' });
              col++;
            });
          });
          return { cells: cells, rows: cells.length ? row + 1 : 0 };
        }

        function rtRender(cd, loading) {
          var html = '<div class="rt-pair">' + rtGroupsHtml(cd.retest || [], loading) + '</div>';
          var parts = cd.retestPart || [];
          if (parts.length) html += '<div class="rt-part-title">Partition PA</div>' + parts.map(function (pr) { return '<div class="rt-pair">' + rtGroupsHtml(pr, loading) + '</div>'; }).join('');
          if (cd.partNote) html += '<div class="map-hint" style="text-align:left;">' + escapeHtml(cd.partNote) + '</div>';
          $('d-retest').innerHTML = html;
        }

        function rtGroupsHtml(groups, loading) {
          return groups.map(function (g) {
            var h = '<div class="rt-group"><div class="spark-title">' + escapeHtml(g.side || 'Chart') + '<span class="cn">' + escapeHtml(g.name || '') + '</span></div>';
            if (!g.points.length) return h + '<div class="map-hint" style="text-align:left;">' + escapeHtml(g.note || '無重測點') + '</div></div>';
            h += '<div class="rt-batches">' + rtLines(g, 99).map(function (ln) {
              return '<div><div class="rt-batch">' + escapeHtml(ln.label) + '</div><div class="rt-row">' + ln.points.map(function (p) {
                var c = rtCaption(p);
                var pic = p.url
                  ? '<a href="' + escapeHtml(p.url) + '" target="_blank" rel="noopener noreferrer" title="開原圖"><img src="' + escapeHtml(p.url) + '" alt="重測 Map" loading="lazy"></a>'
                  : '<div class="rt-empty">' + (loading ? '載入中…' : '無 Map') + '</div>';
                return '<figure class="rt-item">' + pic + '<figcaption>' + escapeHtml(c.l1) + (p.ng ? ' <b class="ng">NG</b>' : '')
                  + '<br>' + escapeHtml(c.l2) + '</figcaption></figure>';
              }).join('') + '</div></div>';
            }).join('') + '</div>';
            if (g.more) h += '<div class="map-hint" style="text-align:left;">還有 ' + g.more + ' 點未顯示</div>';
            return h + '</div>';
          }).join('');
        }

        // 同機台同 chamber 的 partition PA chart 在 alarm 後 36 小時內的進點；回傳 [[S1 組, S2 組], …]，一個 partition 一對
        function loadPartitions(row, sibName, site, originT) {
          var tg = partTarget(row.CHART_NAME, row.PROCESSINGUNIT);
          if (!tg) return Promise.resolve([]);
          function ts(t) { var d = new Date(t); return toISODateLocal(d) + ' ' + [d.getHours(), d.getMinutes(), d.getSeconds()].map(function (n) { return (n < 10 ? '0' : '') + n; }).join(':'); }
          var url = PAGE + '?op=partpts&tool=' + encodeURIComponent(tg.tool) + '&ch=' + encodeURIComponent(tg.ch)
            + '&from=' + encodeURIComponent(ts(originT)) + '&to=' + encodeURIComponent(ts(originT + RT_WINDOW_MS)) + '&_=' + Date.now();
          return fetch(url, { cache: 'no-store' }).then(function (r) {
            // 舊版後端不認得 partpts，會直接回整頁 HTML
            return r.json().catch(function () { throw new Error('伺服器上的 .aspx.cs 還不是新版'); });
          }).then(function (data) {
            if (!data || data.ok !== true || !data.rows) throw new Error((data && data.error) || 'partpts 失敗');
            var by = {};
            data.rows.forEach(function (p) {
              var pi = partInfo(p.name);
              if (!pi || p.name === row.CHART_NAME || p.name === sibName) return;
              var o = by[pi.key] = by[pi.key] || { first: p.d, S1: null, S2: null };
              var g = o[pi.side] = o[pi.side] || { name: p.name, cid: String(p.cid), pts: [] };
              g.pts.push(p);
            });
            return Object.keys(by).sort(function (a, b) { return by[a].first < by[b].first ? -1 : (by[a].first > by[b].first ? 1 : (a < b ? -1 : 1)); }).map(function (k) {
              return ['S1', 'S2'].map(function (sd) {
                var x = by[k][sd];
                var g = rtGroup(sd, x ? x.name : k + '-W' + sd.slice(1), x ? x.cid : '', site, x ? x.pts : [], '無進點', false);
                g.recipe = x ? String(x.pts[0].recipe || '').trim() : '';
                g.part = k;
                return g;
              });
            });
          });
        }

        function loadRetest(seq, cd, row, sibName, endDate) {
          var isN = cd.block === 'N';
          $('d-retest').textContent = '載入中…';
          cd.retest = null; cd.retestPart = []; cd.partNote = '';
          cd.pRetest = Promise.resolve(sibName ? dFindChartId(sibName) : null).then(function (cid2) {
            var cids = [String(row.UCHART_ID)];
            if (cid2 && String(cid2) !== cids[0]) cids.push(String(cid2));
            // 取 alarm 日前 2 天 ~ 後 2 天：重測可能跨天
            var url = PAGE + '?op=chartdata&cids=' + encodeURIComponent(cids.join(',')) + '&end=' + encodeURIComponent(rtDayPlus(endDate, 2)) + '&days=5&_=' + Date.now();
            return fetch(url, { cache: 'no-store' }).then(function (r) { return r.json(); }).then(function (data) {
              if (!data || data.ok === false) throw new Error((data && data.error) || 'chartdata 失敗');
              var series = data.series || {};
              var site = siteOf(row.PROCESSINGUNIT);
              var mine = series[cids[0]] || [];
              var ai = rtAnchorMine(mine, row, endDate);
              var originT = ai >= 0 ? rtTs(mine[ai].d) : null;
              var groups = [rtGroup(dSideOfName(row.CHART_NAME), row.CHART_NAME || '', cids[0], site,
                originT == null ? [] : rtPickAfter(mine, ai + 1, originT), originT == null ? '找不到 alarm 點，無法判斷重測' : '', isN)];
              if (sibName) {
                var sp = cids.length > 1 ? (series[cids[1]] || []) : [];
                var picked = [];
                if (cids.length > 1 && originT != null) picked = rtPickAfter(sp, rtAnchorSib(sp, dpkFindSiblingRow(sibName, endDate, !isN), originT) + 1, originT);
                groups.push(rtGroup(dSideOfName(sibName), sibName, cids[1] || '', site, picked, cids.length > 1 ? '' : '找不到對應 chart', isN));
              }
              groups.sort(function (a, b) { return String(a.side) < String(b.side) ? -1 : (String(a.side) > String(b.side) ? 1 : 0); });
              cd.retest = groups;
              if (seq === _detailSeq) { rtRender(cd, true); emstFillRemon(cd); }

              function loadImgs(gs) {
                var jobs = [];
                gs.forEach(function (g) {
                  g.points.forEach(function (p) {
                    var pv = p.mean == null ? '' : String(p.mean);
                    var job = isN
                      ? fetchProfile(g.site, g.cid, p.seq, pv, p.wafer == null ? '' : String(p.wafer), true).then(function (r) { p.url = (r && r.ok && r.imgUrl) ? String(r.imgUrl) : ''; })
                      : fetchProxy(g.site, g.cid, p.seq, pv, true).then(function (r) { p.url = (r && r.ok && r.adderMapImgUrl) ? String(r.adderMapImgUrl) : ''; });
                    jobs.push(job.catch(function () {}));
                  });
                });
                return Promise.all(jobs);
              }
              // partition PA 只跟 ADDER（PA）有關；查詢失敗不影響一般重測
              var pPart = (isN || originT == null) ? Promise.resolve() : loadPartitions(row, sibName, site, originT).then(function (pairs) {
                cd.retestPart = pairs;
                if (seq === _detailSeq) { rtRender(cd, true); emstFillRemon(cd); }
                return loadImgs([].concat.apply([], pairs));
              }).catch(function (err) { cd.partNote = 'Partition PA 載入失敗：' + ((err && err.message) || err); });
              return Promise.all([loadImgs(groups), pPart]).then(function () { if (seq === _detailSeq) rtRender(cd, false); });
            });
          }).catch(function (err) {
            if (!cd.retest) cd.retest = [];
            if (seq === _detailSeq) $('d-retest').textContent = '重測資料載入失敗：' + ((err && err.message) || err);
          });
        }

        // ===== 打包並下載：Trend chart + Map + 對位置 合成一張 PNG =====
        //   Trend：S1 / S2 左右並排；Map、對位置：當天 NG 的 side 都放（S1/S2 同一天都 NG 就兩邊都有）
        //   SPC 的圖在另一台主機，直接畫進 canvas 會被瀏覽器擋下無法匯出，所以經本頁的 ?op=mapimg 取同網域的圖
        var DPK_FONT = '"Microsoft JhengHei","PingFang TC","Noto Sans TC",sans-serif';

        function dpkImgUrl(u) { return PAGE + '?op=mapimg&u=' + encodeURIComponent(u); }

        function dpkLoadImage(u) {
          return new Promise(function (resolve) {
            if (!u) { resolve(null); return; }
            var i = new Image(), done = false;
            function fin(v) { if (done) return; done = true; resolve(v); }
            i.onload = function () { fin(i.naturalWidth ? i : null); };
            i.onerror = function () { fin(null); };
            setTimeout(function () { fin(null); }, 30000);
            i.src = dpkImgUrl(u);
          });
        }

        function dpkSetStatus(text, kind) {
          var el = $('d-pack-status');
          el.textContent = text || '';
          el.className = 'pack-status' + (kind ? ' ' + kind : '');
        }

        // 同一天、同一區塊（ADDER / NON-ADDER）裡，對應 side 的 chart 有沒有也 alarm；有多筆取最晚的一筆
        function dpkFindSiblingRow(sibName, day, isAdder) {
          var best = null;
          Object.keys(_emstRows).forEach(function (k) {
            var r = _emstRows[k];
            if (String(r.chartName || '') !== sibName || !!r.isAdder !== isAdder) return;
            var hit = (r.dates || []).some(function (d) { return String(d).substring(0, 10) === day; });
            if (!hit) return;
            if (!best || String(r.ts || '') > String(best.ts || '')) best = r;
          });
          return best;
        }

        // 表格該列目前顯示的 Port（Port 是背景載入，以畫面上的值為準）
        function dpkPortsOfRow(r) {
          var ports = r.ports || '';
          try {
            var btns = document.querySelectorAll('button.emst-btn');
            for (var i = 0; i < btns.length; i++) {
              if (btns[i].getAttribute('data-pk') !== r.mkey) continue;
              var pc = btns[i].closest('tr').querySelector('td.port-cell');
              var t = pc ? pc.textContent.trim() : '';
              if (t && t !== '...') ports = t;
              break;
            }
          } catch (e) {}
          return ports;
        }

        // 用隱藏的 iframe 載 WaferMatch（embed 模式），圖載完後把版面圖複製出來
        function dpkRenderWm(qs) {
          return new Promise(function (resolve) {
            var f = document.createElement('iframe'), done = false, t0 = Date.now();
            f.setAttribute('aria-hidden', 'true');
            f.style.cssText = 'position:fixed;left:-10000px;top:0;width:600px;height:850px;border:0;';
            function finish(state) {
              if (done) return; done = true;
              var out = null;
              try {
                var c = f.contentDocument.getElementById('mainCanvas');
                if (c && c.width) {
                  out = document.createElement('canvas'); out.width = c.width; out.height = c.height;
                  var x = out.getContext('2d'); x.drawImage(c, 0, 0);
                  x.getImageData(0, 0, 1, 1);   // 圖若是跨網域的會在這裡丟錯，改當作失敗
                }
              } catch (e) { out = null; state = 'tainted'; }
              try { f.parentNode.removeChild(f); } catch (e) {}
              resolve({ canvas: out, state: state });
            }
            f.onload = function () {
              (function poll() {
                if (done) return;
                var st;
                try { st = f.contentWindow.__wmImgState; } catch (e) {}
                var waited = Date.now() - t0;
                // 舊版 WaferMatch.html 沒有 __wmImgState：等 3 秒就直接取圖
                if (st === 'ok' || st === 'error' || st === 'none' || (st === undefined && waited > 3000) || waited > 20000) {
                  setTimeout(function () { finish(st || 'timeout'); }, 60);
                  return;
                }
                setTimeout(poll, 100);
              })();
            };
            f.src = 'WaferMatch.html?v=' + WM_VERSION + '&embed=1&' + qs;
            document.body.appendChild(f);
            setTimeout(function () { finish('timeout'); }, 30000);
          });
        }

        // Trend chart 另外畫一張固定大小的（不直接截畫面上的，尺寸才一致）
        function dpkRenderTrend(pts, opts, w, h, scale) {
          var host = document.createElement('div');
          host.style.cssText = 'position:fixed;left:-10000px;top:0;width:' + w + 'px;height:' + h + 'px;';
          var c = document.createElement('canvas');
          host.appendChild(c); document.body.appendChild(host);
          var out = null, inst = null;
          try {
            inst = drawSparkDetail(c, pts, opts);
            if (inst) {
              inst.options.devicePixelRatio = scale;
              inst.resize(w, h);
              out = document.createElement('canvas'); out.width = c.width; out.height = c.height;
              out.getContext('2d').drawImage(c, 0, 0);
            }
          } catch (e) { out = null; }
          try { if (inst) inst.destroy(); } catch (e) {}
          try { document.body.removeChild(host); } catch (e) {}
          return out;
        }

        // 蒐集兩個 side 的資料：trend 點位、（NG 的 side）Map 圖與對位置圖
        function dpkCollect(cd) {
          var row = cd.row, isN = cd.block === 'N';
          var myName = row.CHART_NAME || '';
          var sibName = dSiblingName(myName);
          var sibRow = sibName ? dpkFindSiblingRow(sibName, cd.endDate, !isN) : null;
          var warn = [];

          var mine = {
            side: dSideOfName(myName), name: myName, ng: true, me: true,
            tool: (cd.npw && cd.npw.PROCESSUNIT) || row.PROCESSINGUNIT || '',
            port: (cd.ports || []).join(', '),
            map: cd.mapArgs || null, alarmSeq: String(row.CHART_SEQ || '')
          };
          var sides = [mine], sib = null;
          if (sibName) {
            sib = { side: dSideOfName(sibName), name: sibName, ng: !!sibRow, me: false };
            if (sibRow) {
              sib.tool = sibRow.processUnit || '';
              sib.port = dpkPortsOfRow(sibRow);
              sib.alarmSeq = String(sibRow.chartSeq || '');
              sib.map = {
                site: siteOf(sibRow.processUnit), cid: String(sibRow.chartId || ''), seq: String(sibRow.chartSeq || ''),
                pv: sibRow.pointValue == null ? '' : String(sibRow.pointValue),
                wafer: sibRow.wafer == null ? '' : String(sibRow.wafer)
              };
            }
            sides.push(sib);
          }
          sides.sort(function (a, b) { return String(a.side) < String(b.side) ? -1 : (String(a.side) > String(b.side) ? 1 : 0); });

          function sideAssets(s) {
            if (!s.ng) return Promise.resolve();
            if (!s.map || !s.map.cid || !s.map.seq) { s.maps = []; warn.push((s.side || 'Chart') + ' 沒有 Map 查詢條件'); return Promise.resolve(); }
            var a = s.map, urls;
            var p = isN
              ? fetchProfile(a.site, a.cid, a.seq, a.pv, a.wafer, true).then(function (r) {
                  var u = (r && r.ok && r.imgUrl) ? String(r.imgUrl) : '';
                  urls = [{ label: 'Profile', url: u }]; s.wmImg = u;
                })
              : fetchProxy(a.site, a.cid, a.seq, a.pv, true).then(function (r) {
                  var pre = (r && r.ok && r.preMapImgUrl) ? String(r.preMapImgUrl) : '';
                  var add = (r && r.ok && r.adderMapImgUrl) ? String(r.adderMapImgUrl) : '';
                  urls = [{ label: 'PRE_Map', url: pre }, { label: 'ADDER_Map', url: add }]; s.wmImg = add;
                });
            return p.then(function () {
              return Promise.all(urls.map(function (m) { return dpkLoadImage(m.url); }));
            }).then(function (imgs) {
              s.maps = urls.map(function (m, i) { return { label: m.label, url: m.url, img: imgs[i] }; });
              if (s.maps.some(function (m) { return m.url && !m.img; })) warn.push((s.side || 'Chart') + ' 的 Map 圖載入失敗');
              if (!s.wmImg) { s.wm = { error: '無 ' + (isN ? 'Profile' : 'ADDER_Map') + '，無法對位置' }; return null; }
              var w = wmParamsCore(s.tool, s.port, s.name, isN, dpkImgUrl(s.wmImg));
              if (!w || w.error) { s.wm = { error: (w && w.error) || '無法推導對位置參數' }; return null; }
              return dpkRenderWm(w.qs).then(function (r) {
                s.wm = { canvas: r.canvas, title: w.title };
                if (!r.canvas) { s.wm.error = '對位置圖產生失敗'; warn.push((s.side || 'Chart') + ' 的對位置圖產生失敗'); }
                else if (r.state !== 'ok') warn.push((s.side || 'Chart') + ' 的對位置圖沒有載到 Map');
              });
            });
          }

          var retest = [];
          return Promise.all([cd.pTrend || Promise.resolve(), cd.pSib || Promise.resolve(), cd.pRetest || Promise.resolve()]).then(function () {
            mine.pts = cd.trendPts || [];
            if (sib) sib.pts = cd.sibPts || [];
            retest = (cd.retest || []).concat([].concat.apply([], cd.retestPart || []));
            var rtJobs = [];
            retest.forEach(function (g) {
              g.points.forEach(function (p) {
                rtJobs.push(dpkLoadImage(p.url).then(function (img) { p.img = img; }));
              });
            });
            return Promise.all(sides.map(sideAssets).concat(rtJobs));
          }).then(function () {
            if (retest.some(function (g) { return g.points.some(function (p) { return p.url && !p.img; }); })) warn.push('重測 Map 圖載入失敗');
            if (cd.partNote) warn.push(cd.partNote);
            return { sides: sides, warn: warn, retest: retest, retestPairs: [cd.retest || []].concat(cd.retestPart || []) };
          });
        }

        // 明細上方的欄位（取畫面上已載入的值）
        function dpkInfoItems() {
          var defs = [['Port', 'd-port'], ['Measure_Tool', 'd-measure'], ['LOT', 'd-lot'], ['WAFER', 'd-wafer'], ['RECIPE', 'd-recipe'],
                      ['PARAMETER', 'd-parameter'], ['MEAN_VALUE', 'd-mean'], ['CREATE_TIME', 'd-create'], ['STATUS', 'd-status'], ['Wafer count', 'd-wafercount']];
          var out = [];
          defs.forEach(function (d) {
            var t = String(($(d[1]) && $(d[1]).textContent) || '').replace(/\s+/g, ' ').trim();
            if (!t || t === '—' || t === '-' || /^載入中/.test(t) || /載入失敗/.test(t)) return;
            out.push(d[0] + '：' + t);
          });
          return out;
        }

        function dpkWrap(ctx, items, maxW, sep) {
          var lines = [], cur = '';
          items.forEach(function (it) {
            var next = cur ? cur + sep + it : it;
            if (cur && ctx.measureText(next).width > maxW) { lines.push(cur); cur = it; } else cur = next;
          });
          if (cur) lines.push(cur);
          return lines;
        }

        function dpkFitText(ctx, text, maxW) {
          text = String(text || '');
          if (ctx.measureText(text).width <= maxW) return text;
          while (text.length > 1 && ctx.measureText(text + '…').width > maxW) text = text.slice(0, -1);
          return text + '…';
        }

        function dpkCompose(cd, parts) {
          var S = 2, W = 1640, PAD = 24, GAP = 24, IW = W - PAD * 2, HALF = (IW - GAP) / 2;
          var TREND_H = 320, WM_W = 600, WM_H = 850, LABEL_H = 22, SEC_H = 30, EMPTY_H = 160;
          var isN = cd.block === 'N';
          var sides = parts.sides;
          var ng = sides.filter(function (s) { return s.ng; });
          var two = ng.length === 2;
          var toolText = String(($('d-tool') && $('d-tool').textContent) || cd.row.PROCESSINGUNIT || '').replace(/\s+/g, ' ').trim();

          var mctx = document.createElement('canvas').getContext('2d');
          mctx.font = '14px ' + DPK_FONT;
          var infoLines = dpkWrap(mctx, dpkInfoItems(), IW, '　|　');

          // ---- Trend ----
          var trends = sides.filter(function (s) { return s.pts && s.pts.length; });
          var trendW = sides.length === 2 ? HALF : IW;
          trends.forEach(function (s) {
            s.trendCanvas = dpkRenderTrend(s.pts, {
              block: cd.block, uclLclPct: isN ? 0.01 : 0.10,
              alarmSeq: s.ng ? s.alarmSeq : '', alarmDay: cd.endDate
            }, trendW, TREND_H, S);
          });

          // ---- Map：每個 NG 的 side 一組 ----
          var mapCells = [];
          ng.forEach(function (s) { (s.maps || []).forEach(function (m) { mapCells.push({ side: s, m: m }); }); });
          var perSide = isN ? 1 : 2;
          var groupW = two ? HALF : IW;
          var cellW = Math.min(isN ? 760 : 520, (groupW - GAP * (perSide - 1)) / perSide);
          var mapRowH = 0;
          mapCells.forEach(function (c) {
            var h = c.m.img ? cellW * c.m.img.naturalHeight / c.m.img.naturalWidth : EMPTY_H;
            mapRowH = Math.max(mapRowH, Math.min(760, h));
          });
          if (!mapCells.length) mapRowH = 40;

          // ---- 重測 Map：每個 side 一組，小圖排成格子 ----
          // 第一對是同一張 chart 的重測，之後每個 partition PA 一對；格子寬度固定（單一 side 一列 8 格、兩個 side 各 4 格）
          var rtPairs = parts.retestPairs || [];
          var rtCellW = (HALF - GAP * 3) / 4, rtImgH = 0, RT_BATCH_H = 18;
          (parts.retest || []).forEach(function (g) {
            g.points.forEach(function (p) {
              rtImgH = Math.max(rtImgH, p.img ? Math.min(rtCellW * 1.5, rtCellW * p.img.naturalHeight / p.img.naturalWidth) : 110);
            });
          });
          var rtCellH = RT_BATCH_H + rtImgH + 60, rtH = 0;
          rtPairs.forEach(function (rt) {
            var rows = 0;
            rt.forEach(function (g) { g.grid = rtGrid(g, rt.length === 2 ? 4 : 8); rows = Math.max(rows, g.grid.rows); });
            rt.h = LABEL_H + (rows ? rows * rtCellH : 26);
            rtH += rt.h;
          });
          if (rtPairs.length > 1) rtH += 26;   // 「Partition PA」小標

          var wmSides = ng;
          var wmRowH = wmSides.some(function (s) { return s.wm && s.wm.canvas; }) ? WM_H : EMPTY_H;

          var H = PAD + 34 + infoLines.length * 22 + 12
                + SEC_H + LABEL_H + TREND_H + GAP
                + SEC_H + LABEL_H + mapRowH + GAP
                + SEC_H + rtH + GAP
                + SEC_H + LABEL_H + wmRowH + GAP
                + 20 + PAD;

          var canvas = document.createElement('canvas');
          canvas.width = W * S; canvas.height = Math.ceil(H) * S;
          var ctx = canvas.getContext('2d');
          ctx.scale(S, S);
          ctx.fillStyle = '#fff'; ctx.fillRect(0, 0, W, H);
          ctx.textBaseline = 'middle';

          function text(t, x, y, font, color, align) {
            ctx.font = font + ' ' + DPK_FONT; ctx.fillStyle = color || '#111'; ctx.textAlign = align || 'left';
            ctx.fillText(t, x, y);
          }
          function section(title, y) {
            ctx.fillStyle = '#1565c0'; ctx.fillRect(PAD, y + 4, 5, SEC_H - 10);
            text(title, PAD + 12, y + SEC_H / 2, 'bold 17px', '#0d47a1');
            ctx.strokeStyle = '#d0d7e2'; ctx.lineWidth = 1;
            ctx.beginPath(); ctx.moveTo(PAD, y + SEC_H - 0.5); ctx.lineTo(W - PAD, y + SEC_H - 0.5); ctx.stroke();
          }
          function box(x, y, w, h, msg) {
            ctx.fillStyle = '#f5f7fa'; ctx.fillRect(x, y, w, h);
            ctx.strokeStyle = '#d0d7e2'; ctx.lineWidth = 1; ctx.strokeRect(x + 0.5, y + 0.5, w - 1, h - 1);
            if (msg) text(msg, x + w / 2, y + h / 2, '14px', '#888', 'center');
          }
          function sideLabel(s, extra, x, y, w) {
            var head = (s.side || 'Chart') + (extra ? '｜' + extra : '');
            ctx.font = 'bold 14px ' + DPK_FONT;
            var hw = ctx.measureText(head).width;
            text(head, x, y + LABEL_H / 2, 'bold 14px', '#0f4aa8');
            var tag = s.ng ? '　NG' : '';
            ctx.font = '13px ' + DPK_FONT;
            var tagW = tag ? ctx.measureText(tag).width + 6 : 0;
            var nm = dpkFitText(ctx, s.name, Math.max(40, w - hw - 12 - tagW));
            text(nm, x + hw + 10, y + LABEL_H / 2, '13px', '#444');
            if (tag) text(tag, x + hw + 10 + ctx.measureText(nm).width, y + LABEL_H / 2, 'bold 13px', '#c00');
          }
          // 每個 side 佔的橫向範圍：兩個 side 都有東西時 S1 左、S2 右；只有一個就用整排
          function slotX(i, n) { return n === 2 ? PAD + i * (HALF + GAP) : PAD; }

          // ---- 標題 ----
          var y = PAD;
          ctx.font = 'bold 22px ' + DPK_FONT;
          text(dpkFitText(ctx, (isN ? 'NON-ADDER' : 'ADDER') + '｜' + toolText + '｜' + (cd.endDate || ''), IW), PAD, y + 15, 'bold 22px', '#111');
          y += 34;
          infoLines.forEach(function (l) { text(l, PAD, y + 11, '14px', '#333'); y += 22; });
          y += 12;

          // ---- Trend ----
          section('Trend Chart' + (sides.length === 2 ? '（S1 / S2）' : ''), y); y += SEC_H;
          sides.forEach(function (s, i) {
            var x = slotX(i, sides.length);
            sideLabel(s, '', x, y, trendW);
            if (s.trendCanvas) ctx.drawImage(s.trendCanvas, x, y + LABEL_H, trendW, TREND_H);
            else box(x, y + LABEL_H, trendW, TREND_H, '無趨勢資料');
          });
          y += LABEL_H + TREND_H + GAP;

          // ---- Map ----
          section(isN ? 'Profile' : 'Map（PRE_Map / ADDER_Map）', y); y += SEC_H;
          if (!mapCells.length) text('沒有 Map 資料', PAD, y + LABEL_H + 20, '14px', '#888');
          ng.forEach(function (s, i) {
            var cells = s.maps || [];
            var gx = slotX(i, ng.length);
            var total = cells.length * cellW + (cells.length - 1) * GAP;
            var x0 = gx + (groupW - total) / 2;
            cells.forEach(function (m, k) {
              var x = x0 + k * (cellW + GAP);
              sideLabel(s, m.label, x, y, cellW);
              if (m.img) {
                var r = Math.min(cellW / m.img.naturalWidth, mapRowH / m.img.naturalHeight);
                var dw = m.img.naturalWidth * r, dh = m.img.naturalHeight * r;
                ctx.drawImage(m.img, x + (cellW - dw) / 2, y + LABEL_H, dw, dh);
              } else {
                box(x, y + LABEL_H, cellW, Math.min(mapRowH, EMPTY_H), m.url ? '圖片載入失敗' : ('無 ' + m.label));
              }
            });
          });
          y += LABEL_H + mapRowH + GAP;

          // ---- 對位置 ----
          section('對位置', y); y += SEC_H;
          wmSides.forEach(function (s, i) {
            var gx = slotX(i, wmSides.length);
            var x = gx + (groupW - WM_W) / 2;
            var wm = s.wm || { error: '沒有對位置資料' };
            sideLabel({ side: s.side, name: wm.title || s.name, ng: false }, '', x, y, WM_W);
            if (wm.canvas) {
              ctx.drawImage(wm.canvas, x, y + LABEL_H, WM_W, WM_H);
              ctx.strokeStyle = '#d0d7e2'; ctx.lineWidth = 1; ctx.strokeRect(x + 0.5, y + LABEL_H + 0.5, WM_W - 1, WM_H - 1);
            } else {
              box(x, y + LABEL_H, WM_W, EMPTY_H, wm.error || '對位置圖產生失敗');
            }
          });
          y += LABEL_H + wmRowH + GAP;

          // ---- 重測 Map ----
          section('重測 ' + (isN ? 'Profile' : 'Map') + '（alarm 後 36 小時內的進點）', y); y += SEC_H;
          rtPairs.forEach(function (rt, ri) {
          if (ri === 1) { text('Partition PA', PAD, y + 13, 'bold 14px', '#344054'); y += 26; }
          if (!rt.length) text('無重測點', PAD, y + LABEL_H / 2, '14px', '#888');
          rt.forEach(function (g, i) {
            var gx = slotX(i, rt.length);
            sideLabel({ side: g.side, name: g.name, ng: false }, '', gx, y, rt.length === 2 ? HALF : IW);
            if (!g.points.length) { text(g.note || '無重測點', gx, y + LABEL_H + 12, '14px', '#888'); return; }
            g.grid.cells.forEach(function (cell) {
              var p = cell.p;
              var x = gx + cell.col * (rtCellW + GAP), ly = y + LABEL_H + cell.row * rtCellH, cy = ly + RT_BATCH_H;
              if (cell.label) text(cell.label, x, ly + RT_BATCH_H / 2, 'bold 12px', '#475467');
              if (p.img) {
                var r = Math.min(rtCellW / p.img.naturalWidth, rtImgH / p.img.naturalHeight);
                var dw = p.img.naturalWidth * r, dh = p.img.naturalHeight * r;
                ctx.drawImage(p.img, x + (rtCellW - dw) / 2, cy, dw, dh);
              } else {
                box(x, cy, rtCellW, Math.min(rtImgH, 110), p.url ? '圖片載入失敗' : '無 Map');
              }
              var c = rtCaption(p);
              ctx.font = '12px ' + DPK_FONT;
              var l1 = c.l1 + (p.ng ? '　' : ''), w1 = ctx.measureText(l1).width;
              ctx.font = 'bold 12px ' + DPK_FONT;
              var wn = p.ng ? ctx.measureText('NG').width : 0;
              var sx = x + (rtCellW - w1 - wn) / 2;
              text(l1, sx, cy + rtImgH + 12, '12px', '#333');
              if (p.ng) text('NG', sx + w1, cy + rtImgH + 12, 'bold 12px', '#c00');
              // LOT 一行、WAFER 與類型一行，格子較窄才不會被截掉
              var parts2 = c.l2.split(' · '), lotLine = p.lot ? parts2.shift() : '';
              [lotLine, parts2.join(' · ')].filter(Boolean).forEach(function (t, i) {
                ctx.font = '11px ' + DPK_FONT;
                text(dpkFitText(ctx, t, rtCellW + 16), x + rtCellW / 2, cy + rtImgH + 28 + i * 15, '11px', '#666', 'center');
              });
            });
          });
          y += rt.h;
          });
          y += GAP;

          var now = new Date();
          function p2(n) { return (n < 10 ? '0' : '') + n; }
          text('產生時間 ' + now.getFullYear() + '-' + p2(now.getMonth() + 1) + '-' + p2(now.getDate()) + ' ' + p2(now.getHours()) + ':' + p2(now.getMinutes()),
               W - PAD, y + 10, '12px', '#888', 'right');
          return canvas;
        }

        function dpkFileName(cd) {
          // Tool_name 欄可能帶「（EMST / wafer count 用 …）」的說明，檔名只取前面的機台名；% 不能當檔名
          var tool = String(($('d-tool') && $('d-tool').textContent) || cd.row.PROCESSINGUNIT || '').split('（')[0].trim();
          var raw = ['EMST', tool, cd.endDate || '', cd.row.CHART_NAME || ''].filter(Boolean).join('_');
          return raw.replace(/%/g, 'pct').replace(/[\\\/:*?"<>|\s]+/g, '_').substring(0, 150) + '.png';
        }

        function dpkBuild() {
          var cd = _currentDetail;
          if (!cd || !cd.row) return;
          var btn = $('d-pack');
          btn.disabled = true;
          dpkSetStatus('打包中，請稍候…');
          var result = null;
          dpkCollect(cd)
            .then(function (parts) {
              result = parts;
              var canvas = dpkCompose(cd, parts);
              return new Promise(function (resolve, reject) {
                try { canvas.toBlob(function (b) { if (b) resolve(b); else reject(new Error('圖片產生失敗')); }, 'image/png'); }
                catch (e) { reject(e); }
              });
            })
            .then(function (blob) {
              var url = URL.createObjectURL(blob);
              var a = document.createElement('a');
              a.href = url; a.download = dpkFileName(cd);
              document.body.appendChild(a); a.click(); document.body.removeChild(a);
              setTimeout(function () { URL.revokeObjectURL(url); }, 60000);
              if (result.warn.length) dpkSetStatus('已下載，但 ' + result.warn.join('；'), 'warn');
              else dpkSetStatus('已下載', 'ok');
            })
            .catch(function (err) { dpkSetStatus('打包失敗：' + ((err && err.message) || err), 'warn'); })
            .then(function () { btn.disabled = false; });
        }

        // ---- 綁定（modal 標記在本 script 之後，首次開啟時才綁）與本頁入口 ----
        // 公版 3/4 項的輸入格：Enter 換行時自動帶出下一個編號（3-1. → 3-2. → …）。
        // 下一號 = 目前內容裡最大的「N-k.」+1；空白時直接給 N-1.；Shift+Enter / 中文輸入法選字中不觸發
        function emstNumberedEnter(ta, n) {
          ta.addEventListener('keydown', function (e) {
            if (e.key !== 'Enter' || e.shiftKey || e.ctrlKey || e.altKey || e.isComposing) return;
            e.preventDefault();
            var v = ta.value, re = new RegExp('^' + n + '-(\\d+)\\.', 'gm'), m, max = 0;
            while ((m = re.exec(v))) max = Math.max(max, parseInt(m[1], 10));
            var ins = (v.trim() === '' ? '' : '\n') + n + '-' + (max + 1) + '.';
            var s = ta.selectionStart, en = ta.selectionEnd;
            ta.value = v.substring(0, s) + ins + v.substring(en);
            ta.selectionStart = ta.selectionEnd = s + ins.length;
          });
        }

        var _dBound = false;
        function dBindOnce() {
            if (_dBound) return; _dBound = true;
            $('d-close').addEventListener('click', closeDetail);
            $('d-pack').addEventListener('click', dpkBuild);
            $('emst-save').addEventListener('click', emstSave);
            $('emst-copy').addEventListener('click', emstCopy);
            $('emst-tool').addEventListener('input', function () { _emst.touched.tool = true; });
            $('emst-wc').addEventListener('input', function () { _emst.touched.wc = true; });
            $('emst-followup').addEventListener('input', function () { _emst.touched.followup = true; });
            emstNumberedEnter($('emst-action'), '4');
            emstNumberedEnter($('emst-followup'), '5');
            $('detail-modal').addEventListener('click', function (e) { if (e.target === this) closeDetail(); });
            window.addEventListener('message', function (e) {
                if (e.data && e.data.type === 'wm-open' && _currentDetail && _currentDetail.wmImg) wmOpenPopup(_currentDetail.wmImg);
            });
            $('d-wm-frame').addEventListener('load', wmInlineLoaded);
            window.addEventListener('resize', wmFixInlineHeight);
        }
        const _emstRows = {};   // mkey -> 表格該列資料（建表時登錄）
        window.emstOpen = function (btn) {
            var r = _emstRows[btn.getAttribute('data-pk') || ''];
            if (!r) { alert('找不到此列資料，請重新整理'); return; }
            var ports = r.ports || '';
            try { var pc = btn.closest('tr').querySelector('td.port-cell'); var t = pc ? pc.textContent.trim() : ''; if (t && t !== '...') ports = t; } catch (e) {}
            dBindOnce();
            var dates = (r.dates && r.dates.length) ? r.dates : [];
            openDetail({
                UCHART_ID: String(r.chartId || ''), CHART_SEQ: String(r.chartSeq || ''), CHART_NAME: r.chartName || '',
                OWNERDEPT: '', CREATE_TIME: dates.length ? dates[dates.length - 1] : toISODateLocal(new Date()),
                PROCESSINGUNIT: r.processUnit || '', LOT: '', RECIPE: '', PARAMETER: r.parameter || '', STATUS: '', CHART_OWNER: '',
                __isAdder: !!r.isAdder, __tablePorts: ports,
                // 與表格縮圖相同的 Map/Profile key，讓明細直接命中表格已載好的結果
                __pv: r.pointValue == null ? '' : String(r.pointValue),
                __wafer: r.wafer == null ? '' : String(r.wafer)
            });
        };
        window.emstClose = function () { if ($('detail-modal') && !$('detail-modal').hidden) closeDetail(); };

        function renderInlineChartDetails(picked){
            const a=document.getElementById('adderChartDetail');
            const n=document.getElementById('nonAdderChartDetail');
            if(a)a.innerHTML=buildInlineChartDetailHtml(picked,true);
            if(n)n.innerHTML=buildInlineChartDetailHtml(picked,false);
            hydratePreviews(picked);  // Chart.js 趨勢縮圖（chartdata 單次批次查詢）
            setupLazyMaps();          // PRE/ADDER/Profile/MeasurePU：捲到才載入+去重+快取+限流
            applyEntityFilter();      // 依目前選的 Entity 顯示/隱藏列
            applySort();              // 依目前排序鍵重排列（純 DOM 搬移，不重抓資料）
            hscrollUpdate();          // 表格重建後重新量測浮動橫向捲軸
        }

        // ===== 排序（Tool_name / Alarm 時間）=====
        // 只在 DOM 內搬動 <tr>，不重新查詢、不重載縮圖；key='' 回到預設順序（data-order）。
        // 同鍵值時以預設順序當次要排序；選擇記在 localStorage。
        let _sortKey='',_sortDesc=false;
        try{_sortKey=localStorage.getItem('npwSortKey')||'';_sortDesc=localStorage.getItem('npwSortDesc')==='1';}catch(e){}
        function applySort(){
            const sel=document.getElementById('sortKey'),dirBtn=document.getElementById('sortDir');
            if(sel&&sel.value!==_sortKey)sel.value=_sortKey;
            if(dirBtn)dirBtn.textContent=_sortDesc?'▼ 降冪':'▲ 升冪';
            document.querySelectorAll('#adderChartDetail th.sortable, #nonAdderChartDetail th.sortable').forEach(th=>{
                const ind=th.querySelector('.sort-ind');if(ind)ind.textContent=(th.getAttribute('data-sort')===_sortKey&&_sortKey)?(_sortDesc?'▼':'▲'):'';
            });
            ['adderChartDetail','nonAdderChartDetail'].forEach(id=>{
                const c=document.getElementById(id);if(!c)return;
                const tbody=c.querySelector('table.chart-detail tbody');if(!tbody)return;
                const rows=[...tbody.querySelectorAll('tr[data-entity]')];
                const empty=tbody.querySelector('tr.ent-empty');
                const ord=tr=>Number(tr.getAttribute('data-order'))||0;
                rows.sort((a,b)=>{
                    if(_sortKey){
                        const va=String(a.getAttribute('data-'+_sortKey)||''),vb=String(b.getAttribute('data-'+_sortKey)||'');
                        const c1=va.localeCompare(vb,undefined,{numeric:true,sensitivity:'base'});
                        if(c1!==0)return _sortDesc?-c1:c1;
                    }
                    return ord(a)-ord(b);
                });
                rows.forEach(tr=>tbody.appendChild(tr));
                if(empty)tbody.appendChild(empty);
            });
        }
        function setSort(key,desc){
            _sortKey=key||'';_sortDesc=!!desc;
            try{localStorage.setItem('npwSortKey',_sortKey);localStorage.setItem('npwSortDesc',_sortDesc?'1':'0');}catch(e){}
            applySort();
        }
        (function sortInit(){
            const sel=document.getElementById('sortKey'),dirBtn=document.getElementById('sortDir');
            if(sel)sel.addEventListener('change',()=>setSort(sel.value,_sortDesc));
            if(dirBtn)dirBtn.addEventListener('click',()=>setSort(_sortKey,!_sortDesc));
            // 表頭點擊：同一欄再點一次切換升/降冪
            document.addEventListener('click',e=>{
                const th=e.target.closest('#adderChartDetail th.sortable, #nonAdderChartDetail th.sortable');if(!th)return;
                const k=th.getAttribute('data-sort')||'';
                setSort(k,k===_sortKey?!_sortDesc:false);
            });
            applySort();
        })();

        // ===== Entity 篩選（全部 / NISACVD / SACVD）=====
        // 純前端顯示/隱藏列，不重新查詢；選擇記在 localStorage，下次開頁沿用
        let _entFilter='';
        try{_entFilter=localStorage.getItem('npwEntFilter')||'';}catch(e){}
        function applyEntityFilter(){
            const ent=_entFilter;
            document.querySelectorAll('#entFilter button').forEach(b=>b.classList.toggle('on',(b.getAttribute('data-ent')||'')===ent));
            ['adderChartDetail','nonAdderChartDetail'].forEach(id=>{
                const c=document.getElementById(id);if(!c)return;
                const tbody=c.querySelector('table.chart-detail tbody');if(!tbody)return;
                let visible=0;
                tbody.querySelectorAll('tr[data-entity]').forEach(tr=>{
                    const show=!ent||tr.getAttribute('data-entity')===ent;
                    tr.style.display=show?'':'none';if(show)visible++;
                });
                let empty=tbody.querySelector('tr.ent-empty');
                if(!visible){
                    if(!empty){empty=document.createElement('tr');empty.className='ent-empty';empty.innerHTML='<td colspan="12"></td>';tbody.appendChild(empty);}
                    empty.firstChild.textContent=ent+'：本日無 Alarm 記錄';
                }else if(empty)empty.remove();
            });
        }
        (function entFilterInit(){
            const box=document.getElementById('entFilter');if(!box)return;
            box.addEventListener('click',e=>{
                const b=e.target.closest('button[data-ent]');if(!b)return;
                _entFilter=b.getAttribute('data-ent')||'';
                try{localStorage.setItem('npwEntFilter',_entFilter);}catch(err){}
                applyEntityFilter();
                hscrollUpdate();
            });
            applyEntityFilter();
        })();

        // ===== 浮動橫向捲軸 =====
        // 表格容器（#adderChartDetail / #nonAdderChartDetail）本身的橫向捲軸在容器最底下，
        // 表格很長時得拉到最下面才碰得到；這裡在視窗底部放一條固定的捲軸，
        // 對應「目前在畫面中、且自己的捲軸還在畫面外」的那個容器，兩邊 scrollLeft 互相同步。
        let _hsBar=null,_hsInner=null,_hsTarget=null,_hsSyncing=false;
        function hscrollPick(){
            const vh=window.innerHeight;
            for(const id of ['adderChartDetail','nonAdderChartDetail']){
                const c=document.getElementById(id);if(!c)continue;
                if(c.scrollWidth<=c.clientWidth+1)continue;          // 不需要橫向捲動
                const r=c.getBoundingClientRect();
                if(r.top<vh-60&&r.bottom>vh+4)return c;               // 容器在畫面中，但底部（自己的捲軸）還在畫面外
            }
            return null;
        }
        function hscrollUpdate(){
            if(!_hsBar)return;
            const c=(document.body.style.overflow==='hidden')?null:hscrollPick();   // 明細彈窗開啟時不顯示
            _hsTarget=c;
            if(!c){_hsBar.style.display='none';return;}
            const r=c.getBoundingClientRect();
            _hsBar.style.display='block';
            _hsBar.style.left=r.left+'px';
            _hsBar.style.width=c.clientWidth+'px';
            _hsInner.style.width=c.scrollWidth+'px';
            if(!_hsSyncing){_hsSyncing=true;_hsBar.scrollLeft=c.scrollLeft;_hsSyncing=false;}
        }
        (function hscrollInit(){
            _hsBar=document.createElement('div');_hsBar.id='hscrollFloat';
            _hsInner=document.createElement('div');_hsBar.appendChild(_hsInner);
            document.body.appendChild(_hsBar);
            _hsBar.addEventListener('scroll',()=>{if(_hsTarget&&!_hsSyncing){_hsSyncing=true;_hsTarget.scrollLeft=_hsBar.scrollLeft;_hsSyncing=false;}});
            document.addEventListener('scroll',e=>{
                if(e.target===_hsTarget){if(!_hsSyncing){_hsSyncing=true;_hsBar.scrollLeft=_hsTarget.scrollLeft;_hsSyncing=false;}}
                else if(e.target===document)hscrollUpdate();
            },true);
            window.addEventListener('resize',hscrollUpdate);
            if('ResizeObserver' in window){
                const ro=new ResizeObserver(()=>hscrollUpdate());
                ['adderChartDetail','nonAdderChartDetail'].forEach(id=>{const c=document.getElementById(id);if(c)ro.observe(c);});
            }
            setInterval(hscrollUpdate,1000);   // 圖片/縮圖載入後寬度會變，定時補量一次
        })();

        // ===== 初始化 =====
        (function init(){
            const input=document.getElementById('pickDate');
            const weekHint=document.getElementById('weekHint');
            function updateWeekHint(d){const wd=['日','一','二','三','四','五','六'][d.getDay()];weekHint.textContent='（'+wd+'）';}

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

            async function reload(picked,forcePorts){
                setHeadersByPickedDate(picked);
                updateWeekHint(picked);
                syncWeekControls(picked);
                _portsLoading=true;  // 主表渲染時 Port 欄先顯示 ...（查詢在渲染後才發出）
                try{await loadFromDb(picked);refreshTables(picked);}catch(e){/* 已顯示 */}
                // Port 跨庫查詢等主表渲染完才啟動：即使伺服器將同一使用者的
                // 請求序列化（ASP.NET session 鎖），主載入也不會排在慢查詢後面
                loadPorts(picked,!!forcePorts);
            }

            const calBtn=document.getElementById('calBtn');
            if(calBtn)calBtn.addEventListener('click',()=>{
                if(typeof input.showPicker==='function'){try{input.showPicker();return;}catch(e){}}
                input.focus();
            });

            document.getElementById('reloadBtn').addEventListener('click',()=>{
                const picked=input.value?new Date(input.value+'T00:00:00'):new Date();
                reload(picked,true);   // 「重新整理」略過 Port 快取，強制重查 DB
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

            reload(today);
            loadSchedChecksServer(); // 載入共用勾選狀態，完成後會重繪排程
            // 多人即時同步：作業區開著時每 12 秒重抓一次別人的勾選
            setInterval(()=>{
                const sec=document.getElementById('sec-downchart');
                if(sec&&!sec.hidden)loadSchedChecksServer();
            },12000);
        })();
    })();
    </script>

    <!-- ============================================================
         對角度（Wafer Match）：點 ADDER_map 時彈窗，iframe 載入 WaferMatch.html
         並以推導出的 mode/CASS/side/station + 該 map 圖自動帶入。
         ============================================================ -->
    <!-- ============================================================
         EMST 填寫明細（照抄 OCAP.aspx 的明細視窗；資料改走本頁 op，Map/Profile/Trend 沿用本頁 proxy）
         明細視窗：點 T_EQ1 的 CHART_NAME 開啟
     Port / Trend chart / PRE_Map / ADDER_Map / Measure_Tool，沿用 NPW 網站的資料來源
     ============================================================ -->
<div class="modal-backdrop" id="detail-modal" hidden>
  <div class="modal" role="dialog" aria-modal="true" aria-labelledby="d-title">
    <div class="modal-head">
      <div>
        <h3><span class="block" id="d-block">ADDER</span><span id="d-title">—</span></h3>
        <div class="sub" id="d-subtitle"></div>
        <div class="sub" id="d-timing"></div>
      </div>
      <div class="modal-tools">
        <span class="pack-status" id="d-pack-status"></span>
        <button type="button" class="pack-btn" id="d-pack" title="把 Trend chart、Map、對位置合成一張圖片下載">打包並下載</button>
        <button type="button" class="modal-close" id="d-close" title="關閉" aria-label="關閉">&times;</button>
      </div>
    </div>
    <div class="modal-body">

      <div class="info-grid">
        <div><div class="k">Tool_name</div><div class="v" id="d-tool">—</div></div>
        <div><div class="k">Port</div><div class="v pending" id="d-port">載入中…</div></div>
        <div><div class="k">Measure_Tool</div><div class="v pending" id="d-measure">載入中…</div></div>
        <div><div class="k">CHART_ID / SEQ</div><div class="v" id="d-ids">—</div></div>
        <div><div class="k">LOT</div><div class="v" id="d-lot">—</div></div>
        <div><div class="k">WAFER</div><div class="v pending" id="d-wafer">—</div></div>
        <div><div class="k">RECIPE</div><div class="v" id="d-recipe">—</div></div>
        <div><div class="k">PARAMETER</div><div class="v" id="d-parameter">—</div></div>
        <div><div class="k">STATUS</div><div class="v" id="d-status">—</div></div>
        <div><div class="k">CREATE_TIME</div><div class="v" id="d-create">—</div></div>
        <div><div class="k">MEAN_VALUE</div><div class="v pending" id="d-mean">—</div></div>
        <div><div class="k">CHART_OWNER</div><div class="v" id="d-owner">—</div></div>
        <div class="wide"><div class="k">Wafer count（PM 後累計 / SPEC；RECIPE 含 XFER 或 Tool_name 無 chamber 尾碼看 MF，否則看 chamber）</div><div class="v pending" id="d-wafercount">載入中…</div></div>
      </div>

      <!-- ADDER：Trend + PRE_Map + ADDER_Map；NON-ADDER（-U% / -RANGE）：Trend + Profile -->
      <div class="detail-grid" id="d-grid">
        <div class="card">
          <h4>Trend_Chart <small id="d-trend-range"></small></h4>
          <!-- S1 / S2 同時顯示：本筆 alarm 的 chart 與其 W1<->W2（NON-ADDER：..C1<->..C2）對應 chart -->
          <div class="spark-title" id="d-spark-title"></div>
          <div class="spark"><canvas id="d-spark"></canvas></div>
          <div class="map-hint" id="d-trend-status"></div>
          <div class="spark-title" id="d-spark2-title"></div>
          <div class="spark" id="d-spark2-wrap"><canvas id="d-spark2"></canvas></div>
          <div class="map-hint" id="d-trend2-status"></div>
        </div>
        <div class="card" id="d-card-premap">
          <h4>PRE_Map</h4>
          <div class="map-box" id="d-premap">載入中…</div>
        </div>
        <div class="card" id="d-card-addermap">
          <h4>ADDER_Map <small class="wm-hint">點擊可對角度</small></h4>
          <div class="map-box" id="d-addermap">載入中…</div>
        </div>
        <div class="card" id="d-card-profile" hidden>
          <h4>Profile <small class="wm-hint">點擊可對角度</small></h4>
          <div class="map-box" id="d-profile">載入中…</div>
        </div>
        <!-- 對位置直接嵌在頁面裡（T_EQ1）；點圖或點 ADDER_Map / Profile 都會開完整視窗 -->
        <div class="card" id="d-card-wm" hidden>
          <h4>對位置 <small id="d-wm-title">點擊可放大</small></h4>
          <iframe class="wm-inline blank" id="d-wm-frame" title="Wafer Match（內嵌）" src="about:blank"></iframe>
          <div class="map-box" id="d-wm-placeholder">等待 Map 載入…</div>
        </div>
        <!-- 重測 Map：alarm 點之後 36 小時內的進點，S1 / S2 都列（ADDER 放 ADDER_Map、NON-ADDER 放 Profile） -->
        <div class="card" id="d-card-retest" style="grid-column: 1 / -1;">
          <h4>重測 Map <small>alarm 後 36 小時內的進點（含加測 / trouble shooting；相差 1 小時內算同一批；每個 side 最多 12 點）</small></h4>
          <div id="d-retest">載入中…</div>
        </div>
      </div>

      <!-- EMST 填寫：1/2 依規則預填，3 Item 自由填寫，4/5 自動編號；儲存到 ?op=emst（每天一個 JSON） -->
      <div class="card emst">
        <h4>EMST 填寫 <small id="emst-meta"></small></h4>
        <div class="emst-grid">
          <label>1. Tool<input type="text" id="emst-tool" autocomplete="off"></label>
          <label>2. Wafer count<input type="text" id="emst-wc" autocomplete="off"></label>
          <label class="full">3. Item<textarea id="emst-item" rows="2" placeholder="使用者填寫（不編號）"></textarea></label>
          <label class="full">4. Action<textarea id="emst-action" rows="3" placeholder="使用者填寫"></textarea></label>
          <label class="full">5. Follow up<textarea id="emst-followup" rows="3" placeholder="使用者填寫"></textarea></label>
        </div>
        <div class="emst-actions">
          <button type="button" id="emst-save">儲存</button>
          <button type="button" class="ghost" id="emst-copy">複製公版文字</button>
          <span class="status" id="emst-status"></span>
        </div>
      </div>

    </div>
  </div>
</div>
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
        // Esc：先關對角度視窗，其次關 EMST 明細（emstClose 由主程式掛在 window 上）
        document.addEventListener('keydown', function(e){
            if(e.key!=='Escape')return;
            if(document.getElementById('wmatchModal').style.display==='block')wmClose();
            else if(window.emstClose)window.emstClose();
        });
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
        //  AI Chat Widget -- talks to EQ_NPW_all_dashboard.aspx?op=chat (no auth).
        // ============================================================
        (function () {
            const PROXY_URL = (location.pathname.split('/').pop() || 'EQ_NPW_all_dashboard.aspx') + '?op=chat';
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
