NPW iAUTO 背景工具（個人版）1.1
================================

作業區（down chart）勾選格子 → 網頁跳出確認視窗選「延測」或「加測備控片」→ 工作寫進共用佇列 →
**你自己電腦上的這個工具**在你已登入的 iAUTO User Interface(P58) 裡自動開 Full Auto → NPW Customization
延測 / 加測、填表、SUBMIT，截圖後把結果回報到網頁（格子上會出現「延測·完成」之類的徽章）。

架構與 eFDC 個人背景工具相同：每人一台電腦、各自並行；沒有共用的背景電腦。

```
網頁 NPW_Alarm.aspx  ──寫工作──►  <IautoQueueRoot>\users\<帳號雜湊>\pending\*.ticket + jobs\<id>.xml
                                          ▲
使用者電腦 NpwIautoWorker.ps1 ──讀取──────┘   → 操作 iAUTO → images\<id>.png、logs\<id>.txt、heartbeat.xml
```

檔案
----
| 檔案 | 用途 |
|---|---|
| `NpwIautoWorker.ps1` | 背景工具本體（PowerShell 5.1，UI Automation） |
| `Start-NpwWorker.cmd` | 雙擊啟動（自動帶 `-STA`） |
| `DryRun-NpwWorker.cmd` | 雙擊做 DryRun：只找控制項、不輸入不送出，處理一筆就結束 |
| `Inspect-IautoUi.ps1` / `.cmd` | 把 iAUTO 畫面所有控制項列成清單，用來填對應設定 |
| `Probe-IautoBackground.ps1` / `.cmd` | 背景輸入實驗：iAUTO 不在最前面時，哪些方式（UIA pattern / PostMessage 鍵盤 / PostMessage 滑鼠）還能填值、選列、開細項；結果在 `iauto_bg_probe.txt` |
| `iauto.config.xml` | 佇列路徑、使用者名稱、逾時 / 重試 / 保留天數、功能表路徑、各欄位控制項對應 |

第一次使用
----------
1. 在網頁作業區按「下載背景工具」拿 zip（只含需要的檔案：工具、啟動 / DryRun / Inspect 的 .cmd、設定檔、本說明），
   解壓到自己的電腦（例如 `C:\NPW\iauto_worker`）；或直接把整個 `iauto_worker` 資料夾複製過去。
2. 編輯 `iauto.config.xml`：
   - `queueRoot`：網站 `web.config` 的 `IautoQueueRoot`，填從你電腦看得到的 UNC 路徑（需有讀寫權限）。
   - `userName`：和網頁作業區「使用者」顯示的名字**完全相同**（網頁右上「更改」可看）。留空 = Windows 帳號。
3. 第一頁的控制項對應已依「延測」與「加測」畫面的 Inspect 結果填好（cmdNew / dpStart / txtPurpose …，兩頁相同）。
   iAUTO 改版後若找不到欄位，請在該畫面執行 `Inspect-IautoUi.cmd`，
   會產生 `iauto_ui_dump.txt`（加測請在第一頁和「ADD ACTION 之後的第二頁」各做一次）。對照裡面的 Name / AutomationId，把 `iauto.config.xml` 的 `<controls>` 填好
   （有 AutomationId 優先用 `by="automationId"`；沒有就用 `by="name"` 或 `by="labelNext"`）。加測畫面同樣做一次。
4. 設定檔 `stage` 決定做到哪一步：`firstPage` 只填第一頁並按 NEW；`noSubmit` 連 action 都加好（延測：Query → 選列 → ADD）但不按 SUBMIT，
   截圖回報讓你確認 Create NC Action 的列；`full` 才會 SUBMIT。目前預設 `noSubmit`，確認沒問題後改成 `full`。
5. 先用 DryRun 試跑一筆（只開畫面、找控制項、填表，不按 SUBMIT）：
   雙擊 `DryRun-NpwWorker.cmd`（等同 `powershell -STA -ExecutionPolicy Bypass -File NpwIautoWorker.ps1 -DryRun -Once`）。
   在網頁作業區勾一格送出「延測」，看工具的輸出與 `logs\<id>.txt`，哪個欄位找不到就回頭改設定。
6. 正式啟動：雙擊 `Start-NpwWorker.cmd`，視窗保持開著。網頁作業區上方會顯示「iAUTO 背景工具：在線」。

每次使用
--------
- 先開好並登入 iAUTO（工具不會幫你登入；`exePath` 有填時只會幫你啟動程式）。
- 雙擊 `Start-NpwWorker.cmd`。
- 設定檔 `inputMode` 維持 `foreground`：iAUTO 會被拉到最前面、工具真的移動滑鼠和打字，**執行中不能動滑鼠鍵盤**。
  `background`（視窗訊息 + UIA pattern）是實驗性的，實驗結果證明目前做不到完全背景（見下方「背景輸入實驗結論」），不要用。
