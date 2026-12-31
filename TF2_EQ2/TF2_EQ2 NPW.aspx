<%@ Page Language="C#" AutoEventWireup="true" CodeFile="TF2_EQ2 NPW.aspx.cs" Inherits="TF2_EQ2_NPW" %>
<!doctype html>
<html lang="zh-Hant">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width,initial-scale=1" />
  <title>TF2_NPW</title>
  <style>
    html, body { height: 100%; margin: 0; }
    body{
      background: linear-gradient(to bottom,#e7eef5 0%,#f3f6fa 35%,#f7f8fa 55%,#ffffff 100%);
      font-family: Arial,"Microsoft JhengHei","PingFang TC",sans-serif;
      color:#111;
    }
    .wrap{ max-width:1100px; margin:24px auto 48px; padding:0 12px; }

    /* 日期選擇器 */
    .toolbar{
      display:flex; gap:10px; align-items:center; flex-wrap:wrap;
      margin: 0 0 12px 0;
    }
    .toolbar label{ font-weight:700; }
    .toolbar input[type="date"]{
      padding:6px 8px;
      border:1px solid #999;
      border-radius:4px;
      background:#fff;
      font-size:14px;
    }
        .toolbar input[type="file"]{
      font-size:12px;
    }
    .hint{ color:#444; font-size:12px; }
    .page-tabs{display:flex;gap:6px;margin:0 0 12px;border-bottom:1px solid #999}.page-tab{padding:7px 16px;border:1px solid #aaa;border-bottom:0;border-radius:6px 6px 0 0;background:#e8edf3;cursor:pointer;font-weight:700}.page-tab.active{background:#2c5fa8;color:#fff}.page-panel{display:none}.page-panel.active{display:block}.test-machine-wrap{overflow-x:auto}.test-machine{width:100%;min-width:0;table-layout:fixed}.test-machine th,.test-machine td{white-space:nowrap;overflow:hidden;text-overflow:ellipsis;font-size:9px;padding:2px 3px;line-height:1.05}.test-machine .test-yes{background:#cfe8b6;color:#075b16;font-size:13px;font-weight:700;white-space:nowrap}.test-machine .test-meta{text-align:left;vertical-align:middle}.test-machine .test-date-head{width:5.6%;font-size:8px}.test-machine th:nth-child(1),.test-machine td:nth-child(1){width:7%!important}.test-machine th:nth-child(2),.test-machine td:nth-child(2){width:14%!important}.test-machine th:nth-child(3),.test-machine td:nth-child(3){width:9%!important}.test-machine th:nth-child(4),.test-machine td:nth-child(4){width:4%!important}.test-machine th:nth-child(5),.test-machine td:nth-child(5){width:22%!important}.test-machine th:nth-child(6),.test-machine td:nth-child(6){width:5%!important}.test-filter{display:flex;gap:8px;align-items:center;flex-wrap:wrap;margin:0 0 8px;padding:7px 9px;background:#fff;border:1px solid #bbb;border-radius:6px;font-size:12px}.test-filter label{font-weight:700}.test-filter select{padding:3px 6px;min-width:120px}.test-machine-summary{margin:0 0 10px;font-size:12px;color:#444}.calendar-title{text-align:center;font-weight:700;background:#b7d2ea;padding:6px;border:1px solid #222}.calendar-grid{display:grid;grid-template-columns:repeat(7,1fr);border-left:1px solid #bbb;border-top:1px solid #bbb}.calendar-weekday,.calendar-day{border-right:1px solid #bbb;border-bottom:1px solid #bbb}.calendar-weekday{text-align:center;font-weight:700;background:#d9f2c2;padding:4px;font-size:11px}.calendar-day{min-height:100px;padding:3px;vertical-align:top;font-size:9px;overflow:hidden}.calendar-day.other-month{background:#f2f3f5;color:#aaa}.calendar-day-num{font-weight:700;color:#333;margin-bottom:3px}.calendar-entry{display:block;padding:2px 3px;margin:1px 0;background:#d9f2e2;border-radius:2px;line-height:1.15;word-break:break-word}.calendar-entry.night{background:#dce8f8}.calendar-empty{color:#aaa}.calendar-alarm-summary{width:100%;table-layout:fixed;border-collapse:collapse;margin:0 0 10px;background:#fff;font-size:12px}.calendar-alarm-summary th,.calendar-alarm-summary td{width:16.666%;border:1px solid #222;text-align:center;padding:4px 6px}.calendar-alarm-summary th{background:#f4f4f4}.calendar-alarm-summary .summary-alert{background:#ffe19a!important;color:#9a4d00;font-weight:700}


    /* 下方 Chart Detail 欄位勾選 */
    .col-toggle{
      width:100%;
      max-width:1100px;
      margin:0 auto 10px;
      padding:8px 10px;
      background:#fff;
      border:1px solid #bbb;
      border-radius:6px;
      box-shadow:0 1px 0 rgba(0,0,0,.05);
      font-size:12px;
    }
    .col-toggle .title{ font-weight:700; margin-right:10px; }
    .col-toggle label{ margin-right:12px; white-space:nowrap; }


    .report{
      width:100%;
      border-collapse:collapse;
      table-layout:fixed;
      background:#fff;
      border:2px solid #222;
      margin:0 0 18px 0;
      box-shadow:0 1px 0 rgba(0,0,0,.05);
    }
        .report th,.report td{
          border:1px solid #222;
          font-size:12px;
          padding:4px 6px;
          line-height:1.2;
          text-align:center;
          vertical-align:middle;
        }




        


    .section-title{
      background:#b7d2ea;
      font-weight:700;
      text-align:left;
      letter-spacing:.5px;
      padding:6px 10px !important;
      border-bottom:2px solid #222 !important;
    }
    .h-green{ background:#d9f2c2; font-weight:700; }
    .h-amber{ background:#ffe19a; font-weight:700; }
    .h-white{ background:#fff; font-weight:700; }
    .left{ text-align:left; }

    .barcell{ position:relative; overflow:hidden; }
    .barcell .bar{
      position:absolute; left:0; top:3px; bottom:3px;
      width:var(--w,0%);
      background:linear-gradient(to right,#ff6b6b,#ffd1d1);
    }
    .barcell .txt{ position:relative; z-index:1; font-weight:700; }

    tfoot td{ font-weight:700; }
    .total-label{ text-align:right; background:#f4f4f4; }
    .total-good{ background:#cfe8b6; }
    .total-warn{ background:#fff0b3; }

    col.entity{ width:92px; }
        col.date{ width:74px; }
        col.statS{ width:72px; }
        col.statM{ width:92px; }

        .alarm-today{
          background:#ffe19a !important;
          font-weight:700;
        }

        


        /* Inline chart detail table 欄寬 */
        col.chart-prev{ width:360px; }

                .adder-map-thumb{
          width:180px;

          height:auto;
          border:1px solid #bbb;
          background:#fafafa;
          object-fit:contain;
          display:block;
        }


    

    .loading{ font-size:12px; color:#555; margin-bottom:8px; }
    .error{ font-size:12px; color:#c00; margin-bottom:8px; white-space:pre-line; }

    /* Alarm Counts > Weekly Target Count 時粉紅底色 */
    .alarm-over-target {
      background-color: #ffd1e6 !important;
    }

    /* 右邊第3格(綠色) > 右邊第5格(黃色) 時，綠色那格粉紅色 */
    .total-green-over-yellow {
      background-color: #ffd1e6 !important;
    }

    /* ========== 簡單彈出視窗樣式 ========== */
    .modal-backdrop{
      position:fixed;
      inset:0;
      background:rgba(0,0,0,.35);
      display:none;
      align-items:center;
      justify-content:center;
      z-index:999;
    }
    .modal{
      background:#fff;
      border-radius:6px;
      box-shadow:0 4px 14px rgba(0,0,0,.3);
      max-width:640px;
      width:90%;
      max-height:80%;
      overflow:hidden;
      display:flex;
      flex-direction:column;
    }
    .modal-header{
      padding:8px 12px;
      background:#2c5fa8;
      color:#fff;
      display:flex;
      align-items:center;
      justify-content:space-between;
    }
    .modal-title{
      font-size:14px;
      font-weight:700;
    }
    .modal-close{
      cursor:pointer;
      font-weight:bold;
      padding:0 6px;
    }
    .modal-body{
      padding:10px 12px;
      overflow:auto;
      font-size:12px;
    }
    .modal-body table{
      width:100%;
      border-collapse:collapse;
      table-layout:fixed;
      font-size:12px;
    }
    /* Chart detail table column width */
    .modal-body table col.col-id   { width:80px; }   /* CHART_ID 欄 */
    .modal-body table col.col-name { width:auto; }   /* CHART_NAME 自動撐開 */
    .modal-body table col.col-cnt  { width:90px; }   /* Alarm 次數欄 */
    .modal-body th,.modal-body td{
      border:1px solid #ccc;
      padding:4px 6px;
      text-align:left;
      word-break:break-all;
    }
    .modal-body th{
      background:#f5f5f5;
    }
    .modal-empty{
      padding:8px 4px;
      color:#666;
    }

        /* 讓 Entity 看起來可點擊 */
    td.entity-cell{
      cursor:pointer;
      text-decoration:underline;
      text-decoration-style:dotted;
    }

    /* ========== Inline Chart Detail (顯示於表格下方) ========== */
        .chart-detail{
      width:100%;
      border-collapse:collapse;
      table-layout:fixed;
      background:#fff;
      border:2px solid #222;
      margin: -6px 0 18px 0;
      box-shadow:0 1px 0 rgba(0,0,0,.05);
    }

    /* 讓下方 Chart Detail 表格跟上方報表同樣「置中」(不會靠左貼齊) */
    .chart-detail-wrap{
      width:100%;
      display:flex;
      justify-content:center;
    }
    .chart-detail-wrap .chart-detail{
      width:100%;
      max-width:1100px; /* 與 .wrap max-width 對齊 */
    }

        .chart-detail th,.chart-detail td{
          border:1px solid #222;
          font-size:12px;
          padding:4px 6px;
          line-height:1.2;
          vertical-align:middle;
          overflow:hidden;
        }



    .chart-detail th{
      background:#f5f5f5;
      text-align:left;
      font-weight:700;
    }
        .chart-detail td{
      text-align:left;
      word-break:break-word;
      overflow-wrap:anywhere;
    }


        .chart-thumb{
          width:320px;
          height:auto;

          border:1px solid #bbb;
          background:#fafafa;
          object-fit:contain;
          display:block;
        }


        .dup-chart{
      background:#ffe19a !important;
    }
        .dim-row{
          background:#d9d9d9 !important;
        }



    .inline-empty{
      padding:8px 10px;
      color:#666;
      font-size:12px;
      background:#fff;
      border:1px dashed #999;
    }

    /* ===== down chart 作業區 + iAUTO（移植自 TF2/NPW_Alarm.aspx）===== */
        .iauto-sbtn { padding: 2px 10px; border: 1px solid #1976d2; border-radius: 6px; background: #fff; color: #1976d2; cursor: pointer; font-size: 12px; font-weight: 600; }
        .iauto-sbtn:hover { background: #eef4ff; }
        .dc-toolbar { display: flex; gap: 10px; align-items: center; flex-wrap: wrap; margin: 4px 0 14px; }
        .dc-toolbar button { padding: 6px 14px; border: 0; border-radius: 6px; background: #1976d2; color: #fff; cursor: pointer; }
        .dc-alarm-sum { max-width: 1100px; margin: 0 0 10px; }
        .dc-alarm-sum table.report { margin-bottom: 2px; }
        .dc-alarm-sum td.entity-cell { cursor: default; }
        .dc-alarm-note { font-size: 12px; color: #666; }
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
        #dcPage .npw-week-hint{color:#0f4aa8;font-weight:700;}
        #dcPage{max-width:none;padding:0 12px;}
  </style>
  
</head>
<body>
<div class="wrap">

  <div class="toolbar">
        <label for="pickDate">選擇日期</label>
    <button id="prevWeekBtn" type="button" title="上一週" style="padding:4px 9px;cursor:pointer;">◀</button>
    <input id="pickDate" type="date" />
    <button id="nextWeekBtn" type="button" title="下一週" style="padding:4px 9px;cursor:pointer;">▶</button>
    <div class="hint" id="weekHint"></div>

    <span style="flex-basis:8px;"></span>

        <button id="reloadBtn" style="padding:4px 10px; cursor:pointer;">重新整理</button>
    
  </div>
  <div class="page-tabs"><button type="button" class="page-tab active" data-page="alarmPage">Alarm 表</button><button type="button" class="page-tab" data-page="testMachinePage">測機表</button><button type="button" class="page-tab" data-page="testCalendarPage">月曆整理</button><button type="button" class="page-tab" data-page="dcPage">down chart 作業區</button></div>
  <div id="alarmPage" class="page-panel active">
    <div id="status" class="loading">資料載入中...</div>

  <div id="error" class="error" style="display:none;"></div>

  <!-- 下方 Chart Detail 欄位顯示勾選 -->
  <div class="col-toggle" id="chartColToggle">
    <span class="title">Chart Detail 欄位</span>
    <label><input type="checkbox" data-col="entity" checked>Entity</label>
    <label><input type="checkbox" data-col="chart_id" checked>CHART_ID</label>
    <label><input type="checkbox" data-col="chart_name" checked>CHART_NAME</label>
    <label><input type="checkbox" data-col="alarm_cnt" checked>Alarm 次數</label>
    <label><input type="checkbox" data-col="wafer_count" checked>Wafer Count</label>
    <label><input type="checkbox" data-col="alarm_dates" checked>ALARM 日期</label>
    <label><input type="checkbox" data-col="port" checked>Port</label>
    <label><input type="checkbox" data-col="preview" checked>Preview</label>
    <label><input type="checkbox" data-col="pre" checked>PRE</label>
    <label><input type="checkbox" data-col="adder_map" checked>ADDER MAP</label>
    <label><input type="checkbox" data-col="measure_pu" checked>MeasurePU</label>
    <label style="margin-left:8px;"><input type="checkbox" data-col="auto_reload" checked>變更即刷新</label>
  </div>


  <!-- ========== ADDER ========== -->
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
      <tr data-entity="APF">
        <td class="left entity-cell">APF</td>
        <td></td><td></td><td></td><td></td><td></td><td></td><td></td>
        <td>0</td>
        <td class="barcell"><span class="bar"></span><span class="txt">0</span></td>
        <td>0</td><td>0</td>
        <td>0%</td><td>0%</td><td>0</td>
      </tr>
      <tr data-entity="BLOKCVD">
        <td class="left entity-cell">BLOKCVD</td>
        <td></td><td></td><td></td><td></td><td></td><td></td><td></td>
        <td>0</td>
        <td class="barcell"><span class="bar"></span><span class="txt">0</span></td>
        <td>0</td><td>0</td>
        <td>0%</td><td>0%</td><td>0</td>
      </tr>
      <tr data-entity="TEOSPE">
        <td class="left entity-cell">TEOSPE</td>
        <td></td><td></td><td></td><td></td><td></td><td></td><td></td>
        <td>0</td>
        <td class="barcell"><span class="bar"></span><span class="txt">0</span></td>
        <td>0</td><td>0</td>
        <td>0%</td><td>0%</td><td>0</td>
      </tr>
      <tr data-entity="ULKCVD">
        <td class="left entity-cell">ULKCVD</td>
        <td></td><td></td><td></td><td></td><td></td><td></td><td></td>
        <td>0</td>
        <td class="barcell"><span class="bar"></span><span class="txt">0</span></td>
        <td>0</td><td>0</td>
        <td>0%</td><td>0%</td><td>0</td>
      </tr>
      <tr data-entity="OXSE">
        <td class="left entity-cell">OXSE</td>
        <td></td><td></td><td></td><td></td><td></td><td></td><td></td>
        <td>0</td>
        <td class="barcell"><span class="bar"></span><span class="txt">0</span></td>
        <td>0</td><td>0</td>
        <td>0%</td><td>0%</td><td>0</td>
      </tr>

    </tbody>

        <tfoot>
      <tr>
        <td class="total-label" colspan="8">TF2_EQ2 Alarm</td>
        <td id="adderEq2Alarm">0</td>
        <td class="total-good" colspan="2" id="adderEq2AlarmRate">0%</td>
        <td></td><td></td>
        <td class="total-warn" colspan="2" id="adderEq2WeeklyTargetRate">0%</td>
      </tr>
      <tr>
        <td class="total-label" colspan="8">Total Alarm</td>
        <td id="adderTotalAlarm">0</td>
        <td class="total-good" colspan="2" id="adderTotalAlarmRate">0%</td>
        <td></td><td></td>
        <td class="total-warn" colspan="2" id="adderTotalWeeklyTargetRate">0%</td>
      </tr>
    </tfoot>

    </table>

    <div id="adderChartDetail" class="chart-detail-wrap"></div>


  <!-- ========== NON-ADDER ========== -->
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
      <tr data-entity="APF">
        <td class="left entity-cell">APF</td>
        <td></td><td></td><td></td><td></td><td></td><td></td><td></td>
        <td>0</td>
        <td class="barcell"><span class="bar"></span><span class="txt">0</span></td>
        <td>0</td><td>0</td>
        <td>0%</td><td>0%</td><td>0</td>
      </tr>
      <tr data-entity="BLOKCVD">
        <td class="left entity-cell">BLOKCVD</td>
        <td></td><td></td><td></td><td></td><td></td><td></td><td></td>
        <td>0</td>
        <td class="barcell"><span class="bar"></span><span class="txt">0</span></td>
        <td>0</td><td>0</td>
        <td>0%</td><td>0%</td><td>0</td>
      </tr>
      <tr data-entity="TEOSPE">
        <td class="left entity-cell">TEOSPE</td>
        <td></td><td></td><td></td><td></td><td></td><td></td><td></td>
        <td>0</td>
        <td class="barcell"><span class="bar"></span><span class="txt">0</span></td>
        <td>0</td><td>0</td>
        <td>0%</td><td>0%</td><td>0</td>
      </tr>
      <tr data-entity="ULKCVD">
        <td class="left entity-cell">ULKCVD</td>
        <td></td><td></td><td></td><td></td><td></td><td></td><td></td>
        <td>0</td>
        <td class="barcell"><span class="bar"></span><span class="txt">0</span></td>
        <td>0</td><td>0</td>
        <td>0%</td><td>0%</td><td>0</td>
      </tr>
      <tr data-entity="OXSE">
        <td class="left entity-cell">OXSE</td>
        <td></td><td></td><td></td><td></td><td></td><td></td><td></td>
        <td>0</td>
        <td class="barcell"><span class="bar"></span><span class="txt">0</span></td>
        <td>0</td><td>0</td>
        <td>0%</td><td>0%</td><td>0</td>
      </tr>

    </tbody>

        <tfoot>
      <tr>
        <td class="total-label" colspan="8">TF2_EQ2 Alarm</td>
        <td id="nonAdderEq2Alarm">0</td>
        <td class="total-good" colspan="2" id="nonAdderEq2AlarmRate">0%</td>
        <td></td><td></td>
        <td class="total-warn" colspan="2" id="nonAdderEq2WeeklyTargetRate">0%</td>
      </tr>
      <tr>
        <td class="total-label" colspan="8">Total Alarm</td>
        <td id="nonAdderTotalAlarm">0</td>
        <td class="total-good" colspan="2" id="nonAdderTotalAlarmRate">0%</td>
        <td></td><td></td>
        <td class="total-warn" colspan="2" id="nonAdderTotalWeeklyTargetRate">0%</td>
      </tr>
    </tfoot>

    </table>

    <div id="nonAdderChartDetail" class="chart-detail-wrap"></div>
  </div>
  <div id="testMachinePage" class="page-panel"><div class="test-machine-summary" id="testMachineWeekHint"></div><div class="test-filter"><label for="testEntityFilter">Entity</label><select id="testEntityFilter"><option value="">全部</option></select><label for="testRecipeFilter">Recipe</label><select id="testRecipeFilter"><option value="">全部</option></select><label for="testShiftFilter">班別</label><select id="testShiftFilter"><option value="">全部</option><option value="日班">日班</option><option value="夜班">夜班</option></select><label for="testDateFilter">日期</label><select id="testDateFilter"><option value="">全部日期</option></select></div><div class="test-machine-wrap" id="testMachineTable"></div></div><div id="testCalendarPage" class="page-panel"><div id="calendarAlarmSummary"></div><div class="test-filter"><label>Entity</label><select id="calendarEntityFilter"><option value="">全部</option></select><label>Recipe</label><select id="calendarRecipeFilter"><option value="">全部</option></select><label>班別</label><select id="calendarShiftFilter"><option value="">全部</option><option value="日班">日班</option><option value="夜班">夜班</option></select></div><div id="testCalendarTable"></div></div>
</div>


<!-- ========= Modal for Chart Detail ========= -->
<div id="chartModalBackdrop" class="modal-backdrop">
  <div class="modal">
    <div class="modal-header">
      <div class="modal-title" id="chartModalTitle">Detail</div>
      <div class="modal-close" id="chartModalClose">✕</div>
    </div>
    <div class="modal-body">
      <div id="chartModalContent"></div>
    </div>
  </div>
</div>

  <!-- ===== down chart 作業區 + iAUTO（放在 .wrap 外面，排程表可以用整個視窗寬度）===== -->
        <div id="dcPage" class="page-panel">
            <div class="dc-toolbar">
                <button id="dcPrev" type="button">◀ 上週</button>
                <input id="dcDate" type="date" />
                <button id="dcNext" type="button">下週 ▶</button>
                <span id="dcWeek" class="npw-week-hint"></span>
            </div>
            <!-- Alarm 表的 ADDER 表格整張複製過來（dcSyncAlarmTable），週別跟頁面最上方的日期 -->
            <div class="dc-alarm-sum"><div id="dcAlarmSummary"></div><div class="dc-alarm-note">此表與「Alarm 表」的 ADDER 表相同，週別依頁面最上方的日期，不跟下方排程的週別切換。</div></div>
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
    // ============ 測機表：固定規則，不讀取 Excel ============
  // 每筆資料：[Entity, Recipe, JOB, Job create, MONITOR NAME, Channel, 起始日, 週期天數]
  const TEST_MACHINE_RULES = [
    ['APF-玡琿','1800PURG(7)','(PA JOB)','ら','APF-B01_Daily_1800PURGR_PA_A','B01A','2026-04-03',7],['APF-玡琿','1800PURG(7)','(PA JOB)','ら','APF-B01_Daily_1800PURGR_PA_C','B01C','2026-04-03',7],['APF-玡琿','1800PURG(7)','(PA JOB)','','APF-B02_Daily_1800PURGR_PA_A','B02A','2026-04-07',7],['APF-玡琿','1800PURG(7)','(PA JOB)','','APF-B02_Daily_1800PURGR_PA_B','B02B','2026-04-07',7],['APF-玡琿','1800PURG(7)','(PA JOB)','','APF-B02_Daily_1800PURGR_PA_C','B02C','2026-04-07',7],
    ['APF-玡琿','900PURG(3)','(PA JOB)','ら','APF-B01_DAILY-R_PA_A','B01A','2026-04-03',3],['APF-玡琿','900PURG(3)','(PA JOB)','ら','APF-B01_DAILY-R_PA_C','B01C','2026-04-03',3],['APF-玡琿','900PURG(3)','(PA JOB)','','APF-B02_DAILY_PA_A','B02A','2026-04-01',3],['APF-玡琿','900PURG(3)','(PA JOB)','','APF-B02_DAILY_PA_B','B02B','2026-04-01',3],['APF-玡琿','900PURG(3)','(PA JOB)','','APF-B02_DAILY_PA_C','B02C','2026-04-01',3],
    ['APF-XFERX5','XFERX5(3)','(PA JOB)','ら','APF-B01_DAILY_PA_XFER','B01','2026-04-03',3],['APF-XFERX5','XFERX5(3)','(PA JOB)','','APF-B02_DAILY_PA_XFER','B02','2026-04-01',3],['APF-XFERX5','XFERX5(3)','(PA JOB)','','APF-B03_DAILY_PA_XFER','B03','2026-04-02',3],
    ['APF-玡琿','2000PURG(3)','(PA JOB)','ら','APF-B01_DAILY_PA_B','B01B','2026-04-03',3],['APF-玡琿','2000PURG(3)','(PA JOB)','','APF-B03_DAILY_PA_A','B03A','2026-04-02',3],['APF-玡琿','2000PURG(3)','(PA JOB)','','APF-B03_DAILY_PA_B','B03B','2026-04-02',3],['APF-玡琿','2000PURG(3)','(PA JOB)','','APF-B03_DAILY_PA_C','B03C','2026-04-02',3],
    ...['B01','B02','B03','B04','B05'].map((b,i)=>['BLOK-GT','HET3(2)','(PA JOB)',['ら','','ら','','ら'][i],`BLOKCVD-${b}_DAILY_HET3-DM-PA`,b,`2026-04-${[2,1,1,1,1][i]}`,2]),['BLOK-SE','HET3(2)','(PA JOB)','','BLOKCVD-B06_DAILY_HET3_PA','B06','2026-04-02',2],...['B01','B02','B03','B04','B05','B06'].map((b,i)=>['BLOK-XFERX5','XFERX5(2)','(PA JOB)',['ら','','ら','','ら',''][i],`BLOKCVD-${b}_XFER_PA`,b,`2026-04-${[2,1,1,1,1,2][i]}`,2]),
    ['OXSE-PRC60','PR-EX2(4)','(PA/THK JOB)','ら','OXSE-A01_A_DAILY_ALL','A01A','2026-04-04',4],['OXSE-PRC60','PR-EX2(4)','(PA/THK JOB)','','OXSE-B01_B_PRC_DAILY','B01B','2026-04-01',4],['OXSE-PRC60','PR-EX2(4)','(PA/THK JOB)','ら','OXSE-B02_A_PRC_DAILY','B02A','2026-04-04',4],['OXSE-NPRC60','FIN_70A(3)','(PA/THK JOB)','ら','OXSE-A01_B_DAILY_ALL','A01B','2026-04-01',3],['OXSE-NPRC60','FIN_70A(3)','(PA/THK JOB)','','OXSE-B01_C_L22_DAILY','B01C','2026-04-02',3],['OXSE-NPRC60','FIN_70A(3)','(PA/THK JOB)','ら','OXSE-B02_C_L22_DAILY','B02C','2026-04-02',3],['OXSE-PRC35C','PR35C-PA2C(ATD)','(PA/THK JOB)','','OXSE-B01_A_35CPRC_DAILY','B01A','2026-04-04',4],['OXSE-PRC35C','PR35C-PA2C(ATD)','(PA/THK JOB)','ら','OXSE-B02_B_35CPRC_DAILY','B02B','2026-04-02',4],

    ...['B01','B03','B08','B12'].map((b,i)=>['TEOS_AL','PHMLDR200(2)','(PA/THK JOB)',i===2?'ら':'',`TEOSPE-${b}_ABC_D_PATX_PHMLDR`,b,`2026-04-${i%2?1:2}`,2]),...['B01','B03','B08','B12'].map((b,i)=>['TEOS_AL','TEOS0.5K(2)','(PA JOB)',i===2?'ら':'',`TEOSPE-${b}_ABC_D_PA_USG`,b,`2026-04-${[2,1,2,1][i]}`,2]),    ...['B01','B03','B08','B12'].map((b,i)=>['TEOS_AL','XFERX5(2)','(PA JOB)',['ら','','ら',''][i],`TEOSPE-${b}_DAILY_XFER_PORT#`,b,`2026-04-${[1,1,2,1][i]}`,2]),    ...['B02','B04','B05','B06','B07','B09','B11'].map((b,i)=>['TEOS_CU','TEOS0.5K(2)','(PA JOB)',['','ら','','ら','','ら','ら'][i],`TEOSPE-${b}_ABC_D_PA_USG`,b,`2026-04-${[1,1,2,1,2,2,2][i]}`,2]),
    ...['B02','B04','B05','B06','B07','B11'].map((b,i)=>['TEOS_CU','ULDR0.5KV2(4)','(PA/THK JOB)',['','ら','','ら','','ら'][i],`TEOSPE-${b}_ABC_D_PATX_ULDR-V2`,b,`2026-04-${[3,3,2,1,4,2][i]}`,4]),
    
    ...['B02','B04','B05','B06','B07','B09','B11'].map((b,i)=>['TEOS_CU','XFERX5(2)','(PA JOB)',['','ら','','ら','','ら','ら'][i],`TEOSPE-${b}_XFER_PA-PORT#`,b,`2026-04-${[2,1,2,1,1,2,2][i]}`,2]),
    ...['B01','B02','B03','B04','B05','B06','B07','B08','B09','B10','B11','B12','B13'].map((b,i)=>['ULK_DEP','D1100HINT(2)','(PA JOB)',['ら','','ら','','ら','','ら','','','','ら','','ら'][i],`ULKCVD-${b}_DAILY_DM_PA`,b,`2026-04-${i%2?2:1}`,2]),...['B01','B02','B03','B04','B05','B06','B07','B08','B09','B10','B11','B12','B13'].map((b,i)=>['ULK_DEP','XFERX5(7)','(PA JOB)',i%2?'':'ら',`ULKCVD-${b}_WEEKLY_XFERX5-PA-PORT#`,b,`2026-04-${i%2?2:1}`,7]),...['B31','B32','B33','B35','B36','B37','B38'].map((b,i)=>['ULK_CUR','UVPA(3)','(PA JOB)',['','','ら','ら','','ら',''][i],`ULKCVD-${b}_DAILY_UVPA-PA`,b,`2026-04-${[2,3,1,3,3,1,3][i]}`,3]),...['B31','B32','B33','B35','B36','B37','B38'].map((b,i)=>['ULK_CUR','XFERX5(7)','(PA JOB)',['','','ら','ら','','ら',''][i],`ULKCVD-${b}_WEEKLY_XFERX5-PA-PORT#`,b,`2026-04-${[7,2,1,2,1,1,1][i]}`,7])
  ];
  function getTestDisplayEntity(r){const entity=String(r[0]).split('-')[0];if(entity==='TEOS_AL'||entity==='TEOS_CU')return 'TEOSPE';if(entity==='ULK_DEP'||entity==='ULK_CUR')return 'ULKCVD';return entity;}
  function getTestShift(r){const entity=String(r[0]).split('-')[0],ch=String(r[5]||'').replace(/[ABC]$/,'');if(entity==='ULK_DEP'&&String(r[1]).startsWith('D1100HINT')&&ch==='B09')return '夜班';if(entity==='ULK_DEP'&&String(r[1]).startsWith('XFERX5')){const xferNight=['B02','B04','B08','B09','B10','B12'];return xferNight.includes(ch)?'夜班':'日班';}if(entity.startsWith('TEOS')&&['B01','B08'].includes(ch))return '日班';if(entity.startsWith('TEOS')&&['B03','B12'].includes(ch))return '夜班';return r[3]==='ら'?'日班':'夜班';}
  function getTestStart(r){const entity=String(r[0]).split('-')[0],ch=String(r[5]||'').replace(/[ABC]$/,'');if(entity==='ULK_DEP'&&String(r[1]).startsWith('D1100HINT'))return ['B01','B02','B03','B04'].includes(ch)?'2026-04-02':'2026-04-01';if(entity==='ULK_DEP'&&String(r[1]).startsWith('XFERX5')){const xferStarts={B01:'2026-04-06',B02:'2026-04-07',B03:'2026-04-06',B04:'2026-04-06',B05:'2026-04-01',B06:'2026-04-02',B07:'2026-04-02',B08:'2026-04-01',B09:'2026-04-07',B10:'2026-04-07',B11:'2026-04-01',B12:'2026-04-07',B13:'2026-04-01'};return xferStarts[ch]||r[6];}if(entity==='ULK_CUR'&&ch==='B33'&&String(r[1]).startsWith('XFERX5'))return '2026-04-01';if(entity.startsWith('TEOS')&&ch==='B01'&&String(r[1]).startsWith('TEOS0.5K'))return '2026-04-03';if(entity.startsWith('TEOS')&&['B01','B03','B12'].includes(ch)&&String(r[1]).startsWith('PHMLDR'))return '2026-04-01';if(entity.startsWith('TEOS')&&ch==='B08'&&String(r[1]).startsWith('PHMLDR'))return '2026-04-02';return r[6];}

  function renderTestMachineTable(picked){const start=startTuesdayFor(picked),days=Array.from({length:7},(_,i)=>{const d=new Date(start);d.setDate(start.getDate()+i);return d;}),labels=['週二','週三','週四','週五','週六','週日','週一'],entityFilter=document.getElementById('testEntityFilter')?.value||'',recipeFilter=document.getElementById('testRecipeFilter')?.value||'',shiftFilter=document.getElementById('testShiftFilter')?.value||'',dateFilter=document.getElementById('testDateFilter')?.value||'';const dateSelect=document.getElementById('testDateFilter');if(dateSelect){const old=dateSelect.value;dateSelect.innerHTML='<option value="">全部日期</option>'+days.map((d,i)=>`<option value="${i}">${labels[i]} ${fmtYMD(d)}</option>`).join('');if([...dateSelect.options].some(o=>o.value===old))dateSelect.value=old;}let h='<table class="report test-machine"><colgroup><col style="width:7%"><col style="width:14%"><col style="width:9%"><col style="width:4%"><col style="width:22%"><col style="width:5%">'+days.map(()=>'<col style="width:5.6%">').join('')+'</colgroup><thead><tr><th class="section-title" colspan="13">測機表</th></tr><tr>';['Entity','Recipe','JOB','班別','MONITOR NAME','CH'].forEach(x=>h+=`<th class="h-green">${x}</th>`);days.forEach((d,i)=>h+=`<th class="h-green test-date-head">${labels[i]}<br>${fmtYMD(d)}</th>`);h+='</tr></thead><tbody>';TEST_MACHINE_RULES.forEach(r=>{const displayEntity=getTestDisplayEntity(r),shift=getTestShift(r),shortMonitor=String(r[4]).replace(/^[^-]+-[^_]+_/,'').replace(/-PORT#$/,'');if(entityFilter&&displayEntity!==entityFilter||recipeFilter&&r[1]!==recipeFilter||shiftFilter&&shift!==shiftFilter)return;if(dateFilter){const d=days[Number(dateFilter)],parts=getTestStart(r).split('-').map(Number),anchor=new Date(parts[0],parts[1]-1,parts[2]),diff=Math.round((d-anchor)/86400000);if(!(diff>=0&&diff%r[7]===0))return;}h+='<tr>'+[displayEntity,r[1],r[2],shift,shortMonitor,r[5]].map(x=>`<td class="test-meta" title="${escapeHtml(x)}">${escapeHtml(x)}</td>`).join('');days.forEach(d=>{const parts=getTestStart(r).split('-').map(Number),anchor=new Date(parts[0],parts[1]-1,parts[2]),diff=Math.round((d-anchor)/86400000),due=diff>=0&&diff%r[7]===0;h+=`<td class="${due?'test-yes':''}">${due?'✓':''}</td>`});h+='</tr>'});document.getElementById('testMachineTable').innerHTML=h+'</tbody></table>';document.getElementById('testMachineWeekHint').textContent=`顯示週期：${fmtYMD(start)}（週二）～${fmtYMD(days[6])}（週一）；測機規則已直接寫入頁面。`;}

    function renderTestCalendar(picked){const summaryEntities=['APF','BLOKCVD','TEOSPE','ULKCVD','OXSE'],alarmStats=rawData&&rawData.length?buildStats(picked).stats:{},summaryTarget={APF:1,BLOKCVD:5,TEOSPE:10,ULKCVD:6,OXSE:1};let summary='<table class="calendar-alarm-summary"><tr><th>Entity</th>'+summaryEntities.map(x=>`<th>${x}</th>`).join('')+'</tr><tr><th>Target</th>'+summaryEntities.map(x=>`<td>${summaryTarget[x]}</td>`).join('')+'</tr><tr><th>Alarm Counts</th>'+summaryEntities.map(x=>{const s=alarmStats[x]&&alarmStats[x].sum?alarmStats[x].sum:({}),count=s.alarmAdder||0,alert=count>0&&Math.abs(count-summaryTarget[x])<=1;return `<td class="${alert?'summary-alert':''}">${count}</td>`}).join('')+'</tr></table>';document.getElementById('calendarAlarmSummary').innerHTML=summary;const entityFilter=document.getElementById('calendarEntityFilter')?.value||'',recipeFilter=document.getElementById('calendarRecipeFilter')?.value||'',shiftFilter=document.getElementById('calendarShiftFilter')?.value||'',year=picked.getFullYear(),month=picked.getMonth(),first=new Date(year,month,1),last=new Date(year,month+1,0),start=new Date(year,month,1-first.getDay()),days=[];for(let i=0;i<42;i++){const d=new Date(start);d.setDate(start.getDate()+i);days.push(d);}let h=`<div class="calendar-title">${year}/${String(month+1).padStart(2,'0')} 測機月曆</div><div class="calendar-grid">`;['日','一','二','三','四','五','六'].forEach(x=>h+=`<div class="calendar-weekday">${x}</div>`);days.forEach(d=>{const inMonth=d.getMonth()===month,entries=[];TEST_MACHINE_RULES.forEach(r=>{const displayEntity=getTestDisplayEntity(r),shift=getTestShift(r),parts=getTestStart(r).split('-').map(Number),anchor=new Date(parts[0],parts[1]-1,parts[2]),diff=Math.round((d-anchor)/86400000);if(!inMonth||diff<0||diff%r[7]!==0)return;if(entityFilter&&displayEntity!==entityFilter||recipeFilter&&r[1]!==recipeFilter||shiftFilter&&shift!==shiftFilter)return;const machineId=(String(r[4]).match(/^[^-]+-([^_]+)_/)||[])[1]||r[5],machine=displayEntity.charAt(0)+'-'+machineId;const shortMonitor=String(r[4]).replace(/^[^-]+-[^_]+_/,'').replace(/-PORT#$/,'');entries.push({shift,machine,text:shortMonitor});});h+=`<div class="calendar-day ${inMonth?'':'other-month'}"><div class="calendar-day-num">${d.getDate()}</div>`;entries.forEach(e=>h+=`<span class="calendar-entry ${e.shift==='夜班'?'night':''}">[${e.shift==='日班'?'日':'夜'}] ${escapeHtml(e.machine)} ${escapeHtml(e.text)}</span>`);h+='</div>';});document.getElementById('testCalendarTable').innerHTML=h+'</div>';}

    function initCalendarFilters(){const e=document.getElementById('calendarEntityFilter'),r=document.getElementById('calendarRecipeFilter');if(!e||!r)return;[...new Set(TEST_MACHINE_RULES.map(x=>getTestDisplayEntity(x)))].sort().forEach(x=>e.insertAdjacentHTML('beforeend',`<option>${escapeHtml(x)}</option>`));[...new Set(TEST_MACHINE_RULES.map(x=>x[1]))].sort().forEach(x=>r.insertAdjacentHTML('beforeend',`<option>${escapeHtml(x)}</option>`));[e,r,document.getElementById('calendarShiftFilter')].forEach(x=>x&&x.addEventListener('change',()=>{const i=document.getElementById('pickDate');renderTestCalendar(new Date(i.value+'T00:00:00'));}));}

    function initTestMachineFilters(){const entitySelect=document.getElementById('testEntityFilter'),recipeSelect=document.getElementById('testRecipeFilter');if(!entitySelect||!recipeSelect)return;const entities=[...new Set(TEST_MACHINE_RULES.map(r=>getTestDisplayEntity(r)))].sort(),recipes=[...new Set(TEST_MACHINE_RULES.map(r=>r[1]))].sort();entities.forEach(x=>entitySelect.insertAdjacentHTML('beforeend',`<option value="${escapeHtml(x)}">${escapeHtml(x)}</option>`));recipes.forEach(x=>recipeSelect.insertAdjacentHTML('beforeend',`<option value="${escapeHtml(x)}">${escapeHtml(x)}</option>`));[entitySelect,recipeSelect,document.getElementById('testShiftFilter'),document.getElementById('testDateFilter')].forEach(x=>x&&x.addEventListener('change',()=>{const input=document.getElementById('pickDate');renderTestMachineTable(new Date(input.value+'T00:00:00'));}));}

  // ============ 共用日期處理函式 ============



  function toISODateLocal(d){
    const yyyy = d.getFullYear();
    const mm = String(d.getMonth()+1).padStart(2,'0');
    const dd = String(d.getDate()).padStart(2,'0');
    return `${yyyy}-${mm}-${dd}`;
  }

  function fmtYMD(d){
    const yyyy = d.getFullYear();
    const mm = String(d.getMonth()+1).padStart(2,'0');
    const dd = String(d.getDate()).padStart(2,'0');
    return `${yyyy}/${mm}/${dd}`;
  }

  function fmtYMDDash(d){
    const yyyy = d.getFullYear();
    const mm = String(d.getMonth()+1).padStart(2,'0');
    const dd = String(d.getDate()).padStart(2,'0');
    return `${yyyy}-${mm}-${dd}`;
  }

  // 顯示用：YYYY/MM/DD HH:MM:SS
  function fmtDateTime(d){
    const yyyy = d.getFullYear();
    const mm = String(d.getMonth()+1).padStart(2,'0');
    const dd = String(d.getDate()).padStart(2,'0');
    const hh = String(d.getHours()).padStart(2,'0');
    const mi = String(d.getMinutes()).padStart(2,'0');
    const ss = String(d.getSeconds()).padStart(2,'0');
    return `${yyyy}/${mm}/${dd} ${hh}:${mi}:${ss}`;
  }

  // 以「選擇日往前的禮拜二」為第一天，連續 7 天
  function startTuesdayFor(selectedDate){
    const d = new Date(selectedDate.getFullYear(), selectedDate.getMonth(), selectedDate.getDate());
    const dow = d.getDay(); // 0(日)1(一)2(二)...
    const diff = (dow - 2 + 7) % 7;
    d.setDate(d.getDate() - diff);
    return d;
  }

  function getWeekNumber(d){
    const date = new Date(d.getFullYear(), d.getMonth(), d.getDate());
    const dayNr = (date.getDay() + 6) % 7; // 週一為0
    date.setDate(date.getDate() - dayNr + 3);
    const firstThursday = new Date(date.getFullYear(), 0, 4);
    const firstDayNr = (firstThursday.getDay() + 6) % 7;
    firstThursday.setDate(firstThursday.getDate() - firstDayNr + 3);
    const weekNumber = 1 + Math.round((date - firstThursday) / (7 * 24 * 3600 * 1000));
    return weekNumber;
  }

  // 修正版：針對兩張表的 date-head 分別設定 (避免 heads[i+7])
  // down chart 作業區上方：把 Alarm 表的 ADDER 表格整張複製過去（表頭日期或內容更新後呼叫）
  function dcSyncAlarmTable(){
    const src = document.getElementById('tblAdder'), box = document.getElementById('dcAlarmSummary');
    if(!src || !box) return;
    const copy = src.cloneNode(true);
    copy.removeAttribute('id');
    box.innerHTML = '';
    box.appendChild(copy);
  }

  function setHeadersByPickedDate(picked){
    const start = startTuesdayFor(picked);

    const adderHeads = document.querySelectorAll('#tblAdder .date-head');
    const nonAdderHeads = document.querySelectorAll('#tblNonAdder .date-head');

    for(let i=0;i<7;i++){
      const d = new Date(start.getFullYear(), start.getMonth(), start.getDate());
      d.setDate(start.getDate() + i);
      const text = fmtYMD(d);

      if(adderHeads[i]) adderHeads[i].textContent = text;
      if(nonAdderHeads[i]) nonAdderHeads[i].textContent = text;
    }
    dcSyncAlarmTable();
  }

  // ============ Weekly Target Count 設定 ============

  const WEEKLY_TARGET_ADDER = {
    NISACVD: 6,
    ULKCVD: 6,
    SACVD: 7,
    TEOSPE: 10,
    CUSILPE: 5,
    BLOKCVD: 5,
    DARC: 1,
    OXSE: 1,
    APF: 1,
    TTOX: 0,
    ALDOX: 0,
    HKG: 2,
    CUTTOX: 1,
    SILPE: 0,
    CULKCVD: 0
  };

  const WEEKLY_TARGET_NON_ADDER = {
    CUSILPE: 19,
    ULKCVD: 20,
    TEOSPE: 17,
    SACVD: 14,
    NISACVD: 17,
    OXSE: 2,
    HKG: 3,
    TTOX: 2,
    DARC: 5,
    SILPE: 1,
    BLOKCVD: 2,
    APF: 5,
    CUTTOX: 3,
    CUKVALUE: 0,
    CULKCVD: 1,
    ALDOX: 1
  };

  function getWeeklyTargetCount(entity, isAdder){
    if(isAdder){
      return WEEKLY_TARGET_ADDER[entity] != null ? WEEKLY_TARGET_ADDER[entity] : 0;
    }else{
      return WEEKLY_TARGET_NON_ADDER[entity] != null ? WEEKLY_TARGET_NON_ADDER[entity] : 0;
    }
  }

  // ============ Weekly Target Rate 設定 (依照題目給定) ============

  const WEEKLY_TARGET_RATE_ADDER = {
    ULKCVD: 1.49,
    TEOSPE: 1.26,
    SACVD: 1.35,
    BLOKCVD: 1.95,
    CUSILPE: 1.09,
    CUTTOX: 0.52,
    NISACVD: 1.17,
    HKG: 1.46,
    DARC: 1.84,
    SILPE: 2.10,
    APF: 0.62,
    OXSE: 2.22,
    TTOX: 0.68,
    CULKCVD: 0.00
  };

  const WEEKLY_TARGET_RATE_NON_ADDER = {
    TEOSPE: 0.90,
    SACVD: 0.60,
    ULKCVD: 0.90,
    CUSILPE: 0.60,
    HKG: 0.60,
    NISACVD: 0.60,
    TTOX: 0.60,
    SILPE: 0.60,
    DARC: 0.60,
    BLOKCVD: 0.60,
    CUTTOX: 0.60,
    APF: 0.60,
    OXSE: 0.60,
    CULKCVD: 0.60,
    CUKVALUE: 0.60,
    ALDOX: 0.60
  };

  function getWeeklyTargetRate(entity, isAdder){
    if(isAdder){
      return WEEKLY_TARGET_RATE_ADDER[entity] != null ? WEEKLY_TARGET_RATE_ADDER[entity] : 0;
    }else{
      return WEEKLY_TARGET_RATE_NON_ADDER[entity] != null ? WEEKLY_TARGET_RATE_NON_ADDER[entity] : 0;
    }
  }

    // ============ Owner 對照表 (已移除 Owner 欄位) ============


  // ============ Excel 資料載入與處理 ============

        let rawData = [];
        let waferCountMap = {};
        let waferDetailMap = {};
    let chartAlarmStats = {};
    let chartAlarmProcessUnitStats = {}; // {weekStart|entity|ADDER/NON_ADDER: {chartId||chartName: Set(PROCESSUNIT)}}
  let chartAlarmDateStats = {}; // {weekStart|entity|ADDER/NON_ADDER: {chartId||chartName: Set(YYYY-MM-DD)}}
        let chartAlarmSeqStats = {};
        let chartPortStats = {}; // {weekStart|entity|ADDER/NON_ADDER|chartId||chartName: Set(PORTID)}
        let portLookup = {}; // {LOT|YYYY-MM-DD|A/N: Set(PORTID)}
        let portRequestSeq = 0;
    
  // {weekStart|entity|ADDER/NON_ADDER: {chartId||chartName: Set(CHART_SEQ)}}
  

  let currentDataSourceText = ''; // 顯示用：目前使用的資料來源




  function setStatus(text, color){
    const status = document.getElementById('status');
    status.textContent = text || '';
    if(color) status.style.color = color;
  }

    function showError(errText){
    const errorBox = document.getElementById('error');
    errorBox.textContent = errText || '';
    errorBox.style.display = errText ? 'block' : 'none';
  }

  async function loadFromDb(picked){
    showError('');
    setStatus('資料載入中 (DB)...', '#555');

    try{
      const qs = new URLSearchParams({op: 'alarm'});
      if(picked) qs.set('date', toISODateLocal(picked));

      const response = await withTimeout(fetch('?' + qs.toString(), {cache: 'no-store'}), 20000, 'fetch DB');
      if(!response.ok){
        throw new Error('無法讀取資料 (HTTP ' + response.status + ')');
      }
      const data = await response.json();
      if(!data.ok){
        throw new Error(data.error || 'Unknown error');
      }
            rawData = data.rows || [];

      // Wafer Count 來源：WET CLN / LASTVALUE；失敗時不影響 Alarm 表
      waferCountMap = {};
      waferDetailMap = {};
      try{
        const waferResponse = await withTimeout(fetch('?op=waferCount', {cache: 'no-store'}), 20000, 'fetch Wafer Count');
        if(waferResponse.ok){
          const waferData = await waferResponse.json();
          if(waferData.ok){
            for(const row of (waferData.rows || [])){
              const eqpid = String(row.EQPID || '').trim().toUpperCase();
              const meterType = String(row.METERTYPE || '').trim().toUpperCase();
              if(!eqpid) continue;
              const value = row.LASTVALUE;
              if(value == null || value === '') continue;
                            if(!waferCountMap[eqpid]) waferCountMap[eqpid] = {};
              if(!waferDetailMap[eqpid]) waferDetailMap[eqpid] = {};
              // P14/P56 可能同時回傳同一設備；保留較大的有效值，避免後面的 0 覆蓋正確值
              const oldValue = waferCountMap[eqpid][meterType];
              if(oldValue == null || Number(value) > Number(oldValue)){
                waferCountMap[eqpid][meterType] = value;
                waferDetailMap[eqpid][meterType] = value;
              }
            }
          }
        }
      }catch(waferErr){
        console.warn('[TF2_NPW] Wafer Count 載入失敗', waferErr);
      }

      currentDataSourceText = '來源：Database (TF2_NPW_CHART + Wafer Count)';
      setStatus(`資料載入完成。${currentDataSourceText}（rows=${rawData.length}）`, '#006400');

    }catch(err){
      console.error(err);
      setStatus('', '');
      showError('讀取資料發生錯誤：\n' + err.message);
      throw err;
    }
  }

  // 避免卡在「資料載入中...」：加上超時保護
  function withTimeout(promise, ms, label){
    let timer;
    const timeout = new Promise((_, reject)=>{
      timer = setTimeout(()=>reject(new Error((label||'operation') + ' timeout (' + ms + 'ms)')), ms);
    });
    return Promise.race([promise.finally(()=>clearTimeout(timer)), timeout]);
  }


  function buildStats(picked){
    const dbg = { totalRows: rawData ? rawData.length : 0, usedRows: 0, inWeekRows: 0, alarmRows: 0, sampleKeys: [] };

    const start = startTuesdayFor(picked);

    const days = [];
    for(let i=0;i<7;i++){
      const d = new Date(start.getFullYear(), start.getMonth(), start.getDate());
      d.setDate(start.getDate() + i);
      days.push(fmtYMDDash(d));
    }
    const stats = {};

                                chartAlarmStats = {};
    chartAlarmProcessUnitStats = {};
        chartAlarmDateStats = {};
    chartAlarmSeqStats = {};
    chartAlarmProcessUnitStats = {};
    chartPortStats = {};

    

    



    function getEntityFromProcessUnit(pu){
      if(!pu) return null;
      const s = String(pu).toUpperCase();
      const idx = s.indexOf('-');
      if(idx === -1) return s;
      return s.substring(0, idx);
    }

    for(const row of rawData){
      dbg.usedRows++;

      const processUnit = row.PROCESSUNIT;
      const entity = getEntityFromProcessUnit(processUnit);
      if(!entity) continue;

      let updateTime = row.UPDATE_TIME;
      if(!updateTime) continue;

            if(typeof updateTime === 'string'){
          updateTime = updateTime.substring(0,10);
      }else{
          const j=new Date(updateTime);
          if(isNaN(j.getTime())) continue;
          updateTime = fmtYMDDash(j);
      }

      if(!days.includes(updateTime)) continue;
      dbg.inWeekRows++;

      const MONITOR_TYPE = String(row.MONITOR_TYPE || '').toUpperCase();
      const CHART_TYPE = String(row.CHART_TYPE || '').trim().toUpperCase();
      const CHART_NAME = row.CHART_NAME || '';
      const CHART_NAME_UP = String(CHART_NAME).toUpperCase();
      const CHART_ID = row.CHART_ID || '';
      const isEng = String(row.CHART_DESC || '').trim().toUpperCase() === 'ENGINEERING';
      const alarmCnt = Number(row.ALARM_COUNT) || 0;

      const containsEng = CHART_NAME_UP.includes('ENG') || isEng;

      if(!stats[entity]){
        stats[entity] = {
          daily: {},
          sum: {
            alarmAdder:0, alarmNonAdder:0,
            totalMonAdder:0, totalMonNonAdder:0
          }
        };
      }
      const es = stats[entity];
      if(!es.daily[updateTime]){
        es.daily[updateTime] = {
          alarmAdder:0, alarmNonAdder:0,
          totalMonAdder:0, totalMonNonAdder:0
        };
      }
      const ds = es.daily[updateTime];

      const MON_CNT = 1;

      if((MONITOR_TYPE === 'NORMAL' || MONITOR_TYPE === 'PM') && !containsEng){
        if(CHART_TYPE === 'C-C'){
          ds.totalMonAdder += MON_CNT;
          es.sum.totalMonAdder += MON_CNT;
        }else if(CHART_TYPE === 'XBAR'){
          ds.totalMonNonAdder += MON_CNT;
          es.sum.totalMonNonAdder += MON_CNT;
        }
      }

      if(!(MONITOR_TYPE === 'NORMAL' || MONITOR_TYPE === 'PM')) continue;
      if(!(alarmCnt >= 1)) continue;
      if(containsEng) continue;

      dbg.alarmRows++;
      if(dbg.sampleKeys.length < 3){
        dbg.sampleKeys.push({ entity, updateTime, CHART_TYPE, MONITOR_TYPE, alarmCnt });
      }


      let isAdder = false;
      if(CHART_TYPE === 'C-C'){
        isAdder = true;
        ds.alarmAdder += 1;
        es.sum.alarmAdder += 1;
      }else if(CHART_TYPE === 'XBAR'){
        isAdder = false;
        ds.alarmNonAdder += 1;
        es.sum.alarmNonAdder += 1;
      }else{
        continue;
      }

            // Chart 層級 alarm 統計
            const key = fmtYMDDash(start) + '|' + entity + '|' + (isAdder ? 'ADDER' : 'NON_ADDER');
      if(!chartAlarmStats[key]) chartAlarmStats[key] = {};
      const chartKey = CHART_ID + '||' + CHART_NAME;
      if(!chartAlarmStats[key][chartKey]) chartAlarmStats[key][chartKey] = 0;
      chartAlarmStats[key][chartKey] += 1;

      // 記錄該 chartKey 在本週出現過的 PROCESSUNIT（用來決定 site=12AP14）
      if(!chartAlarmProcessUnitStats[key]) chartAlarmProcessUnitStats[key] = {};
      if(!chartAlarmProcessUnitStats[key][chartKey]) chartAlarmProcessUnitStats[key][chartKey] = new Set();
      chartAlarmProcessUnitStats[key][chartKey].add(String(processUnit || '').trim());


            // Chart 層級 alarm 日期(用來判斷同 chart 同週多天 & 顯示日期)
      if(!chartAlarmDateStats[key]) chartAlarmDateStats[key] = {};
      if(!chartAlarmDateStats[key][chartKey]) chartAlarmDateStats[key][chartKey] = new Set();
      chartAlarmDateStats[key][chartKey].add(updateTime);

            // Chart Seq (用於查 Map)
      const chartSeq = row.CHART_SEQ;
      const portKey = String(row.LOT || '') + '|' + updateTime + '|' + (isAdder ? 'A' : 'N');
      const ports = portLookup[portKey];
      if(ports && ports.size){
      const portStatKey = key + '|' + chartKey;
      if(!chartPortStats[portStatKey]) chartPortStats[portStatKey] = new Set();
      ports.forEach(p => chartPortStats[portStatKey].add(p));
      }
      if(chartSeq != null && String(chartSeq).trim() !== ''){
        if(!chartAlarmSeqStats[key]) chartAlarmSeqStats[key] = {};
        if(!chartAlarmSeqStats[key][chartKey]) chartAlarmSeqStats[key][chartKey] = new Set();
        chartAlarmSeqStats[key][chartKey].add(String(chartSeq).trim());
      }

      



    }

        // Debug output
    console.log('[TF2_NPW debug]', dbg);
    setStatus((document.getElementById('status').textContent || '') + ` | inWeek=${dbg.inWeekRows}, alarm=${dbg.alarmRows}`, '#006400');

    return {stats, days};

  }

    function updateTableByStats(tableId, stats, days, isAdder, picked){
    const tbl = document.getElementById(tableId);
    const tbody = tbl.querySelector('tbody');
    const rows = tbody.querySelectorAll('tr[data-entity]');

    // 只計算表格列出的 Entity (TF2_EQ2)
    let eq2TotalAlarm = 0;
    let eq2TotalMonitor = 0;

    // 計算所有 Entity 的總和 (Total Alarm)
    let grandTotalAlarm = 0;
    let grandTotalMonitor = 0;


    const start = startTuesdayFor(picked);
    const pickedMidnight = new Date(picked);
    pickedMidnight.setHours(0,0,0,0);
    const startMidnight = new Date(start);
    startMidnight.setHours(0,0,0,0);

    const dayIndex = Math.floor((pickedMidnight - startMidnight) / (24*3600*1000));
    const dayOfRange = Math.min(Math.max(dayIndex + 1, 1), 7);

        // 先把 stats 內所有 entity 的總和算出來
    for(const entity in stats){
      const s = stats[entity];
      if(!s || !s.sum) continue;
      if(isAdder){
        grandTotalAlarm += (s.sum.alarmAdder || 0);
        grandTotalMonitor += (s.sum.totalMonAdder || 0);
      }else{
        grandTotalAlarm += (s.sum.alarmNonAdder || 0);
        grandTotalMonitor += (s.sum.totalMonNonAdder || 0);
      }
    }

    rows.forEach(row=>{

      const entity = row.getAttribute('data-entity');
      const entityStats = stats[entity] || null;

      const dateTds = Array.from(row.querySelectorAll('td')).slice(1,8);
      let alarmCount = 0;

      for(let i=0;i<7;i++){
        const dayStr = days[i];
        let value = '';
        if(entityStats && entityStats.daily[dayStr]){
          const ds = entityStats.daily[dayStr];
          value = isAdder ? (ds.alarmAdder || '') : (ds.alarmNonAdder || '');
        }
        dateTds[i].textContent = value ? String(value) : '';
      }

      let totalMonitor = 0;
      if(entityStats){
        if(isAdder){
          alarmCount = entityStats.sum.alarmAdder || 0;
          totalMonitor = entityStats.sum.totalMonAdder || 0;
        }else{
          alarmCount = entityStats.sum.alarmNonAdder || 0;
          totalMonitor = entityStats.sum.totalMonNonAdder || 0;
        }
      }

      const tds = row.querySelectorAll('td');

            // Alarm Counts (第 9 欄)
            const alarmTd = tds[8];
      alarmTd.textContent = alarmCount ? String(alarmCount) : '0';



      // Weekly Target Count
      const weeklyTargetCount = getWeeklyTargetCount(entity, isAdder);

      // Weekly to Day Target = Weekly Target Count * (今天是第幾天 / 7) (四捨五入)
      let weeklyToDayTarget = 0;
      if (dayOfRange > 0){
        weeklyToDayTarget = Math.round(weeklyTargetCount * (dayOfRange / 7));
      }

      // Over Weekly to Day Count (第 10 欄，barcell)
      const overTd = tds[9];
      const bar = overTd.querySelector('.bar');
      const txt = overTd.querySelector('.txt');

      const overCount = Math.max(0, alarmCount - weeklyToDayTarget);
      txt.textContent = overCount ? String(overCount) : '0';

      let widthPercent = 0;
      if (overCount > 0) widthPercent = Math.min(100, overCount * 10);
      overTd.style.setProperty('--w', widthPercent + '%');

            // Weekly to Day Target (第 11 欄) & Weekly Target Count (第 12 欄)
            tds[10].textContent = weeklyToDayTarget ? String(weeklyToDayTarget) : '0';
      tds[11].textContent = weeklyTargetCount ? String(weeklyTargetCount) : '0';



      // Alarm rate (第 13 欄)
      let alarmRate = 0;
      if(totalMonitor > 0) alarmRate = alarmCount / totalMonitor;
      tds[12].textContent = (alarmRate*100).toFixed(2) + '%';

      // Weekly Target Rate (第 14 欄)
      const weeklyTargetRateVal = getWeeklyTargetRate(entity, isAdder);
      tds[13].textContent = weeklyTargetRateVal.toFixed(2) + '%';

      // Total Monitor Count (第 15 欄)
      tds[14].textContent = totalMonitor ? String(totalMonitor) : '0';

      // Alarm Counts > Weekly Target Count 時粉紅色顯示
      if(alarmCount > weeklyTargetCount){
        alarmTd.classList.add('alarm-over-target');
      }else{
        alarmTd.classList.remove('alarm-over-target');
      }

            eq2TotalAlarm += alarmCount;
      eq2TotalMonitor += totalMonitor;

    });

        // 更新表尾：TF2_EQ2 Alarm (只算表格列出的 entity)
    if(isAdder){
      document.getElementById('adderEq2Alarm').textContent = String(eq2TotalAlarm);
      document.getElementById('adderEq2AlarmRate').textContent =
        eq2TotalMonitor>0 ? (eq2TotalAlarm/eq2TotalMonitor*100).toFixed(2)+'%' : '0%';
      document.getElementById('adderEq2WeeklyTargetRate').textContent = '1.48%';

      // Total Alarm (所有 entity)
      document.getElementById('adderTotalAlarm').textContent = String(grandTotalAlarm);
      document.getElementById('adderTotalAlarmRate').textContent =
        grandTotalMonitor>0 ? (grandTotalAlarm/grandTotalMonitor*100).toFixed(2)+'%' : '0%';
      document.getElementById('adderTotalWeeklyTargetRate').textContent = '1.48%';
    }else{
      document.getElementById('nonAdderEq2Alarm').textContent = String(eq2TotalAlarm);
      document.getElementById('nonAdderEq2AlarmRate').textContent =
        eq2TotalMonitor>0 ? (eq2TotalAlarm/eq2TotalMonitor*100).toFixed(2)+'%' : '0%';
      document.getElementById('nonAdderEq2WeeklyTargetRate').textContent = '0.75%';

      // Total Alarm (所有 entity)
      document.getElementById('nonAdderTotalAlarm').textContent = String(grandTotalAlarm);
      document.getElementById('nonAdderTotalAlarmRate').textContent =
        grandTotalMonitor>0 ? (grandTotalAlarm/grandTotalMonitor*100).toFixed(2)+'%' : '0%';
      document.getElementById('nonAdderTotalWeeklyTargetRate').textContent = '0.75%';
    }


    // 右邊第3格(綠色) > 右邊第5格(黃色) 時，綠色那格變粉紅色
    const tfoot = tbl.querySelector('tfoot tr');
    if(tfoot){
      const cells = tfoot.querySelectorAll('td');
      const greenCell = cells[2];
      const yellowCell = cells[5];

      if(greenCell && yellowCell){
        const greenVal = parseFloat(greenCell.textContent.replace('%','').trim()) || 0;
        const yellowVal = parseFloat(yellowCell.textContent.replace('%','').trim()) || 0;

        if(greenVal > yellowVal){
          greenCell.classList.add('total-green-over-yellow');
        }else{
          greenCell.classList.remove('total-green-over-yellow');
        }
      }
    }
  }

        async function loadPorts(picked){
    const seq = ++portRequestSeq;
    portLookup = {};
    try{
      const qs = new URLSearchParams({op:'port', date:toISODateLocal(picked)});
      const response = await withTimeout(fetch('?' + qs.toString(), {cache:'no-store'}), 120000, 'fetch Port');
      if(!response.ok) throw new Error('Port HTTP ' + response.status);
      const data = await response.json();
      if(seq !== portRequestSeq || !data.ok) return;
      for(const row of (data.rows || [])){
        const port = String(row.PORTID ?? '').trim();
        if(!port) continue;
        const key = String(row.LOT ?? '') + '|' + String(row.UPDATE_TIME ?? '') + '|' + String(row.BLK || 'A');
        if(!portLookup[key]) portLookup[key] = new Set();
        portLookup[key].add(port);
      }
      refreshTables(picked);
    }catch(err){
      console.warn('[TF2_NPW] Port 載入失敗', err);
    }
  }

  function refreshTables(picked){
    if(!rawData || rawData.length === 0) return;
    const {stats, days} = buildStats(picked);
    updateTableByStats('tblAdder', stats, days, true, picked);
    updateTableByStats('tblNonAdder', stats, days, false, picked);
    dcSyncAlarmTable();

    // 直接顯示 chart detail 在圖表下方
    renderInlineChartDetails(picked);
  }


    // ========== Inline Chart Detail (顯示於表格下方) ==========

    function escapeHtml(s){
    return String(s ?? '')
      .replaceAll('&','&amp;')
      .replaceAll('<','&lt;')
      .replaceAll('>','&gt;')
      .replaceAll('"','&quot;')
      .replaceAll("'",'&#39;');
  }

  function getWaferCountEqpid(chartName, entity, processUnit){
    const name = String(chartName || '').toUpperCase();
    const match = name.match(/(?:^|[-_])(APF|BLOKCVD|TEOSPE|ULKCVD|OXSE)-(B\d{2,3})(?:[-_]|$)/i);
    if(match) return `${match[1].toUpperCase()}-${match[2].toUpperCase()}`;

    const pu = String(processUnit || '').toUpperCase();
    const puMatch = pu.match(/^(APF|BLOKCVD|TEOSPE|ULKCVD|OXSE)-(B\d{2,3})/i);
    if(puMatch) return `${puMatch[1].toUpperCase()}-${puMatch[2].toUpperCase()}`;
    return `${String(entity || '').toUpperCase()}-`;
  }

    function getWaferCount(eqpid){
    const meters = waferCountMap[String(eqpid || '').toUpperCase()] || {};
    const preferred = ['BUFFER_WET_CLEAN','WET CLEAN','WET_CLEAN','WETCLN','LASTVALUE','WAFERCOUNT'];
    for(const key of preferred){
      const value = meters[key];
      if(value != null && value !== '' && Number.isFinite(Number(value)) && Number(value) > 0) return value;
    }
    const fallbackKey = Object.keys(meters).find(k =>
      /WET.*CLN|WET.*CLEAN|LASTVALUE|WAFERCOUNT/i.test(k) &&
      Number.isFinite(Number(meters[k])) && Number(meters[k]) > 0
    );
    if(fallbackKey) return meters[fallbackKey];
    return Object.keys(meters).length ? 0 : '-';
  }

    function buildInlineChartDetailHtml(picked, isAdder){
    const start = startTuesdayFor(picked);
    const blockLabel = isAdder ? 'ADDER' : 'NON-ADDER';

        const entities = ['APF','BLOKCVD','TEOSPE','ULKCVD','OXSE'];


    // 重複標註條件：同一張表內
    // - 同一個 CHART_NAME 出現在 >=2 筆(可能跨 entity / 不同 chartId)
    // - 或者同一個 CHART_ID 在同一週有 >=2 個不同 alarm 日期 (例如 SACVD-B07 兩天都有)
    const chartNameFreq = {};
    const allRows = [];

    for(const entity of entities){
            const chartMap = getChartAlarmDetail(start, entity, isAdder) || {};
      const dateMap = getChartAlarmDateDetail(start, entity, isAdder) || {};
      const puMap = getChartProcessUnitDetail(start, entity, isAdder) || {};


      for(const chartKey in chartMap){
        const cnt = chartMap[chartKey];
                const [chartId, chartName] = chartKey.split('||');

                const nameKey = (chartName || '').toString().trim().toUpperCase();
        if(nameKey){
          chartNameFreq[nameKey] = (chartNameFreq[nameKey] || 0) + 1;
        }

        const dateSet = dateMap[chartKey];
        const dates = dateSet ? Array.from(dateSet).sort().reverse() : [];

                // NON-ADDER：只保留 CHART_NAME 含 RANGE 或 U% 的
        if(!isAdder && !/RANGE|U%/i.test(String(chartName || ''))){
          continue;
        }

                const puSet = puMap[chartKey];
                const processUnit = (puSet && puSet.size) ? Array.from(puSet)[0] : '';
                const waferEqpid = getWaferCountEqpid(chartName, entity, processUnit);
                const waferCount = getWaferCount(waferEqpid);
                allRows.push({ entity, chartId, chartName, cnt, nameKey, dates, processUnit, waferCount });


      }
    }

    if(allRows.length === 0){
            return `<div class="inline-empty">${blockLabel}：本週 APF / BLOKCVD / TEOSPE / ULKCVD / OXSE 無 Alarm 記錄。</div>`;

    }

                function entityOrder(entity){
          const order = {
            APF: 0,
            BLOKCVD: 1,
            TEOSPE: 2,
            ULKCVD: 3,
            OXSE: 4
          };
          return order[entity] != null ? order[entity] : 99;
        }


        // Sort charts by their latest alarm date, then keep the original tie-breakers.
        allRows.sort((a,b)=>{
          const dateOrder = (b.dates[0] || '').localeCompare(a.dates[0] || '');
          if(dateOrder !== 0) return dateOrder;

          const ea = entityOrder(a.entity);
          const eb = entityOrder(b.entity);
          if(ea !== eb) return ea - eb;

          if(b.cnt !== a.cnt) return b.cnt - a.cnt;
          return String(a.chartName||'').localeCompare(String(b.chartName||''));
        });




        const cols = getChartDetailColState(isAdder);

    let html = `
            <table class="chart-detail" data-detail-type="${isAdder ? 'ADDER' : 'NON_ADDER'}">
                <colgroup>
                          <col style="width:92px;" data-col="entity" />
                          <col style="width:90px;" data-col="chart_id" />
                          <col style="width:320px;" data-col="chart_name" />
                          <col style="width:90px;" data-col="alarm_cnt" />
                          <col style="width:95px;" data-col="wafer_count" />
                                                    <col style="width:95px;" data-col="alarm_dates" />
                          <col style="width:70px;" data-col="port" />

                          <col class="chart-prev" data-col="preview" />
                          <col style="width:200px;" data-col="pre" />
                          <col style="width:200px;" data-col="adder_map" />
                          <col style="width:140px;" data-col="measure_pu" />
                        </colgroup>

                <thead>
                  <tr>
                    <th colspan="10">${blockLabel} - Chart Alarm Detail (W${getWeekNumber(picked)})</th>
                  </tr>
                  <tr>
                    <th data-col="entity">Entity</th>
                    <th data-col="chart_id">CHART_ID</th>
                    <th data-col="chart_name">CHART_NAME</th>
                    <th data-col="alarm_cnt" style="text-align:center;">Alarm 次數</th>
                    <th data-col="wafer_count" style="text-align:center;">Wafer Count</th>
                                        <th data-col="alarm_dates" style="width:35px;">ALARM 日期</th>
                    <th data-col="port">Port</th>

                    <th data-col="preview">Preview</th>
                    <th data-col="pre">PRE</th>
                    <th data-col="adder_map">ADDER MAP</th>
                    <th data-col="measure_pu">MeasurePU</th>
                  </tr>
                </thead>
                <tbody>


    `;


    for(const r of allRows){
            const url = buildChartUrl(r.chartId, isAdder, r.processUnit);

            // MAP（只需要 ADDER）
            const puUp = String(r.processUnit || '').trim().toUpperCase();
            const site = puUp.startsWith('OXSE-A') ? '12AP14' : '12AP58';
            const chartSeqMap = isAdder ? (getChartAlarmSeqDetail(start, r.entity, true) || {}) : null;
            const chartKey = `${r.chartId || ''}||${r.chartName || ''}`;
            const seqSet = (isAdder && chartSeqMap) ? chartSeqMap[chartKey] : null;
            const chartSeq = (seqSet && seqSet.size) ? Array.from(seqSet)[0] : '';

            const mapUrl = (isAdder && chartSeq)
              ? `http://10.10.101.170/Project1/_Blob_ShowImage_4WebResultLoop.asp?site=${encodeURIComponent(site)}`
                + `&uchart_id=${encodeURIComponent(r.chartId || '')}`
                + `&chart_seq=${encodeURIComponent(chartSeq)}`
                + `&PointValue=10`
              : '';



            const nameHtml = url
        ? `<a href="openie:${encodeURIComponent(url)}" target="_blank" rel="noopener noreferrer">${escapeHtml(r.chartName || '')}</a>`
        : escapeHtml(r.chartName || '');


            const dupByName = r.nameKey && (chartNameFreq[r.nameKey] >= 2);
      const dupByMultiDay = Array.isArray(r.dates) && r.dates.length >= 2;
      const isDup = dupByName || dupByMultiDay;
      const dupMark = isDup ? 'Y' : '';

            const datesText = (r.dates && r.dates.length)
              ? r.dates.join(', ')
              : '';
            const portStatKey = fmtYMDDash(start) + '|' + r.entity + '|' + (isAdder ? 'ADDER' : 'NON_ADDER') + '|' + chartKey;
            const portSet = chartPortStats[portStatKey];
            const portsText = portSet && portSet.size ? Array.from(portSet).sort().join(', ') : '';

            const todayStr = fmtYMDDash(picked);
      const isTodayAlarm = Array.isArray(r.dates) && r.dates.includes(todayStr);
      const dateCellClass = isTodayAlarm ? 'alarm-today' : '';


            // NON-ADDER：除了包含 RANGE 或 U% 的 CHART_NAME，其餘整列底色反灰(但仍顯示)
      const nonAdderDim = (!isAdder) && !/RANGE|U%/i.test(String(r.chartName || ''));

      // 黃底優先：若 isDup 為 true，就不要再套灰底
      const rowClass = isDup ? 'dup-chart' : (nonAdderDim ? 'dim-row' : '');

                                                const previewHtml = url
              ? `<a href="openie:${encodeURIComponent(url)}" target="_blank" rel="noopener noreferrer" title="Open chart (IE)">
                   <img class="chart-thumb" data-chart-id="${escapeHtml(r.chartId || '')}" data-is-adder="${isAdder ? '1' : '0'}" data-process-unit="${escapeHtml(r.processUnit || '')}" alt="${escapeHtml(r.chartId || '')}" loading="lazy" />
                 </a>`
              : '';

            // 防呆：不要在這裡重複宣告 chartKey/chartSeq（避免 JS SyntaxError 導致整頁中斷，Excel 讀不到）


            const preMapHtml = (isAdder && mapUrl)
                    ? `<span class="pre-map" data-site="${escapeHtml(site)}" data-uchart-id="${escapeHtml(r.chartId || '')}" data-chart-seq="${escapeHtml(chartSeq)}" style="color:#999;">...</span>`
                    : '<span style="color:#999;">-</span>';

            const measurePuHtml = (isAdder && mapUrl)
              ? `<span class="map-info" data-site="${escapeHtml(site)}" data-uchart-id="${escapeHtml(r.chartId || '')}" data-chart-seq="${escapeHtml(chartSeq)}" style="color:#999;">...</span>`
              : '<span style="color:#999;">-</span>';




            





            const preCellHtml = isAdder ? preMapHtml : '<span style="color:#999;">-</span>';
      const adderMapCellHtml = isAdder
        ? `<span class="adder-map" data-site="${escapeHtml(site)}" data-uchart-id="${escapeHtml(r.chartId || '')}" data-chart-seq="${escapeHtml(chartSeq)}" style="color:#999;">...</span>`
        : '<span style="color:#999;">-</span>';
      const measureCellHtml = isAdder ? measurePuHtml : '<span style="color:#999;">-</span>';

      html += `
                <tr class="${rowClass}">
          <td data-col="entity">${escapeHtml(r.entity)}</td>
          <td data-col="chart_id">${escapeHtml(r.chartId || '')}</td>
          <td data-col="chart_name">${nameHtml}</td>
          <td data-col="alarm_cnt" style="text-align:center;">${escapeHtml(r.cnt)}</td>
          <td data-col="wafer_count" style="text-align:center;"><a href="#" class="wafer-count-link" data-eqpid="${escapeHtml(getWaferCountEqpid(r.chartName, r.entity, r.processUnit))}">${escapeHtml(r.waferCount)}</a></td>
          <td data-col="alarm_dates" class="${dateCellClass}">${escapeHtml(datesText)}</td>
          <td data-col="port">${escapeHtml(portsText)}</td>
          <td data-col="preview">${previewHtml}</td>
          <td data-col="pre">${preCellHtml}</td>
          <td data-col="adder_map">${adderMapCellHtml}</td>
          <td data-col="measure_pu">${measureCellHtml}</td>
        </tr>


      `;




    }

    html += `
        </tbody>
      </table>
    `;

    return html;
  }


    function renderInlineChartDetails(picked){
    const adderBox = document.getElementById('adderChartDetail');
    const nonAdderBox = document.getElementById('nonAdderChartDetail');

        if(adderBox) adderBox.innerHTML = buildInlineChartDetailHtml(picked, true);
    if(nonAdderBox) nonAdderBox.innerHTML = buildInlineChartDetailHtml(picked, false);

    // 套用勾選的欄位顯示狀態
    applyChartDetailColVisibility();


        // 產生完表格後，再把每一張縮圖的 src 補上
    hydrateChartThumbs();

    // 再把 MAP 相關資訊（MeasurePU）補上
    hydrateMapInfo();

    // 再把 PRE MAP 圖補上
    hydratePreMapThumbs();

    // 再把 ADDER MAP 圖補上
    hydrateAdderMapThumbs();

  }


        async function hydrateMapInfo(){

      const nodes = Array.from(document.querySelectorAll('.map-info[data-uchart-id][data-chart-seq]'));
      if(!nodes.length) return;

      const CONCURRENCY = 6;
      let idx = 0;

      async function worker(){
        while(idx < nodes.length){
          const myIdx = idx++;
          const el = nodes[myIdx];
          const site = el.getAttribute('data-site') || '12AP58';
          const uchartId = el.getAttribute('data-uchart-id') || '';
          const chartSeq = el.getAttribute('data-chart-seq') || '';

          try{
            const url = `TF2api/SpcMapInfoProxy.ashx?site=${encodeURIComponent(site)}`
              + `&uchart_id=${encodeURIComponent(uchartId)}`
              + `&chart_seq=${encodeURIComponent(chartSeq)}`
              + `&PointValue=10`;

            const resp = await fetch(url, { credentials:'include' });
            if(!resp.ok) throw new Error('HTTP ' + resp.status);
            const data = await resp.json();
            if(!data || !data.ok){
              el.textContent = '-';
              continue;
            }

                        el.style.color = '#111';
            if(data.measurePU){
              const s = String(data.measurePU);
                            // 只要顯示 CUSFSCAN-B06（把 ^SP5^ 也拿掉）
              const m = s.match(/\^SP5\^([^\^\s<]+)/i);
              el.textContent = m ? m[1] : s;

            }else{
              el.textContent = '-';
            }

          }catch(e){
            el.textContent = '-';
          }
        }
      }

            await Promise.all(Array.from({length: Math.min(CONCURRENCY, nodes.length)}, worker));
    }

    async function hydratePreMapThumbs(){
      const nodes = Array.from(document.querySelectorAll('.pre-map[data-uchart-id][data-chart-seq]'));
      if(!nodes.length) return;

      const CONCURRENCY = 6;
      let idx = 0;

      async function worker(){
        while(idx < nodes.length){
          const myIdx = idx++;
          const el = nodes[myIdx];
          const site = el.getAttribute('data-site') || '12AP58';
          const uchartId = el.getAttribute('data-uchart-id') || '';
          const chartSeq = el.getAttribute('data-chart-seq') || '';

          try{
            const url = `TF2api/SpcMapInfoProxy.ashx?site=${encodeURIComponent(site)}`
              + `&uchart_id=${encodeURIComponent(uchartId)}`
              + `&chart_seq=${encodeURIComponent(chartSeq)}`
              + `&PointValue=10`;

            const resp = await fetch(url, { credentials:'include' });
            if(!resp.ok) throw new Error('HTTP ' + resp.status);
            const data = await resp.json();
            if(!data || !data.ok || !data.preMapImgUrl){
              el.textContent = '-';
              continue;
            }

            const imgUrl = String(data.preMapImgUrl);
            el.innerHTML = `<a href="openie:${encodeURIComponent(imgUrl)}" target="_blank" rel="noopener noreferrer" title="Open PRE MAP (IE)">`
              + `<img class="adder-map-thumb" src="${escapeHtml(imgUrl)}" alt="PRE MAP" loading="lazy" />`
              + `</a>`;
          }catch(e){
            el.textContent = '-';
          }
        }
      }

      await Promise.all(Array.from({length: Math.min(CONCURRENCY, nodes.length)}, worker));
    }

    async function hydrateAdderMapThumbs(){
      const nodes = Array.from(document.querySelectorAll('.adder-map[data-uchart-id][data-chart-seq]'));
      if(!nodes.length) return;

      const CONCURRENCY = 6;
      let idx = 0;

      async function worker(){
        while(idx < nodes.length){
          const myIdx = idx++;
          const el = nodes[myIdx];
          const site = el.getAttribute('data-site') || '12AP58';
          const uchartId = el.getAttribute('data-uchart-id') || '';
          const chartSeq = el.getAttribute('data-chart-seq') || '';

          try{
            const url = `TF2api/SpcMapInfoProxy.ashx?site=${encodeURIComponent(site)}`
              + `&uchart_id=${encodeURIComponent(uchartId)}`
              + `&chart_seq=${encodeURIComponent(chartSeq)}`
              + `&PointValue=10`;

            const resp = await fetch(url, { credentials:'include' });
            if(!resp.ok) throw new Error('HTTP ' + resp.status);
            const data = await resp.json();
            if(!data || !data.ok || !data.adderMapImgUrl){
              el.textContent = '-';
              continue;
            }

            const imgUrl = String(data.adderMapImgUrl);
            el.innerHTML = `<a href="openie:${encodeURIComponent(imgUrl)}" target="_blank" rel="noopener noreferrer" title="Open ADDER MAP (IE)">`
              + `<img class="adder-map-thumb" src="${escapeHtml(imgUrl)}" alt="ADDER MAP" loading="lazy" />`
              + `</a>`;
          }catch(e){
            el.textContent = '-';
          }
        }
      }

      await Promise.all(Array.from({length: Math.min(CONCURRENCY, nodes.length)}, worker));
    }

    async function hydrateChartThumbs(){


      const thumbs = Array.from(document.querySelectorAll('img.chart-thumb[data-chart-id]'))
        .filter(img => !img.getAttribute('src'));


      // 先給所有未載入的縮圖一個 loading 狀態
      thumbs.forEach(img=>{
        img.style.opacity = '0.55';
        img.style.background = '#f0f0f0';
      });

      // 併發限制（同時最多 N 張）
      const CONCURRENCY = 6;
      let idx = 0;

      async function worker(){
        while(idx < thumbs.length){
          const myIdx = idx++;
          const img = thumbs[myIdx];
                    const chartId = img.getAttribute('data-chart-id');
          const isAdder = img.getAttribute('data-is-adder') === '1';
          const processUnit = img.getAttribute('data-process-unit') || '';


          try{
                        const previewUrl = await fetchChartPreviewImageUrl(chartId, isAdder, processUnit);

            if(previewUrl){
              img.src = previewUrl;
              img.style.opacity = '1';
            }else{
              img.alt = (chartId || '') + ' (no preview)';
              img.style.display = 'block';
              img.style.padding = '6px';
            }
          }catch(e){
            img.alt = (chartId || '') + ' (no preview)';
            img.style.display = 'block';
            img.style.padding = '6px';
          }
        }
      }

      await Promise.all(Array.from({length: Math.min(CONCURRENCY, thumbs.length)}, worker));
    }


    




  // ========== 簡易 Modal 相關函式 ==========


  function openChartModal(title, contentHtml){
    const backdrop = document.getElementById('chartModalBackdrop');
    const titleEl = document.getElementById('chartModalTitle');
    const contentEl = document.getElementById('chartModalContent');

    titleEl.textContent = title;
    contentEl.innerHTML = contentHtml;
    backdrop.style.display = 'flex';
  }

    function closeChartModal(){
    document.getElementById('chartModalBackdrop').style.display = 'none';
  }

  function buildWaferDetailHtml(eqpid){
    const detail = waferDetailMap[String(eqpid || '').toUpperCase()] || {};
    const keys = Object.keys(detail).sort();
    if(!keys.length) return '<div class="modal-empty">找不到 Wafer Count Detail。</div>';
        const displayRows = [];
    keys.forEach(key=>{
      const displayKey = ['SLIT_VALVE_DOOR','SLIT_VALUE','SLIT_VALVE','DOOR'].includes(key) ? 'DOOR' : key;
      // 同一設備若有多個 Door 欄位，只顯示一個 DOOR
      if(displayKey === 'DOOR' && displayRows.some(x=>x.key === 'DOOR')) return;
      displayRows.push({key:displayKey, value:detail[key]});
    });
    return `<div style="font-weight:700;margin-bottom:6px;">${escapeHtml(eqpid)}</div>`
      + '<table><thead><tr><th>KEY</th><th>VALUE</th></tr></thead><tbody>'
      + displayRows.map(row => `<tr><td>${escapeHtml(row.key)}</td><td>${escapeHtml(row.value)}</td></tr>`).join('')
      + '</tbody></table>';
  }

  function bindWaferCountClick(){
    document.addEventListener('click', e=>{
      const link = e.target.closest('.wafer-count-link');
      if(!link) return;
      e.preventDefault();
      const eqpid = link.getAttribute('data-eqpid') || '';
      openChartModal(`EQPID Detail - ${eqpid}`, buildWaferDetailHtml(eqpid));
    });
  }

  function bindModalEvents(){
    const backdrop = document.getElementById('chartModalBackdrop');
    document.getElementById('chartModalClose').addEventListener('click', closeChartModal);
    backdrop.addEventListener('click', (e)=>{
      if(e.target === backdrop) closeChartModal();
    });
  }

        function getChartAlarmDetail(startDate, entity, isAdder){
    const key = fmtYMDDash(startDate) + '|' + entity + '|' + (isAdder ? 'ADDER' : 'NON_ADDER');
    return chartAlarmStats[key] || null;
  }

  function getChartProcessUnitDetail(startDate, entity, isAdder){
    const key = fmtYMDDash(startDate) + '|' + entity + '|' + (isAdder ? 'ADDER' : 'NON_ADDER');
    return chartAlarmProcessUnitStats[key] || null;
  }


    function getChartAlarmDateDetail(startDate, entity, isAdder){
    const key = fmtYMDDash(startDate) + '|' + entity + '|' + (isAdder ? 'ADDER' : 'NON_ADDER');
    return chartAlarmDateStats[key] || null;
  }

    function getChartAlarmSeqDetail(startDate, entity, isAdder){
    const key = fmtYMDDash(startDate) + '|' + entity + '|' + (isAdder ? 'ADDER' : 'NON_ADDER');
    return chartAlarmSeqStats[key] || null;
  }

  




        function buildChartUrl(chartId, isAdder, processUnit) {
          if(!chartId) return null;

          // 需求：只有 OXSE-AXX (以 PROCESSUNIT 判斷，例如 OXSE-A01) 的 chart 要改 site=12AP14
          // 其餘維持 12AP58
          const puUp = String(processUnit || '').trim().toUpperCase();
          const site = puUp.startsWith('OXSE-A') ? '12AP14' : '12AP58';

          // 新需求：點開 chart 頁面改用 ADDERSPCChart.aspx
          // (isAdder=true => CHART_TYPE=C-C；isAdder=false => CHART_TYPE=XBAR)
          const chartType = isAdder ? 'C-C' : 'XBAR';

          return `http://10.10.101.170/projectsite/SPCTool/ADDERSPCChart.aspx?site=${site}`
            + `&UCHART_ID=${encodeURIComponent(chartId)}`
            + `&CHART_TYPE=${encodeURIComponent(chartType)}`
            + `&DateFrom=`
            + `&DataCount=50`
            + `&DataType=OFFSPC`;
        }



    // 由 PreviewMultiSPCTypeChart 頁面抓出當次產生的縮圖 (navi_SPC__...jpg)
    // 注意：縮圖檔名含隨機字串，每次開啟可能不同，所以必須先 fetch 圖表頁再解析
        async function fetchChartPreviewImageUrl(chartId, isAdder, processUnit){
      if(!chartId) return null;

      const puUp = String(processUnit || '').trim().toUpperCase();
      const site = puUp.startsWith('OXSE-A') ? '12AP14' : '12AP58';

      // 前端直接抓 10.10.101.170 會被 CORS 擋；改走同站台的 proxy
      // 追加 site 讓後端 proxy 決定要抓哪個 site
      const proxyUrl = `TF2api/SpcPreviewProxy.ashx?chartId=${encodeURIComponent(chartId)}&site=${encodeURIComponent(site)}`;


      try{
        const resp = await fetch(proxyUrl, { credentials: 'include' });
        if(!resp.ok) return null;
        const data = await resp.json();
        if(!data || !data.ok) return null;
        return data.imageUrl || null;
      }catch(e){
        return null;
      }
    }





    function buildChartDetailHtml(chartMap, isAdder, puMap){
    if(!chartMap || Object.keys(chartMap).length === 0){
      return '<div class="modal-empty">本週此 Entity 無 Alarm 記錄。</div>';
    }

    let rows = '';
    for(const chartKey in chartMap){
      const count = chartMap[chartKey];
      const [chartId, chartName] = chartKey.split('||');

      const puSet = puMap ? puMap[chartKey] : null;
      const processUnit = (puSet && puSet.size) ? Array.from(puSet)[0] : '';

      const url = buildChartUrl(chartId, isAdder, processUnit);
            const nameCellHtml = url
        ? `<a href="openie:${encodeURIComponent(url)}" target="_blank" rel="noopener noreferrer">${chartName || ''}</a>`
        : (chartName || '');



      rows += `<tr>
        <td>${chartId || ''}</td>
        <td>${nameCellHtml}</td>
        <td style="text-align:center;">${count}</td>
      </tr>`;
    }

    return `
      <table>
        <colgroup>
          <col class="col-id">
          <col class="col-name">
          <col class="col-cnt">
        </colgroup>
        <thead>
          <tr>
            <th>CHART_ID</th>
            <th>CHART_NAME</th>
            <th>Alarm 次數</th>
          </tr>
        </thead>
        <tbody>
          ${rows}
        </tbody>
      </table>
    `;
  }

      function bindEntityClick(){
    // 點擊上方表格的 Entity，跳出該 Entity 本週 Chart Alarm Detail
    function onClickEntityCell(e){
      const td = e.target.closest('td.entity-cell');
      if(!td) return;
      const tr = td.closest('tr[data-entity]');
      const tbl = td.closest('table');
      if(!tr || !tbl) return;

      const entity = tr.getAttribute('data-entity');
      const isAdder = tbl.id === 'tblAdder';

      const pickedInput = document.getElementById('pickDate');
      const picked = pickedInput && pickedInput.value
        ? new Date(pickedInput.value + 'T00:00:00')
        : new Date();
      const start = startTuesdayFor(picked);

            const chartMap = getChartAlarmDetail(start, entity, isAdder) || {};
      const puMap = getChartProcessUnitDetail(start, entity, isAdder) || {};
      const title = `${isAdder ? 'ADDER' : 'NON-ADDER'} - ${entity} - Alarm Detail (W${getWeekNumber(picked)})`;
      const html = buildChartDetailHtml(chartMap, isAdder, puMap);

      openChartModal(title, html);
    }

    // 事件委派：兩張表都綁
    ['tblAdder','tblNonAdder'].forEach(id=>{
      const t = document.getElementById(id);
      if(!t) return;
      t.removeEventListener('click', onClickEntityCell);
      t.addEventListener('click', onClickEntityCell);
    });
  }



    // ========== 下方 Chart Detail 欄位顯示控制 ==========

    const CHART_DETAIL_COLS = [
        'entity','chart_id','chart_name','alarm_cnt','wafer_count','alarm_dates','port','preview','pre','adder_map','measure_pu'

  ];

  function getDefaultChartDetailColState(){
    const s = {};
    CHART_DETAIL_COLS.forEach(k => s[k] = true);
    // NON-ADDER 預設移除 PRE/ADDER MAP/MeasurePU
    s.pre = false;
    s.adder_map = false;
    s.measure_pu = false;
    return s;
  }

  function loadChartDetailColState(){
    try{
      const raw = localStorage.getItem('tf2_chart_detail_cols_v1');
      if(!raw) return null;
      const obj = JSON.parse(raw);
      if(!obj || typeof obj !== 'object') return null;
      return obj;
    }catch(e){
      return null;
    }
  }

  function saveChartDetailColState(state){
    try{ localStorage.setItem('tf2_chart_detail_cols_v1', JSON.stringify(state)); }catch(e){}
  }

  function getChartDetailColState(isAdder){
    const state = loadChartDetailColState() || {};
    // adder/non-adder 分開存
    const key = isAdder ? 'adder' : 'nonadder';
    if(state[key] && typeof state[key] === 'object') return state[key];

    const def = getDefaultChartDetailColState();
    // ADDER 預設全開；NON-ADDER 預設關閉 3 欄
    if(isAdder){
      CHART_DETAIL_COLS.forEach(k => def[k] = true);
    }
    return def;
  }

  function setChartDetailColState(isAdder, colKey, visible){
    const state = loadChartDetailColState() || {};
    const key = isAdder ? 'adder' : 'nonadder';
    state[key] = state[key] && typeof state[key] === 'object' ? state[key] : getChartDetailColState(isAdder);
    state[key][colKey] = !!visible;
    saveChartDetailColState(state);
  }

  function applyChartDetailColVisibility(){
    const adderCols = getChartDetailColState(true);
    const nonAdderCols = getChartDetailColState(false);

    document.querySelectorAll('table.chart-detail').forEach(tbl=>{
      const type = (tbl.getAttribute('data-detail-type') || '').toUpperCase();
      const cols = type === 'ADDER' ? adderCols : nonAdderCols;

      CHART_DETAIL_COLS.forEach(colKey=>{
        const show = cols[colKey] !== false;
        tbl.querySelectorAll(`[data-col="${colKey}"]`).forEach(el=>{
          el.style.display = show ? '' : 'none';
        });
      });

      // 修正 header title colSpan
      const visibleCount = CHART_DETAIL_COLS.reduce((n,k)=> n + ((cols[k] !== false) ? 1 : 0), 0);
      const titleTh = tbl.querySelector('thead tr:first-child th');
      if(titleTh) titleTh.colSpan = Math.max(1, visibleCount);
    });
  }

  function syncChartColToggleUi(){
    const box = document.getElementById('chartColToggle');
    if(!box) return;

    // UI 以「NON-ADDER」為主要（因為需求 2），但仍可切換控制兩張表：
    // 這裡做法：同一組勾選同時套用到 ADDER / NON-ADDER，
    // 並另外強制 NON-ADDER 的三欄永遠關閉。

    const storedAdder = getChartDetailColState(true);
    const storedNonAdder = getChartDetailColState(false);

    box.querySelectorAll('input[type="checkbox"][data-col]').forEach(cb=>{
      const colKey = cb.getAttribute('data-col');
      if(colKey === 'auto_reload') return;

      // 勾選狀態：以 ADDER 為主顯示（避免 NON-ADDER 三欄永遠 false 造成 UI 無法勾）
      cb.checked = storedAdder[colKey] !== false;

      // NON-ADDER 三欄固定移除：UI disabled
      if(['pre','adder_map','measure_pu'].includes(colKey)){
        cb.checked = false;
        cb.disabled = true;
        cb.title = 'NON-ADDER 已固定移除';
      }else{
        cb.disabled = false;
        cb.title = '';
      }
    });
  }

  function bindChartColToggle(){
    const box = document.getElementById('chartColToggle');
    if(!box) return;

    syncChartColToggleUi();

    box.addEventListener('change', ()=>{
      const autoReload = box.querySelector('input[data-col="auto_reload"]');
      const doRefresh = !autoReload || autoReload.checked;

      box.querySelectorAll('input[type="checkbox"][data-col]').forEach(cb=>{
        const colKey = cb.getAttribute('data-col');
        if(!colKey || colKey === 'auto_reload') return;

        // NON-ADDER 固定移除的三欄
        if(['pre','adder_map','measure_pu'].includes(colKey)){
          setChartDetailColState(false, colKey, false);
          // ADDER 也可以由使用者控制，但 UI 已 disabled，所以這裡不動
          return;
        }

        // 同一組勾選同時控制 ADDER / NON-ADDER（比較符合「針對下方表格」的直覺）
        setChartDetailColState(true, colKey, cb.checked);
        setChartDetailColState(false, colKey, cb.checked);
      });

      if(doRefresh){
        applyChartDetailColVisibility();
      }
    });
  }


    function bindReload(){
    const btn = document.getElementById('reloadBtn');
    if(!btn) return;
    btn.addEventListener('click', async ()=>{
      const pickedInput = document.getElementById('pickDate');
      const picked = pickedInput && pickedInput.value
        ? new Date(pickedInput.value + 'T00:00:00')
        : new Date();
      try{
                await loadFromDb(picked);
        refreshTables(picked);
        renderTestCalendar(picked);
        loadPorts(picked);
      }catch(e){}
    });
  }

  (function init(){
    const input = document.getElementById('pickDate');
    const weekHint = document.getElementById('weekHint');

        function updateWeekHint(date){
      const weekNum = getWeekNumber(date);
      weekHint.textContent = `W${weekNum}`;
    }

    function changePickedWeek(offset){
      if(!input.value) return;
      const picked = new Date(input.value + 'T00:00:00');
      picked.setDate(picked.getDate() + (offset * 7));
      input.value = toISODateLocal(picked);
      input.dispatchEvent(new Event('change'));
    }

    document.getElementById('prevWeekBtn').addEventListener('click',()=>changePickedWeek(-1));
    document.getElementById('nextWeekBtn').addEventListener('click',()=>changePickedWeek(1));

    const today = new Date();
    input.value = toISODateLocal(today);
    setHeadersByPickedDate(today);
    updateWeekHint(today);

    bindModalEvents();
    bindWaferCountClick();
    bindEntityClick();
    bindReload();
    bindChartColToggle();
        initTestMachineFilters();
        initCalendarFilters();
    renderTestCalendar(today);
    renderTestMachineTable(today);
    document.querySelectorAll('.page-tab').forEach(tab=>tab.addEventListener('click',()=>{document.querySelectorAll('.page-tab').forEach(x=>x.classList.remove('active'));document.querySelectorAll('.page-panel').forEach(x=>x.classList.remove('active'));tab.classList.add('active');document.getElementById(tab.dataset.page).classList.add('active');}));

        withTimeout(loadFromDb(today), 60000, 'loadFromDb').then(()=>{

      refreshTables(today);
      renderTestCalendar(today);
      loadPorts(today);
    }).catch((e)=>{
      console.error(e);
      setStatus('', '');
      showError('讀取資料逾時或失敗：\n' + (e && e.message ? e.message : String(e)));
    });

    input.addEventListener('change', async () => {
      if(!input.value) return;
      const picked = new Date(input.value + "T00:00:00");
      setHeadersByPickedDate(picked);
            updateWeekHint(picked);
      renderTestMachineTable(picked);
      renderTestCalendar(picked);
      try{

                await loadFromDb(picked);
        refreshTables(picked);
        renderTestCalendar(picked);
        loadPorts(picked);
      }catch(e){}
    });
  })();
  // ===== down chart 作業區 + iAUTO（移植自 TF2/NPW_Alarm.aspx；排程 SCHEDULE 與規則 IAUTO_BUILTIN 是 ULKCVD 的）=====
  (function(){
        const PAGE='';   // 所有 ?op= 都打同一頁（檔名有空白，直接用相對查詢字串）
        function fmtYMDDash(d){const y=d.getFullYear(),m=String(d.getMonth()+1).padStart(2,'0'),dd=String(d.getDate()).padStart(2,'0');return `${y}-${m}-${dd}`;}
        function startTuesdayFor(sel){const d=new Date(sel.getFullYear(),sel.getMonth(),sel.getDate());const diff=((d.getDay()-2)+7)%7;d.setDate(d.getDate()-diff);return d;}
                const ITEM_ORDER=['D1100HINT_PA','UVPA_PA','DAILY_HET3-PA','DAILY_HET3_PA','PHMLDR200_PA','TEOS0.5K_PA','ULDR0.5KV2_PA','1800PURGR_PA','900PURG_PA','2000PURG_PA','XFER_PA'];
        function itemRank(t){const i=ITEM_ORDER.indexOf(t);return i<0?ITEM_ORDER.length-0.5:i;}
        const SCHEDULE=[
            { title:'ULK_DEP (D1100HINT_PA)', rows:[
                { name:'ULKCVD-B01', shift:'日', ev:[ {items:'D1100HINT_PA',every:2,from:'2026-12-16'}, {items:'XFER_PA',every:7,from:'2026-12-14'} ] },
                { name:'ULKCVD-B02', shift:'夜', ev:[ {items:'D1100HINT_PA',every:2,from:'2026-12-16'}, {items:'XFER_PA',every:7,from:'2026-12-15'} ] },
                { name:'ULKCVD-B03', shift:'日', ev:[ {items:'D1100HINT_PA',every:2,from:'2026-12-16'}, {items:'XFER_PA',every:7,from:'2026-12-14'} ] },
                { name:'ULKCVD-B04', shift:'夜', ev:[ {items:'D1100HINT_PA',every:2,from:'2026-12-16'}, {items:'XFER_PA',every:7,from:'2026-12-14'} ] },
                { name:'ULKCVD-B05', shift:'日', ev:[ {items:'D1100HINT_PA',every:2,from:'2026-12-17'}, {items:'XFER_PA',every:7,from:'2026-12-16'} ] },
                { name:'ULKCVD-B06', shift:'夜', ev:[ {items:'D1100HINT_PA',every:2,from:'2026-12-17'}, {items:'XFER_PA',every:7,from:'2026-12-17'} ] },
                { name:'ULKCVD-B07', shift:'日', ev:[ {items:'D1100HINT_PA',every:2,from:'2026-12-17'}, {items:'XFER_PA',every:7,from:'2026-12-17'} ] },
                { name:'ULKCVD-B08', shift:'日', ev:[ {items:'D1100HINT_PA',every:2,from:'2026-12-17'}, {items:'XFER_PA',every:7,from:'2026-12-16'} ] },
                { name:'ULKCVD-B09', shift:'夜', ev:[ {items:'D1100HINT_PA',every:2,from:'2026-12-17'}, {items:'XFER_PA',every:7,from:'2026-12-15'} ] },
                { name:'ULKCVD-B10', shift:'夜', ev:[ {items:'D1100HINT_PA',every:2,from:'2026-12-17'}, {items:'XFER_PA',every:7,from:'2026-12-15'} ] },
                { name:'ULKCVD-B11', shift:'日', ev:[ {items:'D1100HINT_PA',every:2,from:'2026-12-17'}, {items:'XFER_PA',every:7,from:'2026-12-16'} ] },
                { name:'ULKCVD-B12', shift:'夜', ev:[ {items:'D1100HINT_PA',every:2,from:'2026-12-17'}, {items:'XFER_PA',every:7,from:'2026-12-15'} ] },
                { name:'ULKCVD-B13', shift:'日', ev:[ {items:'D1100HINT_PA',every:2,from:'2026-12-17'}, {items:'XFER_PA',every:7,from:'2026-12-16'} ] }
            ]},
            { title:'ULK_CUR (UVPA_PA)', rows:[
                { name:'ULKCVD-B31', shift:'夜', ev:[ {items:'UVPA_PA',every:3,from:'2026-12-16'}, {items:'XFER_PA',every:7,from:'2026-12-15'} ] },
                { name:'ULKCVD-B32', shift:'夜', ev:[ {items:'UVPA_PA',every:3,from:'2026-12-14'}, {items:'XFER_PA',every:7,from:'2026-12-17'} ] },
                { name:'ULKCVD-B33', shift:'日', ev:[ {items:'UVPA_PA',every:3,from:'2026-12-15'}, {items:'XFER_PA',every:7,from:'2026-12-16'} ] },
                { name:'ULKCVD-B35', shift:'日', ev:[ {items:'UVPA_PA',every:3,from:'2026-12-14'}, {items:'XFER_PA',every:7,from:'2026-12-17'} ] },
                { name:'ULKCVD-B36', shift:'夜', ev:[ {items:'UVPA_PA',every:3,from:'2026-12-14'}, {items:'XFER_PA',every:7,from:'2026-12-16'} ] },
                { name:'ULKCVD-B37', shift:'日', ev:[ {items:'UVPA_PA',every:3,from:'2026-12-15'}, {items:'XFER_PA',every:7,from:'2026-12-16'} ] },
                { name:'ULKCVD-B38', shift:'夜', ev:[ {items:'UVPA_PA',every:3,from:'2026-12-14'}, {items:'XFER_PA',every:7,from:'2026-12-16'} ] }
            ]},
            // BLOKCVD / TEOSPE（2026-12-21 依 BLOKCVD需求公版.txt、TEOSPE需求公版.txt）
            { title:'BLOK-GT (DAILY_HET3-PA)', rows:[
                { name:'BLOKCVD-B01', shift:'日', ev:[ {items:'DAILY_HET3-PA',every:2,from:'2026-12-16'}, {items:'XFER_PA',every:2,from:'2026-12-16'} ] },
                { name:'BLOKCVD-B02', shift:'夜', ev:[ {items:'DAILY_HET3-PA',every:2,from:'2026-12-17'}, {items:'XFER_PA',every:2,from:'2026-12-17'} ] },
                { name:'BLOKCVD-B03', shift:'日', ev:[ {items:'DAILY_HET3-PA',every:2,from:'2026-12-17'}, {items:'XFER_PA',every:2,from:'2026-12-17'} ] },
                { name:'BLOKCVD-B04', shift:'夜', ev:[ {items:'DAILY_HET3-PA',every:2,from:'2026-12-17'}, {items:'XFER_PA',every:2,from:'2026-12-17'} ] },
                { name:'BLOKCVD-B05', shift:'日', ev:[ {items:'DAILY_HET3-PA',every:2,from:'2026-12-17'}, {items:'XFER_PA',every:2,from:'2026-12-17'} ] }
            ]},
            { title:'BLOK-SE (DAILY_HET3_PA)', rows:[
                { name:'BLOKCVD-B06', shift:'夜', ev:[ {items:'DAILY_HET3_PA',every:2,from:'2026-12-16'}, {items:'XFER_PA',every:2,from:'2026-12-16'} ] }
            ]},
            { title:'TEOS_AL (PHMLDR200_PA / TEOS0.5K_PA)', rows:[
                { name:'TEOSPE-B01', shift:'日', ev:[ {items:'PHMLDR200_PA',every:2,from:'2026-12-11'}, {items:'TEOS0.5K_PA',every:2,from:'2026-12-11'}, {items:'XFER_PA',every:2,from:'2026-12-11'} ] },
                { name:'TEOSPE-B03', shift:'夜', ev:[ {items:'PHMLDR200_PA',every:2,from:'2026-12-11'}, {items:'TEOS0.5K_PA',every:2,from:'2026-12-11'}, {items:'XFER_PA',every:2,from:'2026-12-11'} ] },
                { name:'TEOSPE-B08', shift:'日', ev:[ {items:'PHMLDR200_PA',every:2,from:'2026-12-12'}, {items:'TEOS0.5K_PA',every:2,from:'2026-12-12'}, {items:'XFER_PA',every:2,from:'2026-12-12'} ] },
                { name:'TEOSPE-B12', shift:'夜', ev:[ {items:'PHMLDR200_PA',every:2,from:'2026-12-11'}, {items:'TEOS0.5K_PA',every:2,from:'2026-12-11'}, {items:'XFER_PA',every:2,from:'2026-12-11'} ] }
            ]},
            { title:'TEOS_CU (TEOS0.5K_PA / ULDR0.5KV2_PA)', rows:[
                { name:'TEOSPE-B02', shift:'夜', ev:[ {items:'TEOS0.5K_PA',every:2,from:'2026-12-11'}, {items:'ULDR0.5KV2_PA',every:4,from:'2026-12-11'}, {items:'XFER_PA',every:2,from:'2026-12-14'} ] },
                { name:'TEOSPE-B04', shift:'日', ev:[ {items:'TEOS0.5K_PA',every:2,from:'2026-12-11'}, {items:'ULDR0.5KV2_PA',every:4,from:'2026-12-11'}, {items:'XFER_PA',every:2,from:'2026-12-15'} ] },
                { name:'TEOSPE-B05', shift:'夜', ev:[ {items:'TEOS0.5K_PA',every:2,from:'2026-12-12'}, {items:'ULDR0.5KV2_PA',every:4,from:'2026-12-14'}, {items:'XFER_PA',every:2,from:'2026-12-14'} ] },
                { name:'TEOSPE-B06', shift:'日', ev:[ {items:'TEOS0.5K_PA',every:2,from:'2026-12-11'}, {items:'ULDR0.5KV2_PA',every:4,from:'2026-12-13'}, {items:'XFER_PA',every:2,from:'2026-12-15'} ] },
                { name:'TEOSPE-B07', shift:'夜', ev:[ {items:'TEOS0.5K_PA',every:2,from:'2026-12-12'}, {items:'ULDR0.5KV2_PA',every:4,from:'2026-12-12'}, {items:'XFER_PA',every:2,from:'2026-12-15'} ] },
                { name:'TEOSPE-B09', shift:'日', ev:[ {items:'TEOS0.5K_PA',every:2,from:'2026-12-12'}, {items:'XFER_PA',every:2,from:'2026-12-14'} ] },
                { name:'TEOSPE-B10', shift:'夜', ev:[ {items:'XFER_PA',every:2,from:'2026-12-14'} ] },
                { name:'TEOSPE-B11', shift:'日', ev:[ {items:'TEOS0.5K_PA',every:2,from:'2026-12-12'}, {items:'ULDR0.5KV2_PA',every:4,from:'2026-12-14'}, {items:'XFER_PA',every:2,from:'2026-12-14'} ] }
            ]},
            // APF（2026-12-21 依 APF需求公版.txt）：同一台機台在前段 / 中段 / XFER 各一列
            { title:'APF-前段 (1800PURGR_PA / 900PURG_PA)', rows:[
                { name:'APF-B01', shift:'日', ev:[ {items:'1800PURGR_PA',every:7,from:'2026-12-11'}, {items:'900PURG_PA',every:3,from:'2026-12-11'} ] },
                { name:'APF-B02', shift:'夜', ev:[ {items:'1800PURGR_PA',every:7,from:'2026-12-15'}, {items:'900PURG_PA',every:3,from:'2026-12-15'} ] }
            ]},
            { title:'APF-中段 (2000PURG_PA)', rows:[
                { name:'APF-B01', shift:'日', ev:[ {items:'2000PURG_PA',every:3,from:'2026-12-11'} ] },
                { name:'APF-B03', shift:'日', ev:[ {items:'2000PURG_PA',every:3,from:'2026-12-13'} ] }
            ]},
            { title:'APF-XFERX5 (XFER_PA)', rows:[
                { name:'APF-B01', shift:'日', ev:[ {items:'XFER_PA',every:3,from:'2026-12-11'} ] },
                { name:'APF-B02', shift:'夜', ev:[ {items:'XFER_PA',every:3,from:'2026-12-12'} ] },
                { name:'APF-B03', shift:'夜', ev:[ {items:'XFER_PA',every:3,from:'2026-12-13'} ] }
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
            defaults:{AREA:'TF2',PURPOSE:'ULKCVD例測前通知EQ clean，後接Daily PA，若 job 失效請通知設備重備控片',NC_TYPE_EXTEND:'一次性延遲測機',NC_TYPE_ADHOC:'一次性測機',ADHOC_TYPE:'UD_MONITOR',
                LIFE_START_OFFSET_DAY:-1,LIFE_END_OFFSET_DAY:1,LIFE_START_OFFSET_NIGHT:-1,LIFE_END_OFFSET_NIGHT:1,               // 延測 Life Time：排程日-1 ~ 排程日+1
                ADHOC_LIFE_START_OFFSET_DAY:-1,ADHOC_LIFE_END_OFFSET_DAY:0,ADHOC_LIFE_START_OFFSET_NIGHT:-1,ADHOC_LIFE_END_OFFSET_NIGHT:0,   // 加測 Life Time：排程日-1 ~ 排程日
                ADHOC_RETRY_LIFE_START_OFFSET_DAY:0,ADHOC_RETRY_LIFE_END_OFFSET_DAY:1,
                CHAMBERS:'A,B',
                COMMENT:'daily前通知EQ clean，後接Daily PA，若 job 失效請通知設備重備控片',SAME_AS_NEXTRUN:'Y',
                MONITOR_GRACE_PERIOD:'120',
                NEW_MONITOR_SUFFIX:'{MMDD}',
                NEW_MONITOR_SUFFIX_NOCH:'{MMDD}'},
            // ULKCVD（2026-12-18 依需求公版）：
            //   D1100HINT_PA = ULKCVD-B01_DAILY_DM_PA、UVPA_PA = ULKCVD-B31_DAILY_UVPA-PA：一個測項包全部 chamber，名稱裡沒有 chamber 字母。
            //   {ALL} = 這種測項的記號（展開時拿掉）：延測整個測項一起延；加測只勾部分 chamber 時，背景工具在第二頁把其他 chamber 的列 DEL 掉（和 NISACVD 的 DAILY_AB_PA 相同）
            //   XFER_PA = ULKCVD-B01_WEEKLY_XFERX5-PA-PORTn：每個 load port 一個測項，加測依 EQ 機況挑非 DOWN 的 port
            typeItems:{
                'ULKCVD|D1100HINT_PA':{MONITOR_NAME:'%_DAILY_DM_PA{ALL}',CHAMBERS:'A,B',GROUPS:'AB',CHILD_EQPID:'-'},
                'ULKCVD|UVPA_PA':{MONITOR_NAME:'%_DAILY_UVPA-PA{ALL}',CHAMBERS:'A,B,C',GROUPS:'ABC',CHILD_EQPID:'-'},
                'ULKCVD|XFER_PA':{MONITOR_NAME:'%_WEEKLY_XFERX5-PA-PORT%'},
                // BLOKCVD（2026-12-21）：DAILY_HET3 一個測項包 A/B/C（{ALL}）；XFER_PA 每個 port 一個測項，B03~B05 只有單一測項（見 machineItems）
                'BLOKCVD|DAILY_HET3-PA':{MONITOR_NAME:'%_DAILY_HET3-DM-PA{ALL}',CHAMBERS:'A,B,C',GROUPS:'ABC',CHILD_EQPID:'-'},
                'BLOKCVD|DAILY_HET3_PA':{MONITOR_NAME:'%_DAILY_HET3_PA{ALL}',CHAMBERS:'A,B,C',GROUPS:'ABC',CHILD_EQPID:'-'},
                'BLOKCVD|XFER_PA':{MONITOR_NAME:'%_XFER_PA-PORT%'},
                // TEOSPE（2026-12-21）：測項都是一個包 A/B/C（{ALL}）；ULDR 一個測項有 PARTICLE + THICKNESS（延測移除 PARTICLE、加測刪除 THICKNESS）；
                //   XFER_PA：CU 機台 …_XFER_PA-PORTn，AL 機台（B01/B03/B08/B12）…_DAILY_XFER_PORTn（見 machineItems）
                'TEOSPE|PHMLDR200_PA':{MONITOR_NAME:'%_ABC_D_PATX_PHMLDR{ALL}',CHAMBERS:'A,B,C',GROUPS:'ABC',CHILD_EQPID:'-'},
                'TEOSPE|TEOS0.5K_PA':{MONITOR_NAME:'%_ABC_D_PA_USG{ALL}',CHAMBERS:'A,B,C',GROUPS:'ABC',CHILD_EQPID:'-'},
                'TEOSPE|ULDR0.5KV2_PA':{MONITOR_NAME:'%_ABC_D_PATX_ULDR-V2{ALL}',CHAMBERS:'A,B,C',GROUPS:'ABC',CHILD_EQPID:'-',EXTEND_REMOVE_ITEMS:'PARTICLE',ADHOC_DEL_ITEMS:'THICKNESS'},
                'TEOSPE|XFER_PA':{MONITOR_NAME:'%_XFER_PA-PORT%'},
                // APF（2026-12-21）：每個 chamber 一個測項（名稱結尾 _A / _B / _C），各機台有的 chamber 不同（見 machineItems）；XFER_PA 是單一測項，不分 port
                'APF|1800PURGR_PA':{MONITOR_NAME:'%_Daily_1800PURGR_PA_{CH}',CHAMBERS:'A,B,C'},
                'APF|900PURG_PA':{MONITOR_NAME:'%_DAILY_PA_{CH}',CHAMBERS:'A,B,C'},
                'APF|2000PURG_PA':{MONITOR_NAME:'%_DAILY_PA_{CH}',CHAMBERS:'A,B,C'},
                'APF|XFER_PA':{MONITOR_NAME:'%_DAILY_PA_XFER'}
            },
            // 各 EQPTYPE 自己的 PURPOSE（沒列的用 defaults）
            types:{
                'APF':{PURPOSE:'APF例測前通知EQ clean，後接Daily PA，若 job 失效請通知設備重備控片'},
                'BLOKCVD':{PURPOSE:'BLOKCVD例測前通知EQ clean，後接Daily PA，若 job 失效請通知設備重備控片'},
                'TEOSPE':{PURPOSE:'TEOSPE例測前通知EQ clean，後接Daily PA，若 job 失效請通知設備重備控片'}
            },
            machineItems:{
                'APF-B01|1800PURGR_PA':{CHAMBERS:'A,C'},
                'APF-B01|900PURG_PA':{MONITOR_NAME:'%_DAILY-R_PA_{CH}',CHAMBERS:'A,C'},
                'APF-B01|2000PURG_PA':{CHAMBERS:'B'},
                'BLOKCVD-B03|XFER_PA':{MONITOR_NAME:'%_XFER_PA'},
                'BLOKCVD-B04|XFER_PA':{MONITOR_NAME:'%_XFER_PA'},
                'BLOKCVD-B05|XFER_PA':{MONITOR_NAME:'%_XFER_PA'},
                'TEOSPE-B01|PHMLDR200_PA':{MONITOR_NAME:'%_DAILY_PHMLDR{ALL}'},
                'TEOSPE-B01|XFER_PA':{MONITOR_NAME:'%_DAILY_XFER_PORT%'},
                'TEOSPE-B03|XFER_PA':{MONITOR_NAME:'%_DAILY_XFER_PORT%'},
                'TEOSPE-B08|XFER_PA':{MONITOR_NAME:'%_DAILY_XFER_PORT%'},
                'TEOSPE-B12|XFER_PA':{MONITOR_NAME:'%_DAILY_XFER_PORT%'}
            }
        };
        // 規則展開。{CH} = 單一 chamber（A/B/C 各一條）；{GRP} = 腔體組合（GROUPS 例如 'AB,C'：A、B 包在 DAILY_AB_PA，C 在 DAILY_C_PA）
        // 回傳陣列，每項 = 一條規則（延測）或一張 NC（加測）：{name, ch, keep, sel}
        //   name = 規則 / 全名（machine 有給時開頭的 % 換成機台）；ch = chamber 或組合；sel = 勾到的字母；
        //   keep = 組合裡只勾部分 chamber 時要留下的字母（工具在第二頁 NPW MONITOR ITEM INFO 把其他 chamber 的列 DEL 掉），空 = 全留
        function iautoPlan(rule,chs,groups,machine){
            rule=String(rule||'');chs=chs||[];
            const all=rule.indexOf('{ALL}')>=0;if(all)rule=rule.split('{ALL}').join('{GRP}');   // {ALL}：名稱裡沒有 chamber 字母的組合測項
            const full=t=>machine?t.replace(/^%/,machine):t;
            if(rule.indexOf('{GRP}')>=0){
                const out=[];(groups||[]).forEach(gp=>{
                    // 勾的可以是單一 chamber（A）或整個組合（AB，延測用）；整個組合 = 全留
                    const letters=[];chs.forEach(c=>{if(c===gp){gp.split('').forEach(l=>{if(letters.indexOf(l)<0)letters.push(l);});}else if(c.length===1&&gp.indexOf(c)>=0&&letters.indexOf(c)<0)letters.push(c);});
                    if(!letters.length)return;const sel=gp.split('').filter(l=>letters.indexOf(l)>=0).join('');
                    out.push({name:full(rule.split('{GRP}').join(all?'':gp)),ch:gp,keep:(sel===gp)?'':sel,sel});});
                return out;
            }
            if(rule.indexOf('{CH}')>=0)return chs.map(c=>({name:full(rule.split('{CH}').join(c)),ch:c,keep:'',sel:c}));
            return [{name:full(rule),ch:'',keep:'',sel:''}];
        }
        const iautoHasCh=rule=>/\{CH\}|\{GRP\}|\{ALL\}/.test(String(rule||''));
        const iautoGroups=g=>String(g('GROUPS')||'').split(',').map(x=>x.trim()).filter(Boolean);
        // NEW MONITOR NAME 尾巴規則展開：{CH} = chamber、{MMDD} / {DD} = 排程日期（yyyy-MM-dd）
        function iautoSfx(rule,ch,date){const d=String(date||'');const mmdd=d.length>=10?(d.slice(5,7)+d.slice(8,10)):'',dd=d.length>=10?d.slice(8,10):'';
            return String(rule||'').split('{CH}').join(ch||'').split('{MMDD}').join(mmdd).split('{DD}').join(dd);}
        const IAUTO_EXAMPLE={
            defaults:{AREA:'TF2',EQPTYPE:'',PURPOSE:'ULKCVD例測前通知EQ clean，後接Daily PA，若 job 失效請通知設備重備控片',ISBYEQP:'N',ADHOC_TYPE:'UD_MONITOR',OPERATION_MODE:'',COMMENT:'daily前通知EQ clean，後接Daily PA，若 job 失效請通知設備重備控片',SCH_STARTTIME:'',
                CHILD_EQPID:'',CHECK_EQP_STATUS:'',MONITOR_GRACE_PERIOD:'120',SCH_MODIFY:'',SCH_TYPE:'',SCH_INTERVAL:'',SCH_SUBITEM:'',SAME_AS_NEXTRUN:'Y',NEW_MONITOR_NAME:'',
                NC_TYPE_EXTEND:'一次性延遲測機',NC_TYPE_ADHOC:'一次性測機',
                LIFE_START_OFFSET_DAY:-1,LIFE_END_OFFSET_DAY:1,LIFE_START_OFFSET_NIGHT:-1,LIFE_END_OFFSET_NIGHT:1,
                ADHOC_LIFE_START_OFFSET_DAY:-1,ADHOC_LIFE_END_OFFSET_DAY:0,ADHOC_LIFE_START_OFFSET_NIGHT:-1,ADHOC_LIFE_END_OFFSET_NIGHT:0,CHAMBERS:'A,B',
                NEW_MONITOR_SUFFIX:'{MMDD}',NEW_MONITOR_SUFFIX_NOCH:'{MMDD}'},
            machines:{'ULKCVD-B01':{AREA:'',EQPTYPE:'ULKCVD',EQPID:'ULKCVD-B01',SUBEQPID:''}},
            items:{'XFER_PA':{MONITOR_NAME:''}},
            typeItems:{
                'ULKCVD|D1100HINT_PA':{MONITOR_NAME:'%_DAILY_DM_PA{ALL}',CHAMBERS:'A,B',GROUPS:'AB',CHILD_EQPID:'-'},
                'ULKCVD|UVPA_PA':{MONITOR_NAME:'%_DAILY_UVPA-PA{ALL}',CHAMBERS:'A,B,C',GROUPS:'ABC',CHILD_EQPID:'-'},
                'ULKCVD|XFER_PA':{MONITOR_NAME:'%_WEEKLY_XFERX5-PA-PORT%'},
                // BLOKCVD（2026-12-21）：DAILY_HET3 一個測項包 A/B/C（{ALL}）；XFER_PA 每個 port 一個測項，B03~B05 只有單一測項（見 machineItems）
                'BLOKCVD|DAILY_HET3-PA':{MONITOR_NAME:'%_DAILY_HET3-DM-PA{ALL}',CHAMBERS:'A,B,C',GROUPS:'ABC',CHILD_EQPID:'-'},
                'BLOKCVD|DAILY_HET3_PA':{MONITOR_NAME:'%_DAILY_HET3_PA{ALL}',CHAMBERS:'A,B,C',GROUPS:'ABC',CHILD_EQPID:'-'},
                'BLOKCVD|XFER_PA':{MONITOR_NAME:'%_XFER_PA-PORT%'},
                // TEOSPE（2026-12-21）：測項都是一個包 A/B/C（{ALL}）；ULDR 一個測項有 PARTICLE + THICKNESS（延測移除 PARTICLE、加測刪除 THICKNESS）；
                //   XFER_PA：CU 機台 …_XFER_PA-PORTn，AL 機台（B01/B03/B08/B12）…_DAILY_XFER_PORTn（見 machineItems）
                'TEOSPE|PHMLDR200_PA':{MONITOR_NAME:'%_ABC_D_PATX_PHMLDR{ALL}',CHAMBERS:'A,B,C',GROUPS:'ABC',CHILD_EQPID:'-'},
                'TEOSPE|TEOS0.5K_PA':{MONITOR_NAME:'%_ABC_D_PA_USG{ALL}',CHAMBERS:'A,B,C',GROUPS:'ABC',CHILD_EQPID:'-'},
                'TEOSPE|ULDR0.5KV2_PA':{MONITOR_NAME:'%_ABC_D_PATX_ULDR-V2{ALL}',CHAMBERS:'A,B,C',GROUPS:'ABC',CHILD_EQPID:'-',EXTEND_REMOVE_ITEMS:'PARTICLE',ADHOC_DEL_ITEMS:'THICKNESS'},
                'TEOSPE|XFER_PA':{MONITOR_NAME:'%_XFER_PA-PORT%'},
                // APF（2026-12-21）：每個 chamber 一個測項（名稱結尾 _A / _B / _C），各機台有的 chamber 不同（見 machineItems）；XFER_PA 是單一測項，不分 port
                'APF|1800PURGR_PA':{MONITOR_NAME:'%_Daily_1800PURGR_PA_{CH}',CHAMBERS:'A,B,C'},
                'APF|900PURG_PA':{MONITOR_NAME:'%_DAILY_PA_{CH}',CHAMBERS:'A,B,C'},
                'APF|2000PURG_PA':{MONITOR_NAME:'%_DAILY_PA_{CH}',CHAMBERS:'A,B,C'},
                'APF|XFER_PA':{MONITOR_NAME:'%_DAILY_PA_XFER'}
            },
            // 各 EQPTYPE 自己的 PURPOSE（沒列的用 defaults）
            types:{
                'APF':{PURPOSE:'APF例測前通知EQ clean，後接Daily PA，若 job 失效請通知設備重備控片'},
                'BLOKCVD':{PURPOSE:'BLOKCVD例測前通知EQ clean，後接Daily PA，若 job 失效請通知設備重備控片'},
                'TEOSPE':{PURPOSE:'TEOSPE例測前通知EQ clean，後接Daily PA，若 job 失效請通知設備重備控片'}
            },
            machineItems:{
                'APF-B01|1800PURGR_PA':{CHAMBERS:'A,C'},
                'APF-B01|900PURG_PA':{MONITOR_NAME:'%_DAILY-R_PA_{CH}',CHAMBERS:'A,C'},
                'APF-B01|2000PURG_PA':{CHAMBERS:'B'},
                'BLOKCVD-B03|XFER_PA':{MONITOR_NAME:'%_XFER_PA'},
                'BLOKCVD-B04|XFER_PA':{MONITOR_NAME:'%_XFER_PA'},
                'BLOKCVD-B05|XFER_PA':{MONITOR_NAME:'%_XFER_PA'},
                'TEOSPE-B01|PHMLDR200_PA':{MONITOR_NAME:'%_DAILY_PHMLDR{ALL}'},
                'TEOSPE-B01|XFER_PA':{MONITOR_NAME:'%_DAILY_XFER_PORT%'},
                'TEOSPE-B03|XFER_PA':{MONITOR_NAME:'%_DAILY_XFER_PORT%'},
                'TEOSPE-B08|XFER_PA':{MONITOR_NAME:'%_DAILY_XFER_PORT%'},
                'TEOSPE-B12|XFER_PA':{MONITOR_NAME:'%_DAILY_XFER_PORT%'}
            }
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
            const d=Object.assign({},b.defaults,m.defaults||{}),mach=pick('machines',machine),ty=pick('types',eqpType),it=pick('items',item),ti=pick('typeItems',eqpType+'|'+item),mi=pick('machineItems',machine+'|'+item);
            const has=(o,k)=>o[k]!=null&&o[k]!=='';
            // 機台相關的自動值：EQPTYPE = 機台名稱 - 前的字、EQPID = 機台
            const auto={EQPTYPE:eqpType,EQPID:machine};
            const g=k=>has(mi,k)?mi[k]:has(ti,k)?ti[k]:has(it,k)?it[k]:has(mach,k)?mach[k]:has(ty,k)?ty[k]:has(d,k)?d[k]:(auto[k]||'');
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
            if(!/[-_]PORT[%*\d]*$/i.test(String(g('MONITOR_NAME')||'')))return;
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
                    const exRule=hasCh?(iautoPlan(monRule,chs,groups,null).map(x=>x.name+(x.keep?('（只留 '+x.keep.split('').join('/')+'）'):'')).join(';')||'（沒有勾選 chamber）'):(monRule||'（未設定：只有一列時自動選）');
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
            // {GRP}（名稱裡有組合字母）延測只能延整列 → 顯示組合勾選；{ALL}（一個測項包全部 chamber）延測可以只勾部分 chamber：
            // ADD 後開細項頁把其他 chamber 的列 REMOVE 打勾再 CONFIRM（KEEP_CHAMBERS）。加測一律顯示單一 chamber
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
                    else{const rmv=String(g('EXTEND_REMOVE_ITEMS')||'');r.textContent='→ '+(iautoPlan(monRule,_iautoCtx.chambers,groups,null).map(x=>x.name+(x.keep?('（只留 '+x.keep.split('').join('/')+'：ADD 後開細項頁把其他 chamber 的列 REMOVE 再 CONFIRM）'):'')).join(';')||'（沒有勾選 chamber）')+(rmv?('（ADD 後開細項頁 REMOVE '+rmv+' 再 CONFIRM）'):'');}};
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
                if(hasCh){const ep=iautoPlan(act.MONITOR_NAME,chs,groups,null);
                    if(!ep.length)return {error:'勾選的 chamber 沒有對應的測項'};
                    act.MONITOR_NAME=ep.map(x=>x.name).join(';');
                    // {ALL} 測項只勾部分 chamber：背景工具 ADD 後開細項頁，把其他 chamber 的 MONITOR ITEM 列 REMOVE 打勾再 CONFIRM
                    if(ep.length===1&&ep[0].keep)act.KEEP_CHAMBERS=ep[0].keep;}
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
        // 作業區自己的週別選擇（和 Alarm 表的日期各自獨立）
        (function dcInit(){
            const dcDate=document.getElementById('dcDate'),dcWeek=document.getElementById('dcWeek');
            const md=d=>String(d.getMonth()+1).padStart(2,'0')+'/'+String(d.getDate()).padStart(2,'0');
            const show=d=>{dcDate.value=fmtYMDDash(d);const s=startTuesdayFor(d),e=new Date(s.getFullYear(),s.getMonth(),s.getDate()+6);dcWeek.textContent=md(s)+' ~ '+md(e);renderSchedule(d);};
            const cur=()=>dcDate.value?new Date(dcDate.value+'T00:00:00'):new Date();
            dcDate.addEventListener('change',()=>{if(dcDate.value)show(cur());});
            document.getElementById('dcPrev').addEventListener('click',()=>{const d=cur();d.setDate(d.getDate()-7);show(d);});
            document.getElementById('dcNext').addEventListener('click',()=>{const d=cur();d.setDate(d.getDate()+7);show(d);});
            const tab=document.querySelector('.page-tab[data-page="dcPage"]');
            if(tab)tab.addEventListener('click',()=>loadSchedChecksServer());   // 切過來時重抓別人最新的勾選
            show(new Date());
            loadSchedChecksServer();
            setInterval(()=>{const p=document.getElementById('dcPage');if(!document.hidden&&p&&p.classList.contains('active'))loadSchedChecksServer();},30000);
        })();
  })();
</script>
</body>
</html>
