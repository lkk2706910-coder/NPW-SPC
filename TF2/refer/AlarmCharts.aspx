<%@ Page Language="C#" AutoEventWireup="true" EnableViewState="false" %>
<%@ Assembly Name="System.Xml.Linq, Version=4.0.0.0, Culture=neutral, PublicKeyToken=b77a5c561934e089" %>
<%@ Assembly Name="System.Web.Extensions, Version=4.0.0.0, Culture=neutral, PublicKeyToken=31bf3856ad364e35" %>
<%@ Import Namespace="System" %>
<%@ Import Namespace="System.Data" %>
<%@ Import Namespace="System.Data.SqlClient" %>
<%@ Import Namespace="System.Configuration" %>
<%@ Import Namespace="System.Collections.Generic" %>
<%@ Import Namespace="System.Globalization" %>
<%@ Import Namespace="System.ComponentModel" %>
<%@ Import Namespace="System.IO" %>
<%@ Import Namespace="System.Linq" %>
<%@ Import Namespace="System.Security.Cryptography" %>
<%@ Import Namespace="System.Security.Principal" %>
<%@ Import Namespace="System.Text" %>
<%@ Import Namespace="System.Text.RegularExpressions" %>
<%@ Import Namespace="System.Runtime.InteropServices" %>
<%@ Import Namespace="System.Threading" %>
<%@ Import Namespace="System.Xml.Linq" %>
<%@ Import Namespace="System.Web" %>
<%@ Import Namespace="System.Web.Script.Serialization" %>
<%@ Import Namespace="System.Web.SessionState" %>
<script runat="server">
    // Same queue as the installed 3.1 background worker. This is not a URL.
    private const string QueueDataRoot = @"\\umcesidb02\TF\TF2\eFDC\WorkerData\Personal";
    private bool apiRequest;
    protected string Token, DeploymentStatus;
    protected void Page_Load(object sender, EventArgs e)
    {
        if (!String.IsNullOrEmpty(Request.QueryString["action"]))
        {
            apiRequest = true;
            new FileDropApi().ProcessRequest(Context);
            return;
        }
        if (Session["QueueToken"] == null) Session["QueueToken"] = Guid.NewGuid().ToString("N");
        Token = (string)Session["QueueToken"];
        bool authenticated = Context.User != null && Context.User.Identity != null && Context.User.Identity.IsAuthenticated;
        DeploymentStatus = "OCAP 同層獨立測試｜目前應用程式：" + Request.ApplicationPath +
            (authenticated ? "｜登入帳號：" + Context.User.Identity.Name : "｜目前未提供登入身分，請先登入既有網站。須有登入身分才能建立及讀取圖表。");

    }
    protected override void Render(System.Web.UI.HtmlTextWriter writer)
    {
        if (!apiRequest) base.Render(writer);
    }

public sealed class ChartJob
    {
        public string Id, ChartId, Owner, State, Phase, Error;
        public DateTime CreatedUtc, UpdatedUtc;
    }

    public sealed class JobStore
    {
        [DllImport("kernel32.dll", EntryPoint = "MoveFileExW", CharSet = CharSet.Unicode, SetLastError = true)]
        private static extern bool MoveFileEx(string existing, string replacement, uint flags);
        public readonly string Root;
        public JobStore(string root)
        {
            if (String.IsNullOrWhiteSpace(root) || !Path.IsPathRooted(root)) throw new ArgumentException("WorkerData 必須為完整路徑。");
            Root = Path.GetFullPath(root);
        }
        public void Initialize()
        {
            Directory.CreateDirectory(Root);
            string guard = Path.Combine(Root, "Web.config");
            if (!File.Exists(guard))
            {
                try
                {
                using (FileStream stream = new FileStream(guard, FileMode.CreateNew, FileAccess.Write, FileShare.None))
                using (StreamWriter writer = new StreamWriter(stream))
                    writer.Write("<?xml version=\"1.0\"?><configuration><system.web><authorization><deny users=\"*\"/></authorization></system.web><system.webServer><handlers><clear/></handlers><directoryBrowse enabled=\"false\"/></system.webServer></configuration>");
                }
                catch (IOException) { if (!File.Exists(guard)) throw; }
            }
            foreach (string name in new[] { "jobs", "pending", "running", "images", "logs" }) Directory.CreateDirectory(Path.Combine(Root, name));
        }
        public static bool ValidId(string id) { return id != null && Regex.IsMatch(id, @"\A[a-f0-9]{32}\z"); }
        public static bool ValidChart(string chart) { return chart != null && Regex.IsMatch(chart, @"\A[0-9]{1,12}-[0-9]{1,20}\z"); }
        public static string OwnerKey(string name)
        {
            if (String.IsNullOrWhiteSpace(name)) throw new ArgumentException("需要登入帳號。");
            using (SHA256 hash = SHA256.Create()) return BitConverter.ToString(hash.ComputeHash(Encoding.UTF8.GetBytes(name.ToUpperInvariant()))).Replace("-", "");
        }
        private static void CheckId(string id) { if (!ValidId(id)) throw new ArgumentException("工作編號格式錯誤。"); }
        public string JobPath(string id) { CheckId(id); return Path.Combine(Root, "jobs", id + ".xml"); }
        public string ImagePath(string id) { CheckId(id); return Path.Combine(Root, "images", id + ".png"); }
        public string LogPath(string id) { CheckId(id); return Path.Combine(Root, "logs", id + ".txt"); }
        public FileStream WorkerLock() { return LockFile(Path.Combine(Root, "worker.lock"), false); }
        public FileStream UiLock() { return LockFile(Path.Combine(Root, "ui.lock"), false); }
        private static FileStream LockFile(string path, bool retry)
        {
            for (int attempt = 0; ; attempt++)
            {
                try { return new FileStream(path, FileMode.OpenOrCreate, FileAccess.ReadWrite, FileShare.None); }
                catch (IOException) { if (!retry || attempt >= 19) throw; Thread.Sleep(50); }
            }
        }
        public static void SaveAtomic(string path, XDocument document)
        {
            string temporary = path + "." + Guid.NewGuid().ToString("N") + ".tmp";
            try
            {
                using (FileStream stream = new FileStream(temporary, FileMode.CreateNew, FileAccess.Write, FileShare.None))
                { document.Save(stream); stream.Flush(true); }
                // Rename on the same directory/volume. Unlike ReplaceFile, this
                // does not request WRITE_DAC to merge security descriptors.
                for (int attempt = 0; ; attempt++)
                {
                    if (MoveFileEx(temporary, path, 0x0001 | 0x0008)) break;
                    int error = Marshal.GetLastWin32Error();
                    if (attempt >= 4 || (error != 5 && error != 32 && error != 33)) throw new Win32Exception(error);
                    Thread.Sleep(50);
                }
            }
            finally { if (File.Exists(temporary)) File.Delete(temporary); }
        }
        private static XDocument ReadXml(string path)
        {
            using (FileStream stream = new FileStream(path, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete)) return XDocument.Load(stream);
        }
        private static XDocument Document(ChartJob job)
        {
            return new XDocument(new XElement("job", new XAttribute("id", job.Id),
                new XElement("chartId", job.ChartId), new XElement("owner", job.Owner), new XElement("state", job.State),
                new XElement("phase", job.Phase ?? ""), new XElement("error", job.Error ?? ""),
                new XElement("createdUtc", job.CreatedUtc.ToString("o")), new XElement("updatedUtc", job.UpdatedUtc.ToString("o"))));
        }
        public ChartJob Read(string id)
        {
            XElement root = ReadXml(JobPath(id)).Root;
            if (root == null || root.Name != "job" || (string)root.Attribute("id") != id) throw new InvalidDataException("工作檔案格式錯誤。");
            ChartJob job = new ChartJob { Id = id, ChartId = (string)root.Element("chartId"), Owner = (string)root.Element("owner"),
                State = (string)root.Element("state"), Phase = (string)root.Element("phase"), Error = (string)root.Element("error"),
                CreatedUtc = DateTime.Parse((string)root.Element("createdUtc"), CultureInfo.InvariantCulture, DateTimeStyles.RoundtripKind),
                UpdatedUtc = DateTime.Parse((string)root.Element("updatedUtc"), CultureInfo.InvariantCulture, DateTimeStyles.RoundtripKind) };
            if (!ValidChart(job.ChartId) || String.IsNullOrEmpty(job.Owner)) throw new InvalidDataException("工作內容錯誤。");
            return job;
        }
        public ChartJob ReadOwned(string id, string owner)
        {
            ChartJob job = Read(id);
            if (!String.Equals(job.Owner, owner, StringComparison.Ordinal)) throw new JobOwnerMismatchException();
            return job;
        }
        public ChartJob Create(string chartId, string owner)
        {
            if (!ValidChart(chartId) || !Regex.IsMatch(owner ?? "", @"\A[A-F0-9]{64}\z")) throw new ArgumentException("查詢參數錯誤。");
            using (FileStream gate = LockFile(Path.Combine(Root, "submit.lock"), true))
            {
                if (Directory.EnumerateFiles(Path.Combine(Root, "pending"), "*.ticket").Take(100).Count() >= 100)
                    throw new InvalidOperationException("目前排隊工作過多，請稍後再試。");
                ChartJob job = new ChartJob { Id = Guid.NewGuid().ToString("N"), ChartId = chartId, Owner = owner,
                    State = "queued", Phase = "排隊中", CreatedUtc = DateTime.UtcNow, UpdatedUtc = DateTime.UtcNow };
                SaveAtomic(JobPath(job.Id), Document(job));
                string ticket = job.CreatedUtc.ToString("yyyyMMddHHmmssfffffff") + "-" + job.Id + ".ticket";
                using (FileStream stream = new FileStream(Path.Combine(Root, "pending", ticket), FileMode.CreateNew)) { }
                return job;
            }
        }
        public ChartJob Claim()
        {
            using (FileStream gate = LockFile(Path.Combine(Root, "claim.lock"), true)) return ClaimLocked();
        }
        private ChartJob ClaimLocked()
        {
            foreach (string path in Directory.GetFiles(Path.Combine(Root, "pending"), "*.ticket").OrderBy(p => p, StringComparer.Ordinal))
            {
                Match match = Regex.Match(Path.GetFileName(path), @"\A[0-9]{21}-([a-f0-9]{32})\.ticket\z");
                if (!match.Success) continue;
                string claimed = Path.Combine(Root, "running", Path.GetFileName(path));
                try { File.Move(path, claimed); } catch (IOException) { continue; }
                string id = match.Groups[1].Value;
                ChartJob job = Read(id);
                if (job.State != "queued") { File.Delete(claimed); continue; }
                if (DateTime.UtcNow - job.CreatedUtc > TimeSpan.FromMinutes(15))
                { Update(id, "failed", "工作已過期", "排隊超過 15 分鐘，未執行 eFDC。"); File.Delete(claimed); continue; }
                Update(id, "running", "執行電腦已接手", "");
                return Read(id);
            }
            return null;
        }
        public void Update(string id, string state, string phase, string error)
        {
            using (FileStream gate = LockFile(JobPath(id) + ".lock", true))
            {
                ChartJob job = Read(id);
                if (job.State == "completed" || job.State == "failed") throw new InvalidOperationException("工作已結束，不能覆寫結果。");
                if (state != "running" && state != "completed" && state != "failed") throw new ArgumentException("狀態錯誤。");
                if (state == "completed" && (job.State != "running" || !File.Exists(ImagePath(id))))
                    throw new InvalidOperationException("沒有已完成的圖片，不能發布結果。");
                job.State = state; job.Phase = phase; job.Error = error; job.UpdatedUtc = DateTime.UtcNow;
                SaveAtomic(JobPath(id), Document(job));
            }
        }
        public void FinishTicket(string id)
        {
            CheckId(id);
            foreach (string path in Directory.GetFiles(Path.Combine(Root, "running"), "*-" + id + ".ticket")) File.Delete(path);
        }
        public void RecoverInterrupted()
        {
            foreach (string path in Directory.GetFiles(Path.Combine(Root, "running"), "*.ticket"))
            {
                Match match = Regex.Match(Path.GetFileName(path), @"\A[0-9]{21}-([a-f0-9]{32})\.ticket\z");
                if (!match.Success) continue;
                string id = match.Groups[1].Value;
                ChartJob job = Read(id);
                if (job.State == "running" || job.State == "queued")
                    Update(id, "failed", "上次執行中斷", "未自動重跑，請確認 eFDC 狀態後重新送出。");
                File.Delete(path);
            }
        }
        public void Heartbeat(string state)
        {
            SaveAtomic(Path.Combine(Root, "heartbeat.xml"), new XDocument(new XElement("worker",
                new XElement("updatedUtc", DateTime.UtcNow.ToString("o")), new XElement("state", state))));
        }
        public bool IsOnline()
        {
            try
            {
                XElement root = ReadXml(Path.Combine(Root, "heartbeat.xml")).Root;
                DateTime updated = DateTime.Parse((string)root.Element("updatedUtc"), CultureInfo.InvariantCulture, DateTimeStyles.RoundtripKind);
                TimeSpan age = DateTime.UtcNow - updated;
                return (string)root.Element("state") != "stopped" && age >= TimeSpan.Zero && age < TimeSpan.FromSeconds(20);
            }
            catch (IOException) { return false; }
        }
    }
