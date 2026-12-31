NPW iAUTO 背景工具（EQ2 / ULKCVD 版）2.14
========================================

這份是 **EQ2 站台（`TF2_EQ2 NPW.aspx`）專用**的背景工具，和 TF2 CVD 站台（`TF2/iauto_worker`）的工具是各自獨立的兩份：
各自的資料夾、各自的版本編號、各自的佇列，互不影響。請從 EQ2 頁面的「下載背景工具」取得，不要拿 TF2 的來用。
文中的機台 / 測項範例（NISACVD、SACVD…）是從 CVD 版沿用的說明，ULKCVD 的規則見網頁「iAUTO 表單欄位對照設定」。

本文件描述目前的行為；各版本改了什麼見最後的「更新紀錄」。

作業區（down chart）勾選格子 → 網頁跳出確認視窗選「延測」或「加測備控片」→ 工作進入網站的佇列 →
**你自己電腦上的這個工具**向網頁領工作，在你已登入的 iAUTO User Interface(P58) 裡自動開 Full Auto → NPW Customization
延測 / 加測、填表、SUBMIT，截圖後把結果回報到網頁（格子上會出現「延測·完成」之類的徽章）。

架構與 eFDC 個人背景工具相同：每人一台電腦、各自並行；沒有共用的背景電腦。
**2.0 起工具只跟網頁講話（HTTP），不碰共用資料夾**：佇列檔案全部由網站（應用程式集區帳號）讀寫，
使用者只要瀏覽器開得了網頁就能用，不需要申請任何資料夾權限。

```
網頁 TF2_EQ2 NPW.aspx ──► <IautoQueueRoot>\users\<帳號雜湊>\  pending\*.ticket、jobs\<id>.xml、images\、logs\、heartbeat.xml
        ▲  ?op=iautoclaim / iautoupdate / iautoheartbeat / iautoupload / iautologappend / iautoshared …（只有網站會碰檔案）
使用者電腦 NpwIautoWorker.ps1（設定檔 webUrl = 這個網頁）──► 操作 iAUTO → 截圖、紀錄、結果都用 HTTP 送回網頁
```

檔案
----
| 檔案 | 用途 |
|---|---|
| `NpwIautoWorker.ps1` | 背景工具本體（PowerShell 5.1，UI Automation） |
| `Start-NpwWorker.cmd` | 雙擊啟動（自動帶 `-STA`） |
| `DryRun-NpwWorker.cmd` | 雙擊做 DryRun：只找控制項、不輸入不送出，處理一筆就結束 |
| `Inspect-IautoUi.ps1` / `.cmd` | 把 iAUTO 畫面所有控制項列成清單，用來填對應設定 |
| `iauto.config.xml` | 網頁網址（webUrl）、使用者名稱、逾時 / 重試 / 保留天數、功能表路徑、各欄位控制項對應 |

第一次使用
----------
1. 在網頁作業區按「下載背景工具」拿 zip（只含需要的檔案：工具、啟動 / DryRun / Inspect 的 .cmd、設定檔、本說明），
   解壓到自己的電腦（例如 `C:\NPW\iauto_worker`）；或直接把整個 `iauto_worker` 資料夾複製過去。
2. 看一下 `iauto.config.xml`：
   - `webUrl`：網頁 TF2_EQ2 NPW.aspx 的網址。從網頁下載的 zip **已自動填好**（填的是你開網頁用的那個網址）；
     自己複製資料夾的話請填瀏覽器開得了的網址，例如 `http://主機/TF2_EQ2/TF2_EQ2%20NPW.aspx`。
   - `userName`：和網頁作業區「使用者」顯示的名字**完全相同**（網頁右上「更改」可看）。留空 = Windows 帳號。
   - 不需要共用資料夾權限；1.x 的 `queueRoot` 已不再使用。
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

和網頁的通訊（HTTP API）
------------------------
- 伺服器負擔：每次領工作只打一次網頁（領工作 + 心跳同一個請求），只讀寫一兩個小檔，沒有 SQL。
  剛啟動或剛做完工作的 5 分鐘內每 `pollSeconds`（預設 5 秒）一次，之後閒置每 `idlePollSeconds`（預設 30 秒）一次；
  執行中的心跳與「有沒有被中止」各每 5 秒一次。網站有 Windows 驗證時，IIS 紀錄裡一次呼叫可能算成兩筆（401 + 200）。
