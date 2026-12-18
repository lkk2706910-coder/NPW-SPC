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
  <div class="page-tabs"><button type="button" class="page-tab active" data-page="alarmPage">Alarm 表</button><button type="button" class="page-tab" data-page="testMachinePage">測機表</button><button type="button" class="page-tab" data-page="testCalendarPage">月曆整理</button></div>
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
</script>
</body>
</html>