- 一次處理一筆；排隊中的工作可在網頁徽章視窗「取消此工作」。

管理用（不在下載 zip 裡）
--------------------------
- `Merge-SchedChecks.cmd`：把 test 站的 `sched_checks.json`（作業區勾選）合併進正式站的檔；key 取聯集、同 key 留 `at` 較晚的，
  寫入前先備份成 `sched_checks.json.bak_時間`。正式站換新版頁面時跑一次，之後勾選都在正式站做。加 `-WhatIf` 只預覽不寫檔。

工作內容（網頁送出的欄位）
--------------------------
| | 延測 | 加測備控片 |
|---|---|---|
| 第一頁 | Start Date / End Date / NC Type（一次性延遲測機 / 時間性延遲測機）/ PURPOSE / AREA / EQPTYPE | Start Date / End Date / NC Type（一次性測機 / 多次性測機）/ PURPOSE / ADHOC TYPE / AREA / EQPTYPE / OPERATION MODE |
| NEW | 填完第一頁後按 NEW（`newButton` 可改） | 同左 |
| ADD ACTION | 下方 Query NPW Monitor 區：EQPID 填機台 → MONITOR NAME 填規則的共同關鍵字（例如 `_DAILY_NOSCRB_PA_`，設定檔 `fillMonitorName="keyword"`；結果少、找得快）→ QUERY → 在結果表格選 MONITOR NAME 相符的列（空白且只有一列時自動選）→ ADD → 等出現在 Create NC Action 表格 | 開第二頁：選 **ADD** → EQPID、CHILD EQPID、MONITOR NAME、CHECK EQP STATUS → **APPLY**（右半邊載入）→ SCH_MODIFY、SCH_TYPE、SCH_INTERVAL、SCH_SUBITEM、SCH_STARTDATE、SCH_STARTTIME、「起始時間與NextRunTime相同」、NEW MONITOR NAME、COMMENT → **CONFIRM** 回第一頁 |
| 最後 | SUBMIT | SUBMIT |

值為空的欄位一律略過不填（維持 iAUTO 畫面預設）。CHECK EQP STATUS 填 `Y`/`N`；「起始時間與NextRunTime相同」填 `Y` 才會按。
預設值來自網頁「iAUTO 表單欄位對照設定」（`iauto_map.json`），送出前視窗內可逐格修改。

MONITOR ITEM 的額外處理（網頁依測項規則自動帶，動作欄位名稱）：
- `KEEP_CHAMBERS`（加測）：組合測項（DAILY_AB_PA）只要其中一個 chamber 時，第二頁 APPLY 後把其他 chamber 的 MONITOR ITEM 列 REMOVE 打勾 → DEL。
- `DEL_ITEMS`（加測，例如 USG50 = `THICKNESS`）：第二頁 APPLY 後依 MONITOR ITEM NAME 把指定的列 REMOVE 打勾 → DEL（可用 `,` 列多個、`*` 萬用字元）。
- `REMOVE_ITEMS`（延測，例如 USG50 = `PARTICLE`）：Query → ADD 之後**雙擊** Create NC Action 剛加入的那一列開細項頁，
  把指定的 MONITOR ITEM 列 REMOVE 打勾，按 CONFIRM 回第一頁再 SUBMIT。細項頁出錯會先按 CANCEL 關掉再回報失敗。
  名稱欄位標題由設定檔 `<itemGrid nameColumn="MONITOR ITEM NAME">` 決定。

狀態與結果
----------
- `queued` 排隊中 → `running` 執行中（phase 會顯示目前步驟）→ `completed` / `failed`。
- 完成或失敗都會存一張 iAUTO 視窗截圖（`images\<id>.png`）與紀錄（`logs\<id>.txt`），網頁徽章點開可看。
- SUBMIT 後若出現訊息視窗，工具會讀其文字判定成功 / 失敗（`result` 的 Regex 可調）並按「確定」。
- 工具重新啟動時，上次執行到一半的工作會標成失敗，**不會自動重跑**（無法確認上次有沒有按到 SUBMIT）；請到網頁徽章視窗按「重新送出」。

穩定性（1.1）
------------
- **逾時**：一筆工作做到 SUBMIT 之前最多 `jobTimeoutSeconds`（預設 300 秒）。超過就把 iAUTO 畫面清回第一頁（第二頁 CANCEL → RESET）並當暫時性失敗處理。
  按過 SUBMIT 之後不再逾時、也不重試（NC 可能已建立）。
- **暫時性失敗自動重排**：找不到 iAUTO 視窗 / 按鈕、等不到畫面、控制項不在畫面上、逾時…這類錯誤，工具會清畫面後把工作放回佇列，
  `retry delaySeconds`（預設 60 秒）後再做，同一筆最多 `maxAttempts` 次（預設 2 = 重試 1 次）。網頁排程工作窗格會顯示「約 N 秒後自動重試（第 1 次）」。
  iAUTO 明確拒絕的（Duplicate、格式錯誤、超過NC單有效時間、查無資料、對照設定不對…）不會重試。
  「延測 + 加測」一起送而延測被重排時，加測也會跟著重排，等延測重試完再做。