- 徽章與「排程工作」窗格是**所有人共用**的：網頁用 `iautojobs&all=1` 讀每個人的佇列，別人送的徽章後面標送出者，
  點開可看截圖 / 紀錄，但只有自己送的才能取消 / 中止；窗格可切「所有人 / 只看我的」。
- 工具不再讀寫 `<IautoQueueRoot>`：領工作（`iautoclaim`）、進度 / 結果（`iautoupdate`、`iautorequeue`、`iautorelease`）、心跳（`iautoheartbeat`，
  回應順便帶「使用者按了中止」）、截圖上傳（`iautoupload`）、工作紀錄（`iautologappend`，每 3 秒或滿 4 KB 送一批）、
  共用的 `strategy.json` / `sched_cache.json`（`iautoshared`）、清舊檔（`iautoprune`）全部是對 `webUrl` 的 HTTP 呼叫，帶 Windows 認證。
- 啟動時先 `iautostart` 報到：網站建好這個使用者的資料夾，並把上次中斷留下的執行中工作標記失敗；連不上網頁會直接結束並說明原因。
- 網頁連不上時只印一行警告並一直重試，恢復時印「網頁連線恢復」；執行中的進度回報失敗不會中斷工作，最後的完成 / 失敗回報失敗才算錯。
- 截圖先存本機 `%TEMP%\npw_iauto_shots\<id>.png` 再上傳，留 2 天備查。
- 升級：舊版 `iauto.config.xml` 把 `<queueRoot>` 換成 `<webUrl>`（或重新從網頁下載 zip）；網站要同時更新 `TF2_EQ2 NPW.aspx.cs`。
  佇列檔案格式不變，舊工作紀錄與徽章照舊。

穩定性與保護機制
----------------
- **逾時**：一筆工作做到 SUBMIT 之前最多 `jobTimeoutSeconds`（預設 300 秒）。超過就把 iAUTO 畫面清回第一頁（第二頁 CANCEL → RESET）並當暫時性失敗處理。
  按過 SUBMIT 之後不再逾時、也不重試（NC 可能已建立）。
- **暫時性失敗自動重排**：找不到 iAUTO 視窗 / 按鈕、等不到畫面、控制項不在畫面上、逾時…這類錯誤，工具會清畫面後把工作放回佇列，
  `retry delaySeconds`（預設 60 秒）後再做，同一筆最多 `maxAttempts` 次（預設 2 = 重試 1 次）。網頁排程工作窗格會顯示「約 N 秒後自動重試（第 1 次）」。
  iAUTO 明確拒絕的（Duplicate、格式錯誤、超過NC單有效時間、查無資料、對照設定不對…）不會重試。
  「延測 + 加測」一起送而延測被重排時，加測也會跟著重排，等延測重試完再做。
- **iAUTO 沒有回應**：用 Windows 的 `IsHungAppWindow`（工作管理員顯示「沒有回應」的同一個判斷）在每個檢查點看 iAUTO 視窗有沒有卡住，
  視窗只用 Win32 找（2.1 經 UI Automation 找，iAUTO 卡住時工具自己也跟著卡住、不送心跳）；
  卡住先等最多 `hungSeconds`（預設 30 秒），恢復就繼續；還是不動就判失敗「iAUTO 沒有回應…」。SUBMIT 前當暫時性失敗（清得掉畫面才重排）；
  SUBMIT 後不重排，請到 iAUTO 確認 NC 有沒有建立。閒置時也會偵測並在 log 提示；心跳帶 `iautoHung` 旗標，
  網頁狀態列、「所有背景工具」表格、工作詳細與確認視窗都會顯示紅字「iAUTO 沒有回應」（需同時更新 `TF2_EQ2 NPW.aspx.cs`）。
  另外 **SUBMIT 後等不到結果視窗**（預設 30 秒）現在一律判失敗（以前會依截圖當成功），訊息會請你到 iAUTO 查 NC 是否已建立，有就不用重送。