// Embedded in the single ASPX by Build-Web.ps1. Uses the existing OCAP AppDb connection.
public sealed class AlarmChartRow
{
    public string START_TIME, START_TIME_FULL, ChartId, TOOL_NAME, RECIPE_NAME, LOT_ID, SLOT, Hold, Alarm, FAB, WINDOWN, Parameter, STATISTICS;
}

public sealed class AlarmDbCheck
{
    public string stage, status, message;
    public int[] sqlNumbers;
    public string[] columns;
}

public static class AlarmData
{
    public const int MaxRows = 5000;
    public const string DatabaseName = "GPTDB_FDC";
    public const string DbRevision = "5.2-db2";
    public static SqlConnectionStringBuilder ConnectionOptions(string text)
    {
        if (String.IsNullOrWhiteSpace(text)) throw new ConfigurationErrorsException("缺少 AppDb 設定。");
        try { SqlConnectionStringBuilder options = new SqlConnectionStringBuilder(text); options.InitialCatalog = DatabaseName; return options; }
        catch (ArgumentException error) { throw new ConfigurationErrorsException("AppDb 連線設定格式不正確。", error); }
    }
    public static SqlConnectionStringBuilder QueryConnection()
    {
        ConnectionStringSettings setting = ConfigurationManager.ConnectionStrings["AppDb"];
        return ConnectionOptions(setting == null ? null : setting.ConnectionString);
    }
    public static string SafeMessage(string text, string connectionString)
    {
        text = text ?? "";
        // Never return a connection string, password or SQL login in a diagnostic response.
        try
        {
            SqlConnectionStringBuilder options = new SqlConnectionStringBuilder(connectionString ?? "");
            foreach (string value in new[] { options.Password, options.UserID })
                if (!String.IsNullOrEmpty(value)) text = Regex.Replace(text, Regex.Escape(value), "[已隱藏]", RegexOptions.IgnoreCase);
        }
        catch (ArgumentException) { }
        text = Regex.Replace(text, @"(?i)\b(password|pwd|user\s*id|uid)\s*=\s*(""[^""]*""|'[^']*'|[^;\r\n]*)", "$1=[已隱藏]");
        return text.Length > 2000 ? text.Substring(0, 2000) : text;
    }
    private static string SafeError(Exception error)
    {
        if (error is ConfigurationErrorsException) return "找不到 AppDb，或 AppDb 連線字串格式不正確。";
        string connection = "";
        try { ConnectionStringSettings setting = ConfigurationManager.ConnectionStrings["AppDb"]; if (setting != null) connection = setting.ConnectionString; } catch (ConfigurationErrorsException) { }
        return SafeMessage(error.Message, connection);
    }
    public static object Failure(Exception error)
    {
        SqlException sql = error as SqlException;
        int[] numbers = sql == null ? new int[0] : sql.Errors.Cast<SqlError>().Select(item => item.Number).Distinct().ToArray();
        return new { error = "Alarm 資料庫查詢失敗" + (numbers.Length == 0 ? "" : "（SQL " + String.Join(", ", numbers) + "）") + "：" + SafeError(error),
            code = sql == null ? "ALARM_CONFIG_ERROR" : "ALARM_SQL_ERROR", sqlNumbers = numbers, targetDatabase = DatabaseName, revision = DbRevision };
    }
    private static void DbFailed(List<AlarmDbCheck> checks, string stage, Exception error)
    {
        SqlException sql = error as SqlException;
        checks.Add(new AlarmDbCheck { stage = stage, status = "failed", message = SafeError(error),
            sqlNumbers = sql == null ? new int[0] : sql.Errors.Cast<SqlError>().Select(item => item.Number).Distinct().ToArray() });
    }
    private static void CompileProbe(SqlConnection connection, string fab, List<AlarmDbCheck> checks)
    {
        string stage = fab == "" ? "P14 + P58 合併查詢（零筆資料）" : fab + " 查詢語法與欄位（零筆資料）";
        try
        {
            using (SqlCommand command = Command(Today, fab, new[] { "%" }, null))
            {
                command.CommandText = command.CommandText.Replace("SELECT TOP (5001)", "SELECT TOP (0)");
                command.Connection = connection; command.CommandTimeout = 5;
                using (SqlDataReader reader = command.ExecuteReader()) { }
            }
            checks.Add(new AlarmDbCheck { stage = stage, status = "passed", message = "SQL 語法與欄位驗證通過；未讀取 Alarm 資料列。" });
        }
        catch (Exception error) { DbFailed(checks, stage, error); }
    }
    public static object Diagnose()
    {
        List<AlarmDbCheck> checks = new List<AlarmDbCheck>();
        string serverVersion = "";
        try
        {
            SqlConnectionStringBuilder options = QueryConnection();
            checks.Add(new AlarmDbCheck { stage = "Web.config / AppDb", status = "passed", message = "已讀取既有連線設定；查詢資料庫指定為 GPTDB_FDC。" });
            options.ConnectTimeout = options.ConnectTimeout == 0 ? 5 : Math.Min(options.ConnectTimeout, 5);
            using (SqlConnection connection = new SqlConnection(options.ConnectionString))
            {
                connection.Open(); serverVersion = connection.ServerVersion;
                checks.Add(new AlarmDbCheck { stage = "開啟 GPTDB_FDC", status = "passed", message = "連線與資料庫開啟成功。" });
                string[] required = { "START_TIME", "TOOL_ID", "SEQ_ID", "TOOL_NAME", "RECIPE_NAME", "LOT_ID", "SLOT_NUMBER", "ACTION", "ALARM", "WINDOW", "INPUT", "STATISTICS" };
                foreach (string fab in new[] { "P14", "P58" })
                {
                    string stage = fab + " 資料表與欄位";
                    try
                    {
                        using (SqlCommand command = new SqlCommand("SELECT TOP (0) * FROM [GPTDB_FDC].[dbo].[UMC_HOLD_LOG_" + fab + "]", connection))
                        {
                            command.CommandTimeout = 5;
                            using (SqlDataReader reader = command.ExecuteReader())
                            {
                                string[] columns = Enumerable.Range(0, reader.FieldCount).Select(reader.GetName).ToArray();
                                string[] missing = required.Except(columns, StringComparer.OrdinalIgnoreCase).ToArray();
                                checks.Add(new AlarmDbCheck { stage = stage, status = missing.Length == 0 ? "passed" : "failed", columns = columns,
                                    message = missing.Length == 0 ? "所需欄位齊全；未讀取資料列。" : "缺少欄位：" + String.Join(", ", missing) });
                            }
                        }
                    }
                    catch (Exception error) { DbFailed(checks, stage, error); }
                    CompileProbe(connection, fab, checks);
                }
                CompileProbe(connection, "", checks);
            }
        }
        catch (Exception error) { DbFailed(checks, checks.Count == 0 ? "Web.config / AppDb" : "開啟 GPTDB_FDC", error); }
        return new { revision = DbRevision, connectionName = "AppDb", targetDatabase = DatabaseName, serverVersion = serverVersion,
            code = checks.Any(item => item.status == "failed") ? "DB_CHECK_FAILED" : "OK", checks = checks, readsAlarmRows = false };
    }
    public static string[] Patterns(string text)
    {
        string[] values = (text ?? "").Split(new[] { '\r', '\n', ',' }, StringSplitOptions.RemoveEmptyEntries)
            .Select(item => item.Trim()).Where(item => item.Length > 0).Distinct(StringComparer.OrdinalIgnoreCase).ToArray();
        if (values.Length == 0) values = new[] { "%" };
        if (values.Length > 20 || values.Any(item => item.Length > 100 || item.Any(Char.IsControl)))
            throw new ArgumentException("最多設定 20 個 TOOL_NAME 條件，每個最多 100 個字元。");
        return values;
    }
    public static string[] LoadPatterns(string root)
    {
        string file = Path.Combine(root, "alarm-settings.xml");
        if (!File.Exists(file)) return new[] { "%" };
        using (FileStream stream = new FileStream(file, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete))
            return Patterns(String.Join("\n", XDocument.Load(stream).Root.Elements("toolPattern").Select(item => item.Value)));
    }
    public static void SavePatterns(JobStore store, string text)
    {
        string[] values = Patterns(text); store.Initialize();
        JobStore.SaveAtomic(Path.Combine(store.Root, "alarm-settings.xml"), new XDocument(new XElement("alarmSettings", values.Select(value => new XElement("toolPattern", value)))));
    }
    public static DateTime Today { get { return TimeZoneInfo.ConvertTimeBySystemTimeZoneId(DateTime.UtcNow, "Taipei Standard Time").Date; } }
    public static DateTime Day(string value)
    {
        if (String.IsNullOrEmpty(value)) return Today;
        DateTime day;
        if (!DateTime.TryParseExact(value, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out day) || day.Year < 1900 || day.Year > 9998)
            throw new ArgumentException("日期格式必須是 yyyy-MM-dd。");
        return day;
    }
    public static string Fab(string value)
    {
        value = (value ?? "").ToUpperInvariant();
        if (value != "" && value != "P14" && value != "P58") throw new ArgumentException("FAB 只接受 P14 或 P58。");
        return value;
    }
    private static string Branch(string fab, int count, bool byChart)
    {
        // Table names are fixed; user input is passed only as SQL parameters.
        string tools = String.Join(" OR ", Enumerable.Range(0, count).Select(index => "[TOOL_NAME] LIKE @tool" + index));
        return @"SELECT CONVERT(nvarchar(64), [START_TIME], 121) AS [START_TIME_RAW],
LTRIM(RTRIM(CONVERT(nvarchar(20), [TOOL_ID]))) + '-' + LTRIM(RTRIM(CONVERT(nvarchar(30), [SEQ_ID]))) AS [ChartId],
CONVERT(nvarchar(4000), [TOOL_NAME]) AS [TOOL_NAME], CONVERT(nvarchar(4000), [RECIPE_NAME]) AS [RECIPE_NAME],
CONVERT(nvarchar(4000), [LOT_ID]) AS [LOT_ID], CONVERT(nvarchar(4000), [SLOT_NUMBER]) AS [SLOT],
CONVERT(nvarchar(4000), [ACTION]) AS [Hold], CONVERT(nvarchar(4000), [ALARM]) AS [Alarm],
'" + fab + @"' AS [FAB], CONVERT(nvarchar(4000), [WINDOW]) AS [WINDOWN],
CONVERT(nvarchar(4000), [INPUT]) AS [Parameter], CONVERT(nvarchar(4000), [STATISTICS]) AS [STATISTICS],
TRY_CONVERT(datetime2(7), LEFT(CONVERT(nvarchar(64), [START_TIME], 121), 23), 121) AS [SortTime]
FROM [GPTDB_FDC].[dbo].[UMC_HOLD_LOG_" + fab + @"]
WHERE TRY_CONVERT(datetime2(7), LEFT(CONVERT(nvarchar(64), [START_TIME], 121), 23), 121) >= @dayStart
AND TRY_CONVERT(datetime2(7), LEFT(CONVERT(nvarchar(64), [START_TIME], 121), 23), 121) < @dayEnd
AND (" + tools + ")" + (byChart ? " AND LTRIM(RTRIM(CONVERT(nvarchar(20), [TOOL_ID]))) + '-' + LTRIM(RTRIM(CONVERT(nvarchar(30), [SEQ_ID]))) = @chartId" : "");
    }
    public static SqlCommand Command(DateTime day, string fab, string[] patterns, string chartId)
    {
        fab = Fab(fab); patterns = Patterns(String.Join("\n", patterns));
        if (chartId != null && !JobStore.ValidChart(chartId)) throw new ArgumentException("Chart ID 格式錯誤。");
        string[] fabs = fab == "" ? new[] { "P14", "P58" } : new[] { fab };
        SqlCommand command = new SqlCommand("SELECT TOP (" + (chartId == null ? MaxRows + 1 : 1) + ") * FROM (" +
            String.Join(" UNION ALL ", fabs.Select(item => Branch(item, patterns.Length, chartId != null))) + ") AS [alarms] ORDER BY [SortTime] DESC, [FAB], [ChartId], [TOOL_NAME], [LOT_ID];");
        command.CommandTimeout = 120;
        command.Parameters.Add("@dayStart", SqlDbType.DateTime2).Value = day;
        command.Parameters.Add("@dayEnd", SqlDbType.DateTime2).Value = day.AddDays(1);
        for (int index = 0; index < patterns.Length; index++) command.Parameters.Add("@tool" + index, SqlDbType.NVarChar, 100).Value = patterns[index];
        if (chartId != null) command.Parameters.Add("@chartId", SqlDbType.NVarChar, 50).Value = chartId;
        return command;
    }
    public static AlarmChartRow Map(IDataRecord record)
    {
        Func<string, string> text = name => record[name] == DBNull.Value ? "" : Convert.ToString(record[name], CultureInfo.InvariantCulture);
        string raw = text("START_TIME_RAW"), formatted = raw;
        DateTime parsed;
        if (raw.Length >= 19 && DateTime.TryParseExact(raw.Substring(0, 19), "yyyy-MM-dd HH:mm:ss", CultureInfo.InvariantCulture, DateTimeStyles.None, out parsed))
            formatted = parsed.ToString("MM/dd HH:mm", CultureInfo.InvariantCulture);
        string alarm = text("Alarm"); int split = alarm.IndexOf('_');
        return new AlarmChartRow { START_TIME = formatted, START_TIME_FULL = raw, ChartId = text("ChartId"), TOOL_NAME = text("TOOL_NAME"),
            RECIPE_NAME = text("RECIPE_NAME"), LOT_ID = text("LOT_ID"), SLOT = text("SLOT"), Hold = text("Hold"), Alarm = split >= 0 ? alarm.Substring(split + 1) : alarm,
            FAB = text("FAB"), WINDOWN = text("WINDOWN"), Parameter = text("Parameter"), STATISTICS = text("STATISTICS") };
    }
    public static List<AlarmChartRow> Read(SqlCommand command)
    {
        SqlConnectionStringBuilder options = QueryConnection();
        List<AlarmChartRow> rows = new List<AlarmChartRow>();
        using (SqlConnection connection = new SqlConnection(options.ConnectionString))
        {
            command.Connection = connection; connection.Open();
            using (SqlDataReader reader = command.ExecuteReader()) while (reader.Read()) rows.Add(Map(reader));
        }
        return rows;
    }
    public static List<AlarmChartRow> Get(string root, string date, string fab, string chartId)
    {
        using (SqlCommand command = Command(Day(date), fab, LoadPatterns(root), chartId)) return Read(command);
    }
}