- **開工前清畫面**：每筆開始前若第二頁還留在畫面上（上一筆失敗 / 中止），先 CANCEL 回第一頁再開功能表；Create NC Action 有殘留列則 RESET。
- **心跳**：執行工作中也每 `heartbeatSeconds` 寫一次（含目前工作與排隊數），網頁不會在長工作中誤判未連線；
  網頁作業區「所有背景工具」窗格列出每位使用者的工具狀態（在線 / 電腦 / 版本 / 目前工作 / 排隊）。
- **共用資料**：欄位填法記憶 `strategy.json` 與測項排程時刻 `sched_cache.json` 改放 `<queueRoot>\shared\`，所有電腦共用（第一次會把自己資料夾的舊檔搬過去）。
- **清理**：閒置時每 12 小時清掉 `logs\`、`images\`、`jobs\` 裡超過 `keepDays`（預設 30 天）的檔案。

背景輸入實驗結論（2026-12-15，`Probe-IautoBackground.ps1` 第 1–10 版，共 11 輪）
------------------------------------------------------------------------
目標：iAUTO 不在最前面、使用者繼續用電腦時，工具能不能只靠 UI Automation pattern 與 PostMessage 完成延測。結論：**做不到完全背景**，
所以 `inputMode` 維持 `foreground`。各步驟的實測結果如下，將來要再做時從這裡接。

| 步驟 | 背景可行的做法 | 不行的做法 |
|---|---|---|
| 按鈕（QUERY / ADD / CANCEL / 訊息視窗 OK） | InvokePattern | — |
| 文字欄位（MONITOR NAME 關鍵字等） | ValuePattern.SetValue，不用送 Tab 也會套用 | PostMessage 打字（WM_CHAR）：焦點不在欄位時打到別處；WM_KEYDOWN 會被 WPF 再翻譯一次而打兩遍 |
| EQPID 這種下拉（`PART_EditableTextBox` + `PART_DropdownButton`，清單是主視窗內的 DataGrid） | 焦點真的在文字框時 PostMessage 送 Space 可開清單；清單開著時 SetValue + PostMessage Tab 會選到項目（QUERY 認得） | 下拉鈕 InvokePattern / PostMessage 點擊、F4、Alt+Down 都開不了；清單關著時 SetValue 只留文字、QUERY 跳「EqpId is not null」；PostMessage 點清單列、SelectionItemPattern 選清單列都不算選到 |
| 把焦點放進 EQPID 文字框 | `AttachThreadInput` + Win32 `SetFocus` 到 iAUTO 視窗再 UIA `SetFocus`（iAUTO 會變前景約 1 秒，Space 要趁這時送，之後 `SetForegroundWindow` 還回去清單不會關） | 背景時 UIA `SetFocus` 丟「無法接收焦點」；PostMessage 點文字框不會移焦點；先啟用再把焦點還回去才送 Space 也沒用 |
| Query 結果表格選列 | PostMessage 點列（iAUTO 在背景也行），ADD 按鈕才會啟用 | SelectionItemPattern.Select 顯示已選但 ADD 不啟用 |
| 雙擊 Create NC Action 列開細項頁（USG50 REMOVE 要用） | 只有真的雙擊（mouse_event）開得出來 | PostMessage 的 7 種雙擊送法、選列後 Enter、InvokePattern 都不行；也沒有鍵盤按鍵能開 |
| 訊息視窗 | 同程序頂層 Window，或主視窗內名稱含 ERROR INFORMATION 的面板；按鈕 InvokePattern | — |

其他觀察：iAUTO 的 MONITOR NAME 關鍵字是 SQL LIKE，`_` 是單一字元萬用字元；`AutomationElement.SetFocus` 與下拉鈕 InvokePattern
都會把 iAUTO 叫到最前面；真實點擊點的是螢幕座標，iAUTO 被別的視窗蓋住時會點到別的程式。
若將來要做「半背景」：每個下拉欄位會搶鍵盤焦點約 1 秒再還回去，滑鼠不動；只有 USG50 的雙擊要真的動游標並確保 iAUTO 沒被蓋住。

需要知道
--------
- 這不是 Windows 服務，不會開機自動執行；使用期間需登入 Windows、電腦不鎖定、iAUTO 保持開啟。
- UI Automation 依賴 iAUTO 的控制項名稱 / AutomationId，iAUTO 改版後可能要重新 Inspect 並更新設定。
- 網頁本身沒有登入機制，佇列只以「使用者名字」區分；請不要用別人的名字。
- 工具不會改變 iAUTO 的站點 / 廠區設定；送出的機台、測項、日期以網頁確認視窗為準。