- **XFER 加測依機況挑 port**：NISACVD 的 XFER 是每個 load port 一個測項（`…_DAILY_XFER-PORTn`），控片只能上非 DOWN 的 port。
  加測建單前向網站拿 EQ 機況（`?op=iautoportstatus`，來源 `GPTDB_EAS.dbo.vw_eqstatus`，和 EQ_status 看板同一份）：延測選到的 port 不是 DOWN 就照用；
  是 DOWN 就改用 FREE 的（號碼小的優先），沒有 FREE 就用其他非 DOWN 的；全部 DOWN 就失敗。結果會寫「PORT 機況：…」，網頁確認視窗也會先顯示 port 狀態。
- **工具停掉時工作立刻標失敗**：Ctrl+C / 關閉視窗時手上的工作先回報失敗「背景工具被手動停止」並釋放 ticket；
  程序被砍、電腦關機或休眠這種來不及回報的，網頁讀工作清單時看到 `running` 的工作而送出者的心跳已停止或超過 120 秒沒更新，
  就標成「背景工具離線，工作中斷」。兩種都不自動重跑（不確定是否已 SUBMIT），請到 iAUTO 確認後重送。
- **SUBMIT 後只有確認框**：SUBMIT 後按掉確認框、之後卻沒有結果視窗時，和「完全沒有視窗」一樣判失敗，訊息請你到 iAUTO 查 NC 是否已建立。
- **版本提醒**：啟動報到時網站會回目前站上的工具版本，比這份新就在視窗印黃字提醒重新下載；網頁「所有背景工具」表格也會在舊版後面標「舊版」。
- **使用者名字不符提醒**：網頁確認視窗顯示未連線時，若沒有任何背景工具用網頁上的名字報到過，會用紅字提醒並列出相近的名字（例如 47829 / 00047829）。
- **啟動時先問排隊中的工作**：Ctrl+C / 關視窗只會停手上那一筆，排隊中的留在佇列。工具啟動時若佇列還有排隊中的工作，會先列出來並問
  「Y = 繼續執行 / N = 全部取消」，回答後才開始；選 N 的工作標成失敗「已由使用者取消」。DryRun 不問；設定檔 `askQueuedOnStart` 設 `false` 可關掉。
- **開工前清畫面**：每筆開始前若第二頁還留在畫面上（上一筆失敗 / 中止），先 CANCEL 回第一頁再開功能表；Create NC Action 有殘留列則 RESET。
- **心跳**：執行工作中也每 `heartbeatSeconds` 寫一次（含目前工作與排隊數），網頁不會在長工作中誤判未連線；
  網頁作業區「所有背景工具」窗格列出每位使用者的工具狀態（在線 / 電腦 / 版本 / 目前工作 / 排隊）。