// Embedded as nested Page classes by Build-FileDropWeb.ps1.
public sealed class JobOwnerMismatchException : Exception { }

public sealed class QueueLocation
{
    public string Root, Mode;
    public static QueueLocation Resolve(HttpContext context, string configured)
    {
        string basis = configured, mode = "個人佇列共用路徑";
        try
        {
            string directory = Path.GetDirectoryName(context.Request.PhysicalPath);
            string local = Routing.LocalQueueBase(directory, configured);
            if (!String.Equals(local, configured, StringComparison.OrdinalIgnoreCase))
            { basis = local; mode = "既有 eFDC 個人佇列（網站實體路徑）"; }
        }
        catch (IOException) { }
        catch (UnauthorizedAccessException) { }
        catch (System.Security.SecurityException) { }
        return new QueueLocation { Root = Routing.Queue(basis, context.User.Identity.Name), Mode = mode };
    }
    public static string Identity()
    {
        try { using (WindowsIdentity identity = WindowsIdentity.GetCurrent()) return identity.Name; }
        catch (System.Security.SecurityException) { return "無法讀取執行身分"; }
    }
    public static object Diagnose(HttpContext context, QueueLocation location)
    {
        string stage = "讀取背景心跳";
        List<string> passed = new List<string>();
        List<string> probes = new List<string>();
        List<string> cleanupErrors = new List<string>();
        string code = "OK", message = "讀取、寫入、覆寫與刪除測試通過；沒有建立 Matching 工作。";
        string workerState = "unknown";
        try
        {
            using (FileStream stream = new FileStream(Path.Combine(location.Root, "heartbeat.xml"), FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete))
                workerState = (string)XDocument.Load(stream).Root.Element("state");
            passed.Add(stage);
            foreach (string name in new[] { "jobs", "pending", "images" })
            {
                stage = "列舉 " + name + " 目錄";
                Directory.EnumerateFiles(Path.Combine(location.Root, name)).Take(1).Count();
                passed.Add(stage);
            }
            foreach (string name in new[] { "", "jobs", "pending" })
            {
                string directory = Path.Combine(location.Root, name);
                string label = name == "" ? "佇列根目錄" : name;
                string probe = Path.Combine(directory, ".access-" + Guid.NewGuid().ToString("N") + ".tmp");
                probes.Add(probe);
                stage = "建立及讀回 " + label + " 測試檔";
                string value = Guid.NewGuid().ToString("N");
                using (FileStream file = new FileStream(probe, FileMode.CreateNew, FileAccess.Write, FileShare.None))
                using (StreamWriter writer = new StreamWriter(file)) writer.Write(value);
                if (File.ReadAllText(probe) != value) throw new InvalidDataException("測試檔讀回不一致。");
                passed.Add(stage);
                stage = "原子覆寫 " + label + " 測試檔";
                JobStore.SaveAtomic(probe, new XDocument(new XElement("accessProbe", value)));
                if ((string)XDocument.Load(probe).Root != value) throw new InvalidDataException("覆寫測試檔讀回不一致。");
                passed.Add(stage);
                stage = "刪除 " + label + " 測試檔";
                File.Delete(probe); probes.Remove(probe); passed.Add(stage);
            }
        }
        catch (Exception error)
        {
            code = FileDropApi.ErrorCode(error); message = stage + "失敗（" + code + "）。";
        }
        finally
        {
            foreach (string probe in probes)
                try { File.Delete(probe); } catch (Exception error) { cleanupErrors.Add("測試檔清理失敗（" + FileDropApi.ErrorCode(error) + "）。"); }
        }
        return new { version = "5.2", login = context.User.Identity.Name, fileIdentity = Identity(), pathMode = location.Mode,
            workerState = workerState, passed = passed, code = code, message = message, cleanup = cleanupErrors };
    }
}
// This API inherits /PoC authentication and uses the same worker file format.
public sealed class FileDropApi : IHttpHandler, IRequiresSessionState
{
    public bool IsReusable { get { return false; } }
    private static void Json(HttpContext context, object value, int status)
    {
        context.Response.StatusCode = status;
        context.Response.ContentType = "application/json; charset=utf-8";
        context.Response.Write(new JavaScriptSerializer { MaxJsonLength = Int32.MaxValue }.Serialize(value));
    }
    public static string ErrorCode(Exception error)
    {
        if (error is JobOwnerMismatchException) return "JOB_OWNER_MISMATCH";
        if (error is UnauthorizedAccessException) return "QUEUE_ACCESS_DENIED";
        Win32Exception native = error as Win32Exception;
        if (native != null) return native.NativeErrorCode == 5 ? "QUEUE_ACCESS_DENIED" : "WIN32_" + native.NativeErrorCode;
        if (error is FileNotFoundException || error is DirectoryNotFoundException) return "QUEUE_FILE_NOT_FOUND";
        if (error is System.Security.SecurityException) return "HOST_SECURITY_RESTRICTION";
        if (error is IOException) return "QUEUE_IO_ERROR";
        return error.GetType().Name;
    }
    private static bool DualReady(HttpContext context, JobStore store)
    {
        try
        {
            using (FileStream stream = new FileStream(Path.Combine(store.Root, "heartbeat.xml"), FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete))
            {
                XElement root = XDocument.Load(stream).Root; Version version;
                return (string)root.Element("owner") == Routing.OwnerKey(context.User.Identity.Name) &&
                    (string)root.Element("charts") == "uva,matching" && (string)root.Element("captureContent") == "chart" &&
                    Version.TryParse((string)root.Element("toolVersion"), out version) && version >= new Version(5, 2) && store.IsOnline();
            }
        }
        catch (IOException) { return false; }
        catch (UnauthorizedAccessException) { return false; }
        catch (System.Xml.XmlException) { return false; }
    }
    private static object PersonalHealth(HttpContext context, QueueLocation location, JobStore store)
    {
        string machine = "", efdc = "", tool = "", workerOwner = "";
        try
        {
            using (FileStream stream = new FileStream(Path.Combine(location.Root, "heartbeat.xml"), FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete))
            {
                XElement worker = XDocument.Load(stream).Root;
                workerOwner = (string)worker.Element("owner") ?? "";
                machine = (string)worker.Element("machine") ?? ""; efdc = (string)worker.Element("efdcVersion") ?? ""; tool = (string)worker.Element("toolVersion") ?? "";
            }
        }
        catch (IOException) { }
        catch (UnauthorizedAccessException) { }
        bool sameOwner = workerOwner == Routing.OwnerKey(context.User.Identity.Name);
        return new { online = sameOwner && store.IsOnline(), login = context.User.Identity.Name,
            requiresUpdate = sameOwner && store.IsOnline() && !DualReady(context, store),
            machine = sameOwner ? machine : "", efdcVersion = sameOwner ? efdc : "", toolVersion = sameOwner ? tool : "", pathMode = location.Mode, version = "5.2" };
    }
    private static object View(ChartJob job, bool online)
    {
        return new { id = job.Id, chartId = job.ChartId, state = job.State, phase = job.Phase, error = job.Error,
            createdUtc = job.CreatedUtc.ToString("o"), updatedUtc = job.UpdatedUtc.ToString("o"), workerOnline = online,
            progressAgeSeconds = Math.Max(0, (DateTime.UtcNow - job.UpdatedUtc).TotalSeconds) };
    }
    private static bool TokenValid(HttpContext context)
    { return context.Session != null && !String.IsNullOrEmpty(context.Session["QueueToken"] as string) && context.Request.Form["token"] == (string)context.Session["QueueToken"]; }
    public void ProcessRequest(HttpContext context)
    {
        context.Response.TrySkipIisCustomErrors = true;
        System.Reflection.PropertyInfo suppress = typeof(HttpResponse).GetProperty("SuppressFormsAuthenticationRedirect");
        if (suppress != null) suppress.SetValue(context.Response, true, null);
        context.Response.Cache.SetCacheability(HttpCacheability.NoCache); context.Response.Cache.SetNoStore();
        string stage = "檢查登入";
        try
        {
            if (context.User == null || context.User.Identity == null || !context.User.Identity.IsAuthenticated)
            { Json(context, new { error = "目前 /PoC 未提供登入身分，請先透過既有網站登入，再回到此頁。", code = "LOGIN_REQUIRED" }, 401); return; }
            string action = context.Request.QueryString["action"] ?? "";
            if (action != "create" && action != "health" && action != "status" && action != "image" && action != "diagnostics" && action != "download" && action != "alarms" && action != "settings" && action != "saveSettings" && action != "dbDiagnostics")
            { Json(context, new { error = "不支援的操作。" }, 400); return; }
            bool writes = action == "create" || action == "diagnostics" || action == "saveSettings" || action == "dbDiagnostics";
            if (context.Request.HttpMethod != (writes ? "POST" : "GET"))
            { Json(context, new { error = "不支援的操作。" }, 405); return; }
            if (writes && !TokenValid(context))
            { Json(context, new { error = "頁面已過期，請重新整理後再試。", code = "TOKEN_INVALID" }, 403); return; }
            if (action == "download")
            {
                string file = Path.Combine(Path.GetDirectoryName(context.Request.PhysicalPath), "eFDC-PersonalWorker-5.2.zip");
                if (!File.Exists(file)) { Json(context, new { error = "下載套件尚未部署，請確認 ZIP 與此 ASPX 放在同一資料夾。" }, 404); return; }
                context.Response.ContentType = "application/zip";
                context.Response.AddHeader("Content-Disposition", "attachment; filename=eFDC-PersonalWorker-5.2.zip");
                context.Response.AddHeader("X-Content-Type-Options", "nosniff");
                context.Response.TransmitFile(file); return;
            }
            if (action == "dbDiagnostics") { Json(context, AlarmData.Diagnose(), 200); return; }
            stage = "解析佇列位置";
            QueueLocation location = QueueLocation.Resolve(context, QueueDataRoot);
            if (action == "diagnostics") { Json(context, QueueLocation.Diagnose(context, location), 200); return; }
            JobStore store = new JobStore(location.Root);
            string owner = JobStore.OwnerKey(context.User.Identity.Name);
            if (action == "settings" || action == "saveSettings")
            {
                stage = "讀寫 TOOL_NAME 設定";
                if (action == "saveSettings") AlarmData.SavePatterns(store, context.Request.Form["patterns"]);
                ConnectionStringSettings connection = ConfigurationManager.ConnectionStrings["AppDb"];
                Json(context, new { patterns = AlarmData.LoadPatterns(store.Root), today = AlarmData.Today.ToString("yyyy-MM-dd"),
                    connectionName = "AppDb", targetDatabase = AlarmData.DatabaseName, dbRevision = AlarmData.DbRevision,
                    connectionConfigured = connection != null && !String.IsNullOrWhiteSpace(connection.ConnectionString) }, 200); return;
            }
            if (action == "alarms")
            {
                stage = "讀取 Alarm 資料庫";
                string date = AlarmData.Day(context.Request.QueryString["date"]).ToString("yyyy-MM-dd");
                string fab = AlarmData.Fab(context.Request.QueryString["fab"]);
                List<AlarmChartRow> rows = AlarmData.Get(store.Root, date, fab, null);
                Json(context, new { rows = rows.Take(AlarmData.MaxRows).ToArray(), truncated = rows.Count > AlarmData.MaxRows,
                    date = date, patterns = AlarmData.LoadPatterns(store.Root) }, 200); return;
            }
            if (action == "create")
            {
                string chartId = context.Request.Form["chartId"];
                if (!JobStore.ValidChart(chartId)) { Json(context, new { error = "Chart ID 格式錯誤。" }, 400); return; }
                stage = "確認 Chart ID 符合資料庫與 TOOL_NAME 條件";
                if (!AlarmData.Get(store.Root, context.Request.Form["date"], context.Request.Form["fab"], chartId).Any()) { Json(context, new { error = "沒有查詢此 Chart ID 的權限。" }, 403); return; }
                if (!DualReady(context, store)) { Json(context, new { error = "請先更新並啟動自己的 5.2 雙圖背景工具，再送出查詢。", code = "DUAL_TOOL_REQUIRED" }, 409); return; }
                stage = "初始化佇列目錄"; store.Initialize();
                stage = "建立查詢工作"; ChartJob created = store.Create(chartId, owner);
                stage = "讀取背景服務狀態";
                Json(context, View(created, store.IsOnline()), 202); return;
            }
            if (action == "health") { stage = "讀取背景服務狀態"; Json(context, PersonalHealth(context, location, store), 200); return; }
            string id = context.Request.QueryString["id"];
            if (!JobStore.ValidId(id)) { Json(context, new { error = "工作編號格式錯誤。" }, 400); return; }
            stage = "讀取工作檔及確認所有權";
            ChartJob job = store.ReadOwned(id, owner);
            if (action == "status") { Json(context, View(job, store.IsOnline()), 200); return; }
            if (job.State != "completed") { Json(context, new { error = "圖片尚未完成。" }, 409); return; }
            string kind = context.Request.QueryString["kind"] ?? "matching";
            if (kind != "uva" && kind != "matching") { Json(context, new { error = "圖片種類錯誤。" }, 400); return; }
            stage = "讀取結果圖片";
            context.Response.ContentType = "image/png";
            context.Response.AddHeader("X-Content-Type-Options", "nosniff");
            context.Response.TransmitFile(kind == "uva" ? Path.Combine(store.Root, "images", id + "-uva.png") : store.ImagePath(id));
        }
        catch (Exception error)
        {
            if (error is SqlException || error is ConfigurationErrorsException)
            {
                System.Diagnostics.Trace.TraceError(error.ToString());
                Json(context, AlarmData.Failure(error), 503); return;
            }
            string code = ErrorCode(error);
            if (code == "JOB_OWNER_MISMATCH") { Json(context, new { error = "目前登入帳號與建立工作的帳號不同，無法讀取這筆結果。", code = code, stage = stage }, 403); return; }
            if (code == "QUEUE_ACCESS_DENIED") { Json(context, new { error = "網站存取佇列被拒絕（" + stage + "）。請按「測試佇列存取」並回報診斷內容。", code = code, stage = stage }, 403); return; }
            if (code == "QUEUE_FILE_NOT_FOUND") { Json(context, new { error = "找不到工作檔或佇列目錄。", code = code, stage = stage }, 404); return; }
            if (error is ArgumentException) { Json(context, new { error = error.Message, code = code }, 400); return; }
            if (error is InvalidOperationException) { Json(context, new { error = "目前無法建立工作，請稍後再試。", code = code }, 409); return; }
            System.Diagnostics.Trace.TraceError(error.ToString());
            Json(context, new { error = "佇列操作失敗（" + stage + "，" + code + "）。請按「測試佇列存取」。", code = code, stage = stage }, 503);
        }
    }
}
public static class Routing
    {
        public static string LocalQueueBase(string pageDirectory, string configured)
        {
            DirectoryInfo page = new DirectoryInfo(Path.GetFullPath(pageDirectory));
            string candidate = null;
            if (String.Equals(page.Name, "Flow Optimization", StringComparison.OrdinalIgnoreCase) && page.Parent != null)
                candidate = Path.Combine(page.Parent.FullName, "eFDC", "WorkerData", "Personal");
            else if (String.Equals(page.Name, "web", StringComparison.OrdinalIgnoreCase) && page.Parent != null &&
                String.Equals(page.Parent.Name, "personal", StringComparison.OrdinalIgnoreCase) && page.Parent.Parent != null &&
                String.Equals(page.Parent.Parent.Name, "eFDC", StringComparison.OrdinalIgnoreCase))
                candidate = Path.Combine(page.Parent.Parent.FullName, "WorkerData", "Personal");
            // Reuse an existing local eFDC data directory; never create a new queue next to OCAP.
            if (candidate != null && !candidate.StartsWith(@"\\", StringComparison.Ordinal) && Directory.Exists(Path.GetDirectoryName(candidate)))
                return candidate;
            return configured;
        }
        public static string OwnerKey(string identity)
        {
            if (String.IsNullOrWhiteSpace(identity)) throw new ArgumentException("需要登入帳號。");
            using (SHA256 hash = SHA256.Create()) return BitConverter.ToString(hash.ComputeHash(Encoding.UTF8.GetBytes(identity.ToUpperInvariant()))).Replace("-", "");
        }
        public static string Queue(string root, string identity)
        {
            if (String.IsNullOrWhiteSpace(root) || !Path.IsPathRooted(root)) throw new ArgumentException("個人佇列基底必須為完整路徑。");
            return Path.Combine(Path.GetFullPath(root), "users", OwnerKey(identity));
        }
    }
</script>
<!DOCTYPE html>
<html lang="zh-Hant">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width,initial-scale=1" />
<title>Alarm FDC Charts</title>
<style>
:root{--bg:#eef2f7;--surface:#fff;--border:#dce3ee;--text:#1e293b;--muted:#64748b;--primary:#1d6fe2;--soft:#eaf3ff;--danger:#b91c1c;--mono:Consolas,"Courier New",monospace}
*{box-sizing:border-box}[hidden]{display:none!important}body{margin:0;background:var(--bg);color:var(--text);font:14px/1.55 "Microsoft JhengHei","Segoe UI",sans-serif}
header{background:linear-gradient(135deg,#164e9e,#1d6fe2 60%,#2b85f5);color:white;padding:14px 28px;display:flex;align-items:center;justify-content:space-between;gap:12px;flex-wrap:wrap}
h1{margin:0;font-size:20px;letter-spacing:.8px}header small{font-size:12px;font-weight:400;margin-left:10px;opacity:.85}.meta{font-size:12px;border:1px solid #ffffff50;background:#ffffff20;border-radius:20px;padding:4px 12px}
button,input,select,textarea{font:inherit}button,a{touch-action:manipulation}button{cursor:pointer}button:disabled{cursor:wait;opacity:.55}button:focus-visible,a:focus-visible{outline:3px solid #e6a900;outline-offset:3px}
.tabs-bar{background:white;border-bottom:1px solid var(--border)}#main-tabs{max-width:1600px;margin:auto;display:flex;align-items:stretch;gap:5px;padding:0 18px;overflow-x:auto}.tab-item{display:flex;white-space:nowrap;border-bottom:3px solid transparent}.tab-item.active{border-color:var(--primary);background:#f8fbff}.tab{border:0;background:transparent;color:var(--muted);padding:12px 18px;font-weight:600;white-space:nowrap}.active>.tab{color:var(--primary)}.tab-close{border:0;background:transparent;color:var(--muted);padding:4px 9px}.tab-close:hover{color:var(--danger);background:#fee2e2}#settings-tab-item{margin-left:auto}
.page{max-width:1600px;margin:18px auto 40px;padding:0 18px}.panel{background:white;border:1px solid var(--border);border-radius:14px;padding:18px 20px;margin-bottom:16px;box-shadow:0 1px 3px #0f172a0a}.panel h2{font-size:15px;margin:0 0 14px;padding-bottom:11px;border-bottom:1px solid #edf2f8}.toolbar{display:flex;align-items:center;gap:10px;flex-wrap:wrap}.toolbar label{font-size:13px;font-weight:600;color:#475569}
input,select,textarea{border:1px solid #c5d1e2;background:white;color:var(--text);border-radius:6px;padding:7px 10px}input[type=search]{min-width:240px;flex:1}input[type=date]{min-width:152px}.btn{border:1px solid #c5d1e2;border-radius:6px;padding:7px 14px;background:white;color:#334155;text-decoration:none;display:inline-block}.btn:hover{background:#f1f5f9}.btn.primary{background:var(--primary);border-color:var(--primary);color:white}.note{font-size:12px;color:var(--muted);margin:8px 0 0}.error{color:var(--danger)}.status{margin:10px 0 0;overflow-wrap:anywhere;min-height:22px}.health-dot{display:inline-block;width:8px;height:8px;background:#94a3b8;border-radius:50%;margin-right:6px}.health-dot.online{background:#16a34a}.health-dot.warn{background:#ca8a04}
.kpis{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:12px;margin:16px 0}.kpi{background:white;border:1px solid var(--border);border-radius:10px;padding:12px 18px}.kpi-label{color:var(--muted);font-size:12px}.kpi-value{font-size:24px;font-weight:700;color:#164e9e}.table-panel{padding:0;overflow:hidden}.table-head{padding:14px 20px;display:flex;justify-content:space-between;align-items:center;gap:12px;flex-wrap:wrap}.table-head h2{border:0;padding:0;margin:0}.table-wrap{overflow:auto;max-height:calc(100vh - 375px);min-height:220px}table{width:100%;border-collapse:collapse;font-size:12px;white-space:nowrap}th{position:sticky;top:0;background:#f1f5f9;color:#475569;text-align:left;font-weight:600;z-index:1}th,td{padding:10px 13px;border-bottom:1px solid #edf2f8}tbody tr:hover{background:#f5f9ff}.mono{font-family:var(--mono)}.query{border:0;background:transparent;color:#1d6fe2;text-decoration:underline;padding:0;font:inherit;font-weight:600}.pill{display:inline-block;padding:2px 8px;border-radius:4px;font-size:11px;background:#e0ecff;color:#1558b8}.pill.p58{background:#ede9fe;color:#6d28d9}.empty{padding:45px;text-align:center;color:var(--muted)}.count-note{padding:8px 20px;background:#fffbeb;color:#92400e;font-size:12px}
.detail-head{background:linear-gradient(135deg,#164e9e,#1d6fe2);color:white;border-radius:14px 14px 0 0;padding:16px 20px;display:flex;justify-content:space-between;align-items:center;gap:12px;flex-wrap:wrap}.detail-head h2{margin:0;font-size:18px}.detail-head p{margin:3px 0 0;font-size:12px;opacity:.9}.detail-body{background:#fbfcfe;border:1px solid var(--border);border-top:0;border-radius:0 0 14px 14px;padding:18px 20px 22px}.info-grid{display:grid;grid-template-columns:repeat(6,minmax(0,1fr));gap:13px 20px;padding:15px 18px;background:white;border:1px solid var(--border);border-radius:10px}.k{font-size:11px;color:var(--muted);margin-bottom:3px}.v{font-size:13px;overflow-wrap:anywhere;white-space:pre-wrap}.detail-grid{display:grid;grid-template-columns:1fr;gap:16px;margin-top:16px}.chart-card{margin:0;background:white;border:1px solid var(--border);border-radius:10px;overflow:hidden}.chart-card figcaption{font-size:14px;font-weight:700;padding:11px 16px;border-bottom:1px solid var(--border);background:#f8fafc}.chart-card figcaption small{font-weight:400;color:var(--muted);margin-left:8px}.image-wrap{padding:12px;overflow:auto;min-height:150px}.chart-card img{width:100%;height:auto;display:block}.placeholder{padding:40px 12px;text-align:center;color:var(--muted);font-size:13px}.job-status{padding:12px 0;white-space:pre-wrap}.job-id{font:11px var(--mono);color:var(--muted);overflow-wrap:anywhere}.unmapped{margin-top:16px;color:var(--muted);font-size:12px}.unmapped .info-grid{margin-top:10px;background:#f8fafc}.settings-form{max-width:650px}.settings-form label{display:block;font-weight:600;margin:12px 0 8px}.settings-form textarea{display:block;width:100%;min-height:175px;font-family:var(--mono);resize:vertical}.settings-example{padding:12px 15px;border-radius:8px;background:#f8fafc;color:#475569;font-size:13px;margin:14px 0}.help-block{margin-top:12px}.help-block summary{cursor:pointer;color:#475569;font-size:12px}pre{white-space:pre-wrap;overflow-wrap:anywhere;font-size:12px}
@media(min-width:1100px){.detail-grid{grid-template-columns:1fr 1fr}}@media(max-width:1050px){.info-grid{grid-template-columns:repeat(3,minmax(0,1fr))}}@media(max-width:650px){header{padding:14px 18px}header small{display:block;margin:3px 0 0}.page{padding:0 10px}.panel{padding:15px}.info-grid{grid-template-columns:repeat(2,minmax(0,1fr))}.kpis{grid-template-columns:repeat(2,minmax(0,1fr))}.toolbar{align-items:stretch}.toolbar input[type=search]{min-width:100%;width:100%}.table-wrap{max-height:65vh}.tab{padding:12px}.detail-body{padding:12px}.meta{max-width:100%;overflow-wrap:anywhere}}
</style>
</head>
<body>
<header><h1>Alarm FDC Charts <small>eFDC · UVA / Matching</small></h1><span class="meta"><%= Server.HtmlEncode(DeploymentStatus) %></span></header>
<nav class="tabs-bar" aria-label="主要分頁"><div id="main-tabs" role="tablist">
<div class="tab-item active" id="alarms-tab-item"><button type="button" class="tab" id="alarms-tab" role="tab" aria-selected="true" aria-controls="alarms-panel" data-panel="alarms-panel">Alarm</button></div>
<div class="tab-item" id="settings-tab-item"><button type="button" class="tab" id="settings-tab" role="tab" aria-selected="false" aria-controls="settings-panel" data-panel="settings-panel">⚙ 設定</button></div>
</div></nav>
<main class="page">
<input type="hidden" id="jobToken" value="<%= Server.HtmlEncode(Token) %>" />
<section id="alarms-panel" class="tab-panel" role="tabpanel" aria-labelledby="alarms-tab">
<div class="panel"><h2>Alarm 查詢</h2><form id="query-form" class="toolbar">
<label for="alarm-date">日期（START_TIME）</label><input id="alarm-date" type="date" required />
<label for="fab-filter">FAB</label><select id="fab-filter"><option value="">全部 P14 / P58</option><option>P14</option><option>P58</option></select>
<button class="btn primary" id="load-alarms" type="submit">查詢</button>
<input type="search" id="quick-filter" placeholder="快速篩選 Chart ID / 機台 / LOT / RECIPE…" aria-label="快速篩選列表" />
</form><p class="note" id="active-patterns">正在讀取 TOOL_NAME 設定…</p><p class="status" id="list-status" role="status" aria-live="polite">正在載入…</p></div>
<div class="kpis" aria-label="列表統計"><div class="kpi"><div class="kpi-label">Alarm 筆數</div><div class="kpi-value" id="count-all">—</div></div><div class="kpi"><div class="kpi-label">P14</div><div class="kpi-value" id="count-p14">—</div></div><div class="kpi"><div class="kpi-label">P58</div><div class="kpi-value" id="count-p58">—</div></div><div class="kpi"><div class="kpi-label">相異 Chart ID</div><div class="kpi-value" id="count-chart">—</div></div></div>
<div class="panel table-panel"><div class="table-head"><h2>Hold / Alarm Log</h2><span class="note">點 Chart_ID 開啟圖表明細分頁</span></div><div id="row-limit" class="count-note" hidden>結果超過 5,000 筆，目前僅顯示最新 5,000 筆；請縮小 TOOL_NAME 或 FAB 範圍。</div><div class="table-wrap"><table id="alarm-table"><thead><tr><th scope="col">START_TIME</th><th scope="col">Chart_ID</th><th scope="col">TOOL_NAME</th><th scope="col">RECIPE_NAME</th><th scope="col">LOT_ID</th><th scope="col">SLOT</th><th scope="col">Hold</th><th scope="col">Alarm</th><th scope="col">FAB</th><th scope="col">WINDOWN</th><th scope="col">Parameter</th><th scope="col">STATISTICS</th></tr></thead><tbody id="alarm-rows"></tbody></table><div id="empty-list" class="empty" hidden>此日期與 TOOL_NAME 條件沒有資料。</div></div></div>
</section>
<section id="settings-panel" class="tab-panel" role="tabpanel" aria-labelledby="settings-tab" hidden>
<p class="note" id="connection-status">資料庫連線設定：AppDb</p>
<div class="panel"><h2>資料庫診斷</h2><p class="note">使用 Web.config 的 AppDb 伺服器與帳密，查詢資料庫指定為 GPTDB_FDC。檢查連線、P14／P58 表格、所需欄位及查詢語法，不讀取 Alarm 資料列。</p><div class="toolbar"><button type="button" class="btn" id="database-test">測試資料庫連線</button><button type="button" class="btn" id="copy-database-test" disabled>複製資料庫診斷</button></div><pre id="database-result" role="status" hidden></pre></div>
<div class="panel"><h2>資料讀取設定</h2><form id="settings-form" class="settings-form"><label for="tool-patterns">TOOL_NAME 條件</label><textarea id="tool-patterns" spellcheck="false" placeholder="HKG%&#10;ABC%" maxlength="2020"></textarea><p class="note">每行一個條件，多個條件以 OR 比對；也可用逗號分隔。最多 20 個條件。</p><div class="settings-example"><code>HKG%</code>：HKG 開頭<br /><code>%HKG%</code>：任何位置包含 HKG<br /><code>%</code>：所有機台</div><button type="submit" class="btn primary" id="save-settings">儲存並套用</button><p id="settings-status" class="status" role="status"></p></form><p class="note">設定依目前網站登入帳號儲存，套用到 P14 與 P58 兩個資料來源。</p></div>
</section>
<div class="panel"><div class="toolbar"><span id="health" role="status"><span class="health-dot"></span>正在確認背景工具…</span><a class="btn" href="efdc-personal://start">啟動我的背景工具</a><a class="btn" id="download-tool" href="?action=download">下載個人背景工具</a></div><details class="help-block"><summary>安裝說明與佇列診斷</summary><p class="note">ZIP 請先「全部解壓縮」再執行 Install-Personal.cmd，安裝一次即可。背景查詢前請關閉一般桌面的 eFDC。圖表沿用本機 eFDC 的廠區與日期，請確認與本次查詢需求一致。</p><button type="button" class="btn" id="accessTest">測試佇列存取</button><pre id="accessResult" hidden></pre></details></div>
<div id="detail-panels"></div>
</main>
<script>
(function () {
    'use strict';
    var rows = [], details = new Map(), serial = 0, listSerial = 0;
    var columns = ['START_TIME','ChartId','TOOL_NAME','RECIPE_NAME','LOT_ID','SLOT','Hold','Alarm','FAB','WINDOWN','Parameter','STATISTICS'];
    function el(id) { return document.getElementById(id); }
    function node(tag, text, className) { var item = document.createElement(tag); if (text !== undefined) item.textContent = text; if (className) item.className = className; return item; }
    function endpoint(action, parameters) { var query = new URLSearchParams(parameters || {}); query.set('action', action); return location.pathname + '?' + query.toString(); }
    function request(action, parameters, data) {
        var options = {credentials:'same-origin',cache:'no-store'};
        if (data) { var form = new URLSearchParams(data); form.set('token',el('jobToken').value); options.method='POST'; options.headers={'Content-Type':'application/x-www-form-urlencoded'}; options.body=form.toString(); }
        return fetch(endpoint(action,parameters),options).then(function(response) { return response.text().then(function(raw) {
            var body; try { body=JSON.parse(raw); } catch(e) { var invalid=new Error('網站未回傳 JSON（HTTP '+response.status+'），請確認登入狀態及網站部署。'); invalid.status=response.status; throw invalid; }
            if (!response.ok) { var error=new Error(body.error || '查詢服務無法使用'); error.status=response.status; throw error; } return body;
        }); });
    }
    function show(id) {
        document.querySelectorAll('.tab-panel').forEach(function(panel) { panel.hidden=panel.id!==id; });
        document.querySelectorAll('#main-tabs [role=tab]').forEach(function(tab) { var active=tab.dataset.panel===id; tab.setAttribute('aria-selected',String(active)); tab.parentNode.classList.toggle('active',active); });
    }
    el('main-tabs').addEventListener('click',function(event) { var tab=event.target.closest('[role=tab]'); if(tab) show(tab.dataset.panel); });
    el('main-tabs').addEventListener('keydown',function(event) {
        if (['ArrowLeft','ArrowRight','Home','End'].indexOf(event.key)<0) return;
        var tabs=Array.from(document.querySelectorAll('#main-tabs [role=tab]')), index=tabs.indexOf(document.activeElement); if(index<0) return;
        event.preventDefault(); index=event.key==='Home'?0:event.key==='End'?tabs.length-1:(index+(event.key==='ArrowRight'?1:tabs.length-1))%tabs.length;
        tabs[index].focus(); show(tabs[index].dataset.panel);
    });
    function patterns(values) { el('tool-patterns').value=values.join('\n'); el('active-patterns').textContent='TOOL_NAME：'+values.join(' OR '); }
    function renderRows() {
        var search=el('quick-filter').value.trim().toLowerCase(), filtered=rows.filter(function(row) { return !search || columns.some(function(key) { return String(row[key] || '').toLowerCase().indexOf(search)>=0; }); });
        var fragment=document.createDocumentFragment(), unique=new Set();
        filtered.forEach(function(row) {
            unique.add(row.ChartId); var tr=node('tr');
            columns.forEach(function(key) {
                var td=node('td');
                if(key==='ChartId') { var button=node('button',row.ChartId,'query mono'); button.type='button'; button.addEventListener('click',function(){openDetail(row);}); td.appendChild(button); }
                else if(key==='FAB') td.appendChild(node('span',row.FAB,'pill '+(row.FAB==='P58'?'p58':'')));
                else { td.textContent=row[key] || '—'; if(['START_TIME','LOT_ID','SLOT'].indexOf(key)>=0) td.className='mono'; }
                if(key==='START_TIME') td.title=row.START_TIME_FULL || ''; tr.appendChild(td);
            }); fragment.appendChild(tr);
        });
        el('alarm-rows').replaceChildren(fragment); el('empty-list').textContent='此日期與 TOOL_NAME 條件沒有資料。'; el('empty-list').hidden=filtered.length>0;
        el('count-all').textContent=filtered.length; el('count-p14').textContent=filtered.filter(function(row){return row.FAB==='P14';}).length; el('count-p58').textContent=filtered.filter(function(row){return row.FAB==='P58';}).length; el('count-chart').textContent=unique.size;
    }
    function load() {
        if(!el('alarm-date').value) return;
        var current=++listSerial, date=el('alarm-date').value; el('load-alarms').disabled=true; el('list-status').className='status'; el('list-status').textContent='正在讀取 P14 / P58 Alarm 資料…';
        request('alarms',{date:date,fab:el('fab-filter').value}).then(function(body) {
            if(current!==listSerial) return; rows=body.rows; rows.forEach(function(row){row.queryDate=body.date;}); patterns(body.patterns); renderRows(); el('row-limit').hidden=!body.truncated;
            el('list-status').textContent=body.date+' · 已載入 '+rows.length+' 筆 · 更新時間 '+new Date().toLocaleTimeString('zh-TW',{hour12:false});
        }).catch(function(error){if(current!==listSerial)return;rows=[];renderRows();el('row-limit').hidden=true;el('empty-list').textContent='資料載入失敗，請查看上方錯誤後重新查詢。';el('list-status').textContent=error.message;el('list-status').className='status error';})
        .then(function(){if(current===listSerial)el('load-alarms').disabled=false;});
    }
    el('query-form').addEventListener('submit',function(event){event.preventDefault();load();}); el('quick-filter').addEventListener('input',renderRows);
    el('settings-form').addEventListener('submit',function(event) {
        event.preventDefault(); el('save-settings').disabled=true; el('settings-status').className='status'; el('settings-status').textContent='儲存中…';
        request('saveSettings',null,{patterns:el('tool-patterns').value}).then(function(body){patterns(body.patterns);el('settings-status').textContent='已儲存，條件已套用至 Alarm 列表。';load();})
        .catch(function(error){el('settings-status').textContent=error.message;el('settings-status').className='status error';}).then(function(){el('save-settings').disabled=false;});
    });
    function info(grid,label,value){var cell=node('div');cell.appendChild(node('div',label,'k'));cell.appendChild(node('div',value || '—','v'));grid.appendChild(cell);}
    function imageCard(title,subtitle){var figure=node('figure',undefined,'chart-card'),caption=node('figcaption',title),small=node('small',subtitle),wrap=node('div',undefined,'image-wrap'),placeholder=node('div','等待背景查詢完成…','placeholder'),image=node('img');caption.appendChild(small);figure.appendChild(caption);image.hidden=true;wrap.appendChild(placeholder);wrap.appendChild(image);figure.appendChild(wrap);return{figure:figure,image:image,placeholder:placeholder};}
    function openDetail(row) {
        var key=JSON.stringify([row.FAB,row.ChartId,row.START_TIME_FULL,row.LOT_ID,row.SLOT]); if(details.has(key)){show(details.get(key).panel.id);return;}
        var number=++serial,id='chart-panel-'+number,tabId='chart-tab-'+number,panel=node('section',undefined,'tab-panel'),item=node('div',undefined,'tab-item'),tab=node('button',row.ChartId+' · '+row.FAB,'tab'),close=node('button','×','tab-close');
        panel.id=id;panel.setAttribute('role','tabpanel');panel.setAttribute('aria-labelledby',tabId);tab.type='button';tab.id=tabId;tab.dataset.panel=id;tab.setAttribute('role','tab');tab.setAttribute('aria-controls',id);close.type='button';close.setAttribute('aria-label','關閉 '+row.ChartId+' 明細');item.appendChild(tab);item.appendChild(close);el('main-tabs').insertBefore(item,el('settings-tab-item'));
        var head=node('div',undefined,'detail-head'),heading=node('div'),title=node('h2',row.ChartId),subtitle=node('p',row.FAB+' · '+row.TOOL_NAME+' · '+row.START_TIME_FULL),retry=node('button','重新產生圖表','btn');retry.type='button';heading.appendChild(title);heading.appendChild(subtitle);head.appendChild(heading);head.appendChild(retry);panel.appendChild(head);
        var body=node('div',undefined,'detail-body'),grid=node('div',undefined,'info-grid');
        [['START_TIME',row.START_TIME_FULL],['CHART_ID / SEQ',row.ChartId],['Tool_name',row.TOOL_NAME],['RECIPE',row.RECIPE_NAME],['LOT',row.LOT_ID],['WAFER / SLOT',row.SLOT],['Hold / ACTION',row.Hold],['Alarm',row.Alarm],['FAB',row.FAB],['WINDOW',row.WINDOWN],['PARAMETER',row.Parameter],['STATISTICS',row.STATISTICS]].forEach(function(field){info(grid,field[0],field[1]);});body.appendChild(grid);
        var status=node('p','正在送出查詢…','status job-status'),jobId=node('p','','job-id'),charts=node('div',undefined,'detail-grid'),uva=imageCard('UVA',''),matching=imageCard('Matching','');status.setAttribute('role','status');charts.appendChild(uva.figure);charts.appendChild(matching.figure);body.appendChild(status);body.appendChild(jobId);body.appendChild(charts);
        var extra=node('details',undefined,'unmapped');extra.appendChild(node('summary','尚未對應的 OCAP 欄位'));var extraGrid=node('div',undefined,'info-grid');['TOOL_CAT','TOOL_SUB_CAT','Port','Measure_Tool','MEAN_VALUE','User','OCAP Notes Link','Wafer count'].forEach(function(label){info(extraGrid,label,'尚未對應');});extra.appendChild(extraGrid);body.appendChild(extra);body.appendChild(node('p','圖表由本機 eFDC 產生，沿用程式的廠區與日期設定。','note'));panel.appendChild(body);el('detail-panels').appendChild(panel);
        var state={panel:panel,status:status,jobId:jobId,uva:uva,matching:matching,retry:retry,closed:false,timer:null,busy:false};details.set(key,state);
        close.addEventListener('click',function(){state.closed=true;clearTimeout(state.timer);details.delete(key);var active=!panel.hidden;item.remove();panel.remove();if(active){show('alarms-panel');el('alarms-tab').focus();}});
        retry.addEventListener('click',function(){start(state,row);});show(id);start(state,row);
    }
    function start(state,row) {
        if(state.busy || state.closed)return;state.busy=true;state.retry.disabled=true;state.status.className='status job-status';state.status.textContent='正在送出查詢…';state.jobId.textContent='';clearTimeout(state.timer);
        [state.uva,state.matching].forEach(function(card){card.image.hidden=true;card.image.removeAttribute('src');card.placeholder.hidden=false;card.placeholder.textContent='等待背景查詢完成…';});
        request('create',null,{chartId:row.ChartId,date:row.queryDate,fab:row.FAB}).then(function(job){if(state.closed)return;state.jobId.textContent='工作編號：'+job.id;poll(state,job.id,Date.now());})
        .catch(function(error){if(!state.closed)failed(state,error.message);});
    }
    function failed(state,message){state.status.textContent=message;state.status.className='status job-status error';state.busy=false;state.retry.disabled=false;[state.uva,state.matching].forEach(function(card){card.placeholder.textContent='本次圖片尚未完成';});}
    function poll(state,id,started) {
        if(state.closed)return;
        request('status',{id:id}).then(function(job){
            if(state.closed)return;state.status.textContent=job.phase;
            if((job.state==='queued'||job.state==='running')&&!job.workerOnline)state.status.textContent='你的背景工具尚未連線，請點選「啟動我的背景工具」。';
            else if(job.state==='running'&&job.progressAgeSeconds>20)state.status.textContent=job.phase+'（超過 20 秒未回報新進度，請查看背景控制台）';
            if(job.state==='failed'){failed(state,job.phase+'：'+job.error);return;}
            if(job.state==='completed'){
                [['uva',state.uva],['matching',state.matching]].forEach(function(pair){var card=pair[1];card.image.alt=job.chartId+' 的 '+pair[0]+' 圖表';card.image.onload=function(){if(!state.closed){card.placeholder.hidden=true;card.image.hidden=false;}};card.image.onerror=function(){if(!state.closed){card.placeholder.textContent='圖片讀取失敗，請使用工作編號查看紀錄。';state.status.className='status job-status error';}};card.image.src=endpoint('image',{id:id,kind:pair[0]});});state.busy=false;state.retry.disabled=false;return;
            }
            if(Date.now()-started>30*60*1000){failed(state,'已達本頁等待上限，請以工作編號查看背景控制台。');return;}
            state.timer=setTimeout(function(){poll(state,id,started);},2000);
        }).catch(function(error){if(state.closed)return;state.status.textContent=error.message;state.status.className='status job-status error';if([401,403,404].indexOf(error.status)<0&&Date.now()-started<30*60*1000)state.timer=setTimeout(function(){poll(state,id,started);},5000);else failed(state,error.message);});
    }
    function health(){request('health').then(function(body){var text=body.online?(body.requiresUpdate?'請下載並安裝 5.2 背景工具':'背景工具在線：'+body.machine+' · eFDC '+body.efdcVersion):'我的背景工具尚未連線';el('health').replaceChildren(node('span','','health-dot '+(body.online?(body.requiresUpdate?'warn':'online'):'')),document.createTextNode(text));}).catch(function(error){el('health').textContent=error.message;});}
    el('accessTest').addEventListener('click',function(){var button=this,result=el('accessResult');button.disabled=true;result.hidden=false;result.textContent='正在測試佇列存取…';request('diagnostics',null,{}).then(function(body){result.textContent=JSON.stringify(body,null,2);}).catch(function(error){result.textContent=error.message;}).then(function(){button.disabled=false;});});
    el('database-test').addEventListener('click',function(){var button=this,result=el('database-result');button.disabled=true;el('copy-database-test').disabled=true;result.hidden=false;result.textContent='正在檢查 AppDb 與 GPTDB_FDC（不讀取資料列）…';request('dbDiagnostics',null,{}).then(function(body){result.textContent=JSON.stringify(body,null,2);el('copy-database-test').disabled=false;}).catch(function(error){result.textContent=error.message;}).then(function(){button.disabled=false;});});
    el('copy-database-test').addEventListener('click',function(){var text=el('database-result').textContent;if(navigator.clipboard&&window.isSecureContext){navigator.clipboard.writeText(text).catch(function(){selectDiagnostic();});}else selectDiagnostic();});
    function selectDiagnostic(){var selection=window.getSelection(),range=document.createRange();range.selectNodeContents(el('database-result'));selection.removeAllRanges();selection.addRange(range);try{if(!document.execCommand('copy'))throw new Error('copy');}catch(error){el('copy-database-test').textContent='已選取，請按 Ctrl+C';}}
    request('settings').then(function(body){patterns(body.patterns);el('connection-status').textContent='資料庫連線設定：AppDb（'+(body.connectionConfigured?'已找到既有設定':'尚未找到設定')+'） → '+(body.targetDatabase||'GPTDB_FDC')+' · '+(body.dbRevision||'');el('alarm-date').value=body.today;load();}).catch(function(error){el('list-status').textContent=error.message;el('list-status').className='status error';el('settings-status').textContent=error.message;});
    health();setInterval(health,10000);
})();
</script>
</body>
</html>