- **共用資料**：欄位填法記憶 `strategy.json` 與測項排程時刻 `sched_cache.json` 放在佇列的 `shared\`（由網站讀寫），所有電腦共用。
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

更新紀錄
--------
- **2.14**：減少打伺服器的次數。以前閒置也每 3 秒問一次網頁（一整天開著約 2.9 萬次），現在閒置 5 分鐘後改成 30 秒一次；執行中檢查「中止」由每秒改成每 5 秒。閒置時送出的工作最多晚 30 秒開始，按「中止」最多晚約 5 秒生效。需要同時更新網站的 `TF2_EQ2 NPW.aspx.cs`（在線判斷由 30 秒放寬到 90 秒），否則網頁會間歇顯示離線。
- **2.13**：網頁「延測 + 加測」一起送時，延測成功才做加測。加測工作帶 `REQUIRE_EXTEND`（延測工作 id），延測失敗 / 被取消時這筆加測不執行並標成失敗；延測被自動重排時加測也跟著重排。
- **2.12**：延測也可以分 chamber。一個測項包全部 chamber 的（`ULKCVD-Bxx_DAILY_DM_PA`、`…_DAILY_UVPA-PA`）在網頁只勾部分 chamber 時，工作帶 `KEEP_CHAMBERS`：
  ADD 之後雙擊 Create NC Action 的列開細項頁，把其他 chamber 的 MONITOR ITEM 列 REMOVE 打勾再 CONFIRM（和 USG50 移除 PARTICLE 同一個流程，只打勾不按 DEL）。
- **2.11**：啟動時關掉主控台的「快速編輯模式」。原本滑鼠在黑視窗裡點一下就會進入選取狀態（標題出現「選取」），工具整個停住直到按 Enter / Esc，看起來像卡住。
- **2.10**：測試階段（noSubmit）的延測結果也帶「延測項目：…」，同一格接著的 XFER 加測才取得到 PORT（原本失敗：已完成，但結果裡沒有「延測項目」）。
- **2.9**：加測第二頁 APPLY 之後把「Extra Grace Period」清成空白（測項帶出來的 180 不在下拉清單，CONFIRM 會被擋：`Extra Grace Period=180,設定必須為下拉資料!!`）。
  設定檔新增欄位 `EXTRA_GRACE_PERIOD` 與值的寫法 `{clear}`（刪掉欄位裡的值）；CONFIRM 仍被同一個訊息擋下時會再清一次重按。
- **2.8（EQ2 版第一版）**：從 TF2 CVD 版 2.7 分出來。依機況挑 port 改成測項名稱結尾是 `-PORTn` / `_PORTn` 都適用（ULKCVD 的 `…_WEEKLY_XFERX5-PA-PORTn`）。以下是分出來之前的紀錄。
- **2.7**：iAUTO 反應慢時文字欄位會被填壞（按鍵還沒進完就改用 SetValue，剩下的按鍵插進新值，例如關鍵字變成 `Y__DAILY_`、QUERY 查不到資料）。
  改成先等畫面值穩定最多 4 秒才退回 SetValue；按 QUERY 前再確認關鍵字，不對就重填，仍不對當暫時性失敗自動重排。「沒有資料」的訊息會附上當時的關鍵字。
- **2.6**：啟動時佇列有排隊中的工作先問「繼續執行 / 全部取消」（`askQueuedOnStart`，網站新增 `iautocancelqueued`）。
- **2.5**：SUBMIT 後只有確認框、沒有結果視窗改判失敗；啟動時比對網站上的工具版本並提醒；網站端改成每位使用者各自的鎖、工作清單 2 秒快取（多人同時開頁時少掃檔）；
  網頁新增舊版標示、使用者名字不符提醒；`Probe-IautoBackground*` 實驗檔移到 `archive\`。
- **2.4**：XFER 加測依 EQ 機況挑 port；Ctrl+C / 關視窗時手上的工作立刻回報失敗，程序被砍的由網站依心跳標成「背景工具離線，工作中斷」；網頁可一次取消自己所有排隊中的工作。
- **2.3**：閒置心跳修正。2.0 把閒置心跳併進領工作請求後旗標送的是 JSON 布林，網站比對不到、閒置時一直顯示未連線；改送字串，網站也改成不分大小寫。
- **2.2**：找 iAUTO 視窗改用 Win32（2.1 經 UI Automation 找，iAUTO 卡住時工具自己也跟著卡住、不送心跳）。
- **2.1**：偵測 iAUTO 沒有回應（`IsHungAppWindow`、`hungSeconds`）；SUBMIT 後等不到結果視窗一律判失敗；NEW MONITOR NAME 尾綴可帶日期。
- **2.0**：改走網頁 HTTP API，工具不再碰共用資料夾。
- **1.1**：逾時、暫時性失敗自動重排、開工前清畫面、執行中心跳、共用資料、清理。

需要知道
--------
- 這不是 Windows 服務，不會開機自動執行；使用期間需登入 Windows、電腦不鎖定、iAUTO 保持開啟。
- UI Automation 依賴 iAUTO 的控制項名稱 / AutomationId，iAUTO 改版後可能要重新 Inspect 並更新設定。
- 網頁本身沒有登入機制，佇列只以「使用者名字」區分；請不要用別人的名字（網站若開了 Windows 驗證則以登入帳號為準）。
- 工具只需要能用瀏覽器開網頁；若公司有 proxy 設定，PowerShell 會沿用 IE / 系統的 proxy 與例外清單。
- 工具不會改變 iAUTO 的站點 / 廠區設定；送出的機台、測項、日期以網頁確認視窗為準。
