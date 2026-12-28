using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.IO;
using System.Net;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading;
using System.Web;
using System.Web.Script.Serialization;
using System.Web.UI;

// No-auth home page + AI chat proxy + NPW weekly alarm data.
//
// Routes:
//   GET  EQ_NPW_all_dashboard.aspx            -> renders the page (no auth required)
//   POST EQ_NPW_all_dashboard.aspx?op=chat    -> proxy to LLM
//   GET  EQ_NPW_all_dashboard.aspx?op=data    -> generic TF2_NPW_CHART query
//   GET  EQ_NPW_all_dashboard.aspx?op=alarm   -> raw rows for the weekly alarm report
//   GET  EQ_NPW_all_dashboard.aspx?op=port    -> Port lookup for one day (cached, see CachedJson)
//   GET  EQ_NPW_all_dashboard.aspx?op=mapinfo -> SPC PRE/ADDER map + MeasurePU (cached)
//   GET  EQ_NPW_all_dashboard.aspx?op=profileimg -> SPC profile image (cached)
//   GET  EQ_NPW_all_dashboard.aspx?op=mapimg&u= -> same-origin copy of an SPC map image
//        add &nocache=1 to any of the three to force a live query
//
// NOTE: keep this file pure ASCII. Some servers compile .cs as Big5/CP950,
// which can eat the newline after a non-ASCII char and break compilation.
public partial class NPW_Alarm : Page
{
    // Source table: TF1 page -> TF1_NPW_CHART, otherwise TF2_NPW_CHART.
    // Decided by the requested page name so the same code serves both.
    protected string ChartTable
    {
        get
        {
            string p = (Request != null && Request.Path != null) ? Request.Path : "";
            return (p.IndexOf("TF1", StringComparison.OrdinalIgnoreCase) >= 0)
                ? "GPTDB_USPC.dbo.TF1_NPW_CHART"
                : "GPTDB_USPC.dbo.TF2_NPW_CHART";
        }
    }

    protected void Page_Load(object sender, EventArgs e)
    {
        string opStr = Request.QueryString["op"];
        if (string.Equals(opStr, "chat", StringComparison.OrdinalIgnoreCase))
        {
            Response.ContentType = "application/json; charset=utf-8";
            Response.Cache.SetCacheability(HttpCacheability.NoCache);
            try { HandleChat(); }
            catch (Exception ex)
            {
                Response.StatusCode = 500;
                Response.Write("{\"ok\":false,\"error\":\"" + JsonEscape(ex.Message) + "\"}");
            }
            Response.End();
            return;
        }
        if (string.Equals(opStr, "data", StringComparison.OrdinalIgnoreCase))
        {
            Response.ContentType = "application/json; charset=utf-8";
            Response.Cache.SetCacheability(HttpCacheability.NoCache);
            try { HandleData(); }
            catch (Exception ex)
            {
                Response.StatusCode = 500;
                Response.Write("{\"ok\":false,\"error\":\"" + JsonEscape(ex.Message) + "\"}");
            }
            Response.End();
            return;
        }
        if (string.Equals(opStr, "alarm", StringComparison.OrdinalIgnoreCase))
        {
            Response.ContentType = "application/json; charset=utf-8";
            Response.Cache.SetCacheability(HttpCacheability.NoCache);
            try { HandleAlarm(); }
            catch (Exception ex)
            {
                Response.StatusCode = 500;
                Response.Write("{\"ok\":false,\"error\":\"" + JsonEscape(ex.Message) + "\"}");
            }
            Response.End();
            return;
        }
        if (string.Equals(opStr, "port", StringComparison.OrdinalIgnoreCase) ||
            string.Equals(opStr, "mapinfo", StringComparison.OrdinalIgnoreCase))
        {
            Response.ContentType = "application/json; charset=utf-8";
            Response.Cache.SetCacheability(HttpCacheability.NoCache);
            try
            {
                if (string.Equals(opStr, "port", StringComparison.OrdinalIgnoreCase)) HandlePort();
                else HandleMapInfo();
            }
            catch (Exception ex)
            {
                Response.StatusCode = 500;
                Response.Write("{\"ok\":false,\"error\":\"" + JsonEscape(ex.Message) + "\"}");
            }
            Response.End();
            return;
        }
        if (string.Equals(opStr, "ocapdetail", StringComparison.OrdinalIgnoreCase) ||
            string.Equals(opStr, "wafercount", StringComparison.OrdinalIgnoreCase) ||
            string.Equals(opStr, "emst", StringComparison.OrdinalIgnoreCase))
        {
            Response.ContentType = "application/json; charset=utf-8";
            Response.Cache.SetCacheability(HttpCacheability.NoCache);
            try
            {
                if (string.Equals(opStr, "ocapdetail", StringComparison.OrdinalIgnoreCase)) HandleOcapDetail();
                else if (string.Equals(opStr, "wafercount", StringComparison.OrdinalIgnoreCase)) HandleWaferCount();
                else HandleEmst();
            }
            catch (Exception ex)
            {
                Response.StatusCode = 500;
                Response.Write("{\"ok\":false,\"error\":\"" + JsonEscape(ex.Message) + "\"}");
            }
            Response.End();
            return;
        }
        if (string.Equals(opStr, "chartdata", StringComparison.OrdinalIgnoreCase) ||
            string.Equals(opStr, "partpts", StringComparison.OrdinalIgnoreCase) ||
            string.Equals(opStr, "chartid", StringComparison.OrdinalIgnoreCase))
        {
            Response.ContentType = "application/json; charset=utf-8";
            Response.Cache.SetCacheability(HttpCacheability.NoCache);
            try
            {
                if (string.Equals(opStr, "chartdata", StringComparison.OrdinalIgnoreCase)) HandleChartData();
                else if (string.Equals(opStr, "partpts", StringComparison.OrdinalIgnoreCase)) HandlePartitionPoints();
                else HandleChartId();
            }
            catch (Exception ex)
            {
                Response.StatusCode = 500;
                Response.Write("{\"ok\":false,\"error\":\"" + JsonEscape(ex.Message) + "\"}");
            }
            Response.End();
            return;
        }
        if (string.Equals(opStr, "profileimg", StringComparison.OrdinalIgnoreCase))
        {
            Response.ContentType = "application/json; charset=utf-8";
            Response.Cache.SetCacheability(HttpCacheability.NoCache);
            try { HandleProfileImg(); }
            catch (Exception ex)
            {
                Response.StatusCode = 500;
                Response.Write("{\"ok\":false,\"error\":\"" + JsonEscape(ex.Message) + "\"}");
            }
            Response.End();
            return;
        }
        if (string.Equals(opStr, "mapimg", StringComparison.OrdinalIgnoreCase))
        {
            try { HandleMapImg(); }
            catch (Exception ex)
            {
                Response.Clear();
                Response.StatusCode = 502;
                Response.ContentType = "text/plain; charset=utf-8";
                Response.Write("mapimg failed: " + ex.Message);
            }
            Response.End();
            return;
        }
        if (string.Equals(opStr, "getchecks", StringComparison.OrdinalIgnoreCase))
        {
            Response.ContentType = "application/json; charset=utf-8";
            Response.Cache.SetCacheability(HttpCacheability.NoCache);
            try { HandleGetChecks(); }
            catch (Exception ex)
            {
                Response.StatusCode = 500;
                Response.Write("{\"ok\":false,\"error\":\"" + JsonEscape(ex.Message) + "\"}");
            }
            Response.End();
            return;
        }
        if (string.Equals(opStr, "savecheck", StringComparison.OrdinalIgnoreCase))
        {
            Response.ContentType = "application/json; charset=utf-8";
            Response.Cache.SetCacheability(HttpCacheability.NoCache);
            try { HandleSaveCheck(); }
            catch (Exception ex)
            {
                Response.StatusCode = 500;
                Response.Write("{\"ok\":false,\"error\":\"" + JsonEscape(ex.Message) + "\"}");
            }
            Response.End();
            return;
        }
        // Otherwise fall through to render the page.
    }

    // Whole-file reads and writes shared by every user (sched_checks.json, emst_data\*, cache\*) take no lock:
    // the new content goes to a private temp file first and is then swapped in, so a reader sees either the old or
    // the new file and nobody waits for somebody else's disk I/O.
    private const int FileSwapTries = 8;
    private static void WriteFileSwap(string path, byte[] data)
    {
        string tmp = path + "." + Guid.NewGuid().ToString("N") + ".tmp";
        try
        {
            File.WriteAllBytes(tmp, data);
            for (int i = 1; ; i++)
            {
                try
                {
                    if (File.Exists(path)) File.Replace(tmp, path, null); else File.Move(tmp, path);
                    return;
                }
                catch (IOException) { if (i >= FileSwapTries) throw; }                   // another request is swapping or reading it
                catch (UnauthorizedAccessException) { if (i >= FileSwapTries) throw; }   // reported while the old file is going away
                Thread.Sleep(20);
            }
        }
        finally { try { if (File.Exists(tmp)) File.Delete(tmp); } catch { } }
    }
    private static void WriteTextSwap(string path, string text) { WriteFileSwap(path, new UTF8Encoding(false).GetBytes(text ?? "")); }
    // null when the file does not exist
    private static string ReadTextShared(string path)
    {
        for (int i = 1; ; i++)
        {
            try
            {
                using (var fs = new FileStream(path, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete))
                using (var sr = new StreamReader(fs, Encoding.UTF8)) return sr.ReadToEnd();
            }
            catch (DirectoryNotFoundException) { return null; }
            catch (FileNotFoundException) { if (i >= 2) return null; }   // look twice: it may be in the middle of a swap
            catch (IOException) { if (i >= FileSwapTries) throw; }
            catch (UnauthorizedAccessException) { if (i >= FileSwapTries) throw; }
            Thread.Sleep(20);
        }
    }

    // Shared schedule checkbox state, stored in a JSON file next to this page
    // so all users see the same checks. File: sched_checks.json in the page folder.
    private static readonly object _schedLock = new object();
    private string SchedFile() { return Server.MapPath("sched_checks.json"); }

    private void HandleGetChecks()
    {
        string path = SchedFile();
        string json;
        try { json = ReadTextShared(path); } catch { json = null; }
        if (string.IsNullOrWhiteSpace(json)) json = "{}";
        Response.Write("{\"ok\":true,\"checks\":" + json + "}");
    }

    private void HandleSaveCheck()
    {
        string body;
        using (var sr = new StreamReader(Request.InputStream, Encoding.UTF8)) body = sr.ReadToEnd();
        var ser = new JavaScriptSerializer { MaxJsonLength = int.MaxValue };
        Dictionary<string, object> req;
        try { req = ser.Deserialize<Dictionary<string, object>>(body) ?? new Dictionary<string, object>(); }
        catch { req = new Dictionary<string, object>(); }

        object ko, co, bo;
        req.TryGetValue("key", out ko);
        req.TryGetValue("checked", out co);
        req.TryGetValue("by", out bo);
        string key = ko == null ? null : Convert.ToString(ko);
        bool isChecked = co != null && (co is bool ? (bool)co : (Convert.ToString(co) == "true" || Convert.ToString(co) == "1"));
        string by = bo == null ? "" : Convert.ToString(bo).Trim();
        if (by.Length > 40) by = by.Substring(0, 40);
        if (string.IsNullOrEmpty(key))
        {
            Response.Write("{\"ok\":false,\"error\":\"key required\"}");
            return;
        }

        string path = SchedFile();
        string at = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
        // This lock has to stay: read, change one key, write back. Without it two people ticking at the same time
        // would lose one of the ticks. Only saves wait here, reading does not.
        lock (_schedLock)
        {
            // a read error is reported and nothing is saved: starting over from an empty map would wipe everybody's ticks
            string t = ReadTextShared(path);
            Dictionary<string, object> map = null;
            try { if (!string.IsNullOrWhiteSpace(t)) map = ser.Deserialize<Dictionary<string, object>>(t); }
            catch { map = null; }
            if (map == null) map = new Dictionary<string, object>();

            if (isChecked) map[key] = new Dictionary<string, object> { { "by", by }, { "at", at } };
            else map.Remove(key);
            WriteTextSwap(path, ser.Serialize(map));   // swapped in, so readers need no lock
        }
        Response.Write("{\"ok\":true,\"at\":\"" + at + "\"}");
    }

    // ISO week number (for the W## label).
    private static int IsoWeek(DateTime d)
    {
        var cal = System.Globalization.CultureInfo.InvariantCulture.Calendar;
        DayOfWeek day = cal.GetDayOfWeek(d);
        if (day >= DayOfWeek.Monday && day <= DayOfWeek.Wednesday) d = d.AddDays(3);
        return cal.GetWeekOfYear(d, System.Globalization.CalendarWeekRule.FirstFourDayWeek, DayOfWeek.Monday);
    }

    // Raw weekly rows for the NPW alarm report. ?date=YYYY-MM-DD (any day in the
    // week, defaults to today). The browser does the aggregation, mirroring the
    // original TF2_NPW.html tool. Rules:
    //   - week range: Tuesday..Monday (bucketed by UPDATE_TIME)
    //   - ADDER / NON-ADDER: CHART_TYPE 'C-C' / 'XBAR'
    //   - Entity: PROCESSUNIT prefix before '-' (only NISACVD / SACVD shown)
    //   - CHART_DESC: Engineering charts are included (no CHART_DESC filter)
    //   - MONITOR_TYPE: all types included (shown as a column on the client)
    //   - Alarm: ALARM_COUNT >= 1 (decided on the client)
    // The SQL pre-filters only drop rows the client would discard anyway, so it
    // does not change results, it only shrinks the payload.
    private void HandleAlarm()
    {
        DateTime refDate;
        if (!DateTime.TryParse(Request.QueryString["date"], out refDate)) refDate = DateTime.Today;
        // week start = most recent Tuesday on or before refDate
        // Daily range: the report now covers the picked single day (was weekly).
        DateTime weekStart = refDate.Date;                  // picked day
        DateTime weekEndExcl = weekStart.AddDays(1);        // next day (exclusive)
        DateTime weekEnd = weekStart;                       // same day

        var days = new List<string>();
        days.Add(weekStart.ToString("yyyy-MM-dd"));

        string sql =
            "SELECT PROCESSUNIT, CONVERT(varchar(10), UPDATE_TIME, 23) AS UPDATE_TIME, " +
            "CONVERT(varchar(19), UPDATE_TIME, 120) AS UPDATE_TS, " +
            "MONITOR_TYPE, CHART_TYPE, CHART_NAME, CHART_ID, CHART_SEQ, CHART_DESC, ALARM_COUNT, MEASUREPU, MEAN_VALUE, WAFER, PARAMETER, " +
            "LOT, RECIPE " +
            "FROM " + ChartTable + " WITH (NOLOCK) " +
            "WHERE UPDATE_TIME >= @p0 AND UPDATE_TIME < @p1 " +
            "AND CHART_TYPE IN ('C-C','XBAR') " +
            "AND (PROCESSUNIT LIKE 'NISACVD%' OR PROCESSUNIT LIKE 'SACVD%')";
        var rows = QueryRows(sql, weekStart, weekEndExcl);

        // Alarm points of the four days before the picked day (few columns).
        // A routine test never repeats on the next day, so the client treats
        // every point within 36 hours after an alarm on the same chart as a
        // retest and leaves it out of the table and the counts; it needs the
        // earlier alarms to see whether a point of the picked day is one.
        string prevSql =
            "SELECT CHART_ID, CHART_SEQ, CHART_NAME, PROCESSUNIT, CONVERT(varchar(19), UPDATE_TIME, 120) AS UPDATE_TS, MONITOR_TYPE, ALARM_COUNT " +
            "FROM " + ChartTable + " WITH (NOLOCK) " +
            "WHERE UPDATE_TIME >= @p0 AND UPDATE_TIME < @p1 " +
            "AND ALARM_COUNT >= 1 " +
            "AND CHART_TYPE IN ('C-C','XBAR') " +
            "AND (PROCESSUNIT LIKE 'NISACVD%' OR PROCESSUNIT LIKE 'SACVD%')";
        var prevRows = QueryRows(prevSql, weekStart.AddDays(-4), weekStart);

        var ser = new JavaScriptSerializer { MaxJsonLength = int.MaxValue };
        Response.Write(ser.Serialize(new Dictionary<string, object> {
            { "ok", true },
            { "prevRows", prevRows },
            { "week", new Dictionary<string, object> {
                { "label", weekStart.ToString("yyyy-MM-dd") },
                { "start", weekStart.ToString("yyyy-MM-dd") },
                { "end", weekEnd.ToString("yyyy-MM-dd") },
                { "days", days }
            }},
            { "rows", rows }
        }));
    }

    // Port lookup for the weekly alarm rows. ?date=YYYY-MM-DD (same week rule as
    // HandleAlarm). Called by the client in the background AFTER the page has
    // rendered, so the slow cross-DB join never blocks the initial load.
    // Links [MESI_DB].[dbo].[ews_lothist] by LOT -> LOTID (trailing '_ADD'
    // stripped) and the NEAREST EWS record around the NPW row's LASTDATATMST
    // (measurement data timestamp), TOP 1 ordered by absolute time distance.
    // Direction differs per block: ADDER (C-C) only accepts records BEFORE
    // LASTDATATMST (the scan produced the data), while NON-ADDER (XBAR) accepts
    // either side within +/- 7 days -- its lots may pass EWS only after the
    // thickness measurement, so a strictly-preceding rule found nothing.
    // A same-day (or fixed N-hour) match was too wide -- one lot scanned
    // several times pulled in duplicate ports; nearest-single-record avoids
    // both the duplicates and an arbitrary cut-off.
    // The RECIPE LIKE PPID + '%' condition (RECIPE may carry an extra suffix)
    // applies to ADDER (C-C) rows only; NON-ADDER (XBAR) matches by LOTID +
    // time window alone, since its RECIPE naming does not line up with ews
    // PPIDs. Because the two block types can thus yield different port sets
    // for the same lot+day, each result row carries BLK ('A'/'N') and the
    // client keys its lookup by LOT+day+BLK. Perf notes:
    //   - TOP 1 + ORDER BY JPTIME DESC over an index on (LOTID, JPTIME) is a
    //     seek plus a single backward row, so the per-row APPLY stays cheap;
    //   - a 7-day floor on JPTIME bounds the backward search range (pure search
    //     bound, does not change the nearest-preceding semantics in practice);
    //   - the whole query still runs once per week load, in the background,
    //     and is kicked off only AFTER the main table has rendered.
    // Returns { ok, rows: [ { LOT, UPDATE_TIME, PORTID }, ... ] }; the client
    // groups PORTIDs per LOT+day and fills the Port column in place.
    // ===== Shared result cache (memory + JSON file, no scheduler needed) =====
    //
    // The slow lookups (Port cross-db query, SPC map info / profile page
    // scraping) return the same answer for everyone, so the first request
    // that succeeds stores the JSON under cache/<kind>/<key>.json (and in
    // HttpRuntime.Cache); later requests from any user are served from there.
    //   - fresh window per kind (see callers); after that the stale copy is
    //     still returned immediately and ONE background refresh is started
    //   - a per-key lock makes concurrent first requests wait for one query
    //     instead of all hitting the DB / SPC site
    //   - ?nocache=1 forces a live query and overwrites the cache
    //   - responses get "cached":true/false, "cachedAt", "stale" prepended
    // Files survive app-pool recycles; folder hidden by web.config hiddenSegments.
    private const string CacheFolder = "cache";
    private static readonly object _cacheLocksGate = new object();
    private static readonly Dictionary<string, object> _cacheLocks = new Dictionary<string, object>();
    private static readonly HashSet<string> _cacheRefreshing = new HashSet<string>();

    private sealed class CacheHit
    {
        public string Json;
        public DateTime At;
    }

    private static object CacheLockFor(string id)
    {
        lock (_cacheLocksGate)
        {
            object o;
            if (!_cacheLocks.TryGetValue(id, out o)) { o = new object(); _cacheLocks[id] = o; }
            return o;
        }
    }

    private static string CacheSafeKey(string key)
    {
        string s = Regex.Replace(key ?? "", "[^0-9A-Za-z_.-]", "_");
        return s.Length > 150 ? s.Substring(0, 150) : s;
    }

    private static CacheHit CacheRead(string folder, string kind, string key)
    {
        string id = "npwcache|" + kind + "|" + key;
        CacheHit hit = HttpRuntime.Cache[id] as CacheHit;
        if (hit != null) return hit;
        try
        {
            string path = Path.Combine(Path.Combine(folder, kind), CacheSafeKey(key) + ".json");
            string json = ReadTextShared(path);
            if (string.IsNullOrEmpty(json)) return null;
            hit = new CacheHit { Json = json, At = File.GetLastWriteTime(path) };
            HttpRuntime.Cache.Insert(id, hit, null, DateTime.Now.AddHours(12), System.Web.Caching.Cache.NoSlidingExpiration);
            return hit;
        }
        catch { return null; }
    }

    private static CacheHit CacheWrite(string folder, string kind, string key, string json)
    {
        var hit = new CacheHit { Json = json, At = DateTime.Now };
        HttpRuntime.Cache.Insert("npwcache|" + kind + "|" + key, hit, null, DateTime.Now.AddHours(12), System.Web.Caching.Cache.NoSlidingExpiration);
        try
        {
            string dir = Path.Combine(folder, kind);
            Directory.CreateDirectory(dir);
            string path = Path.Combine(dir, CacheSafeKey(key) + ".json");
            WriteTextSwap(path, json);
        }
        catch { /* memory copy still serves this process */ }
        return hit;
    }

    // produce() must not touch Request/Response/Server (it may run on a
    // background thread); capture what it needs before calling this.
    // freshFor(json) decides how long a produced result stays fresh, so
    // callers can keep "nothing found" results short and real hits long.
    private static string CachedJson(string folder, string kind, string key, bool bypass,
        Func<string> produce, Func<string, TimeSpan> freshFor)
    {
        string id = kind + "|" + key;
        CacheHit hit = bypass ? null : CacheRead(folder, kind, key);
        if (hit != null)
        {
            bool stale = (DateTime.Now - hit.At) > freshFor(hit.Json);
            if (stale) CacheRefreshInBackground(folder, kind, key, id, produce);
            return CacheDecorate(hit, true, stale);
        }
        // Per-key lock on purpose: only callers asking for the SAME uncached item wait, and they then share one
        // DB / SPC query instead of each sending their own. Cached and stale answers were returned above, no lock.
        lock (CacheLockFor(id))
        {
            if (!bypass)
            {
                hit = CacheRead(folder, kind, key);   // another request just filled it
                if (hit != null) return CacheDecorate(hit, true, false);
            }
            string json = produce();
            hit = CacheWrite(folder, kind, key, json);
            return CacheDecorate(hit, false, false);
        }
    }

    private static void CacheRefreshInBackground(string folder, string kind, string key, string id, Func<string> produce)
    {
        lock (_cacheRefreshing)
        {
            if (_cacheRefreshing.Contains(id)) return;
            _cacheRefreshing.Add(id);
        }
        ThreadPool.QueueUserWorkItem(delegate
        {
            try
            {
                // no lock: _cacheRefreshing already allows one refresh per key, and the file is swapped in whole
                CacheWrite(folder, kind, key, produce());
            }
            catch { /* keep serving the stale copy */ }
            finally { lock (_cacheRefreshing) _cacheRefreshing.Remove(id); }
        });
    }

    // Prepend cache meta to a JSON object body ("{...}" -> "{"cached":..,...}").
    private static string CacheDecorate(CacheHit hit, bool cached, bool stale)
    {
        string body = (hit.Json ?? "").Trim();
        string meta = "\"cached\":" + (cached ? "true" : "false") +
                      ",\"cachedAt\":\"" + hit.At.ToString("yyyy-MM-dd HH:mm:ss") + "\"" +
                      ",\"stale\":" + (stale ? "true" : "false");
        if (!body.StartsWith("{")) return "{" + meta + ",\"data\":" + body + "}";
        string rest = body.Substring(1).TrimStart();
        return "{" + meta + (rest.StartsWith("}") ? "" : ",") + rest;
    }

    private bool NoCacheRequested()
    {
        string v = Request.QueryString["nocache"];
        return v != null && v != "0" && !string.Equals(v, "false", StringComparison.OrdinalIgnoreCase);
    }

    // Port rows for one day. Fresh 15 min for today and the last 7 days (EWS
    // records for NON-ADDER may arrive up to 7 days after the alarm), 7 days
    // for older dates; a stale copy is still served while one refresh runs.
    private void HandlePort()
    {
        DateTime refDate;
        if (!DateTime.TryParse(Request.QueryString["date"], out refDate)) refDate = DateTime.Today;
        // Daily range: matches HandleAlarm (single picked day).
        DateTime weekStart = refDate.Date;
        DateTime weekEndExcl = weekStart.AddDays(1);
        string table = ChartTable;                       // reads Request; capture for the closure
        string folder = Server.MapPath(CacheFolder);
        // "_v2": Engineering charts included since this version; older cache files are ignored.
        string key = weekStart.ToString("yyyy-MM-dd") + (table.IndexOf("TF1", StringComparison.OrdinalIgnoreCase) >= 0 ? "_TF1" : "") + "_v2";
        bool recent = weekStart >= DateTime.Today.AddDays(-7);
        TimeSpan fresh = recent ? TimeSpan.FromMinutes(15) : TimeSpan.FromDays(7);

        string json = CachedJson(folder, "port", key, NoCacheRequested(),
            delegate { return QueryPortJson(table, weekStart, weekEndExcl); },
            delegate(string j) { return fresh; });
        Response.Write(json);
    }

    private static string QueryPortJson(string table, DateTime weekStart, DateTime weekEndExcl)
    {
        string sql =
            "SELECT DISTINCT c.LOT, CONVERT(varchar(10), c.UPDATE_TIME, 23) AS UPDATE_TIME, lh.PORTID, " +
            "CASE WHEN c.CHART_TYPE = 'C-C' THEN 'A' ELSE 'N' END AS BLK " +
            "FROM " + table + " c WITH (NOLOCK) " +
            "CROSS APPLY (SELECT TOP 1 h.PORTID FROM [MESI_DB].[dbo].[ews_lothist] h WITH (NOLOCK) " +
            "WHERE h.LOTID = CASE WHEN RIGHT(c.LOT,4)='_ADD' THEN LEFT(c.LOT, LEN(c.LOT)-4) ELSE c.LOT END " +
            "AND (c.CHART_TYPE = 'XBAR' OR c.RECIPE LIKE h.PPID + '%') " +
            "AND h.JPTIME >= DATEADD(day, -7, c.LASTDATATMST) " +
            "AND h.JPTIME <= CASE WHEN c.CHART_TYPE = 'C-C' THEN c.LASTDATATMST ELSE DATEADD(day, 7, c.LASTDATATMST) END " +
            "AND h.PORTID IS NOT NULL " +
            "ORDER BY ABS(DATEDIFF(second, h.JPTIME, c.LASTDATATMST))) lh " +
            "WHERE c.UPDATE_TIME >= @p0 AND c.UPDATE_TIME < @p1 " +
            "AND (c.ALARM_COUNT >= 1 OR c.MONITOR_TYPE = 'DOWN') AND c.LOT IS NOT NULL AND c.LASTDATATMST IS NOT NULL " +
            "AND (c.CHART_TYPE = 'XBAR' OR c.RECIPE IS NOT NULL) " +
            "AND c.CHART_TYPE IN ('C-C','XBAR') " +
            "AND (c.PROCESSUNIT LIKE 'NISACVD%' OR c.PROCESSUNIT LIKE 'SACVD%')";
        var rows = QueryRows(sql, weekStart, weekEndExcl);

        var ser = new JavaScriptSerializer { MaxJsonLength = int.MaxValue };
        return ser.Serialize(new Dictionary<string, object> {
            { "ok", true }, { "rows", rows }
        });
    }

    // ===== SPC map info (PRE / ADDER map + MeasurePU), cached =====
    // Same scraping as TF2api/SpcMapInfoProxy.ashx, moved here so the result
    // can be cached: a chart point's maps never change, so a hit stays fresh
    // for 30 days; "nothing found" is retried after 10 minutes.
    //   GET ?op=mapinfo&site=12AP58&uchart_id=..&chart_seq=..&PointValue=..
    private void HandleMapInfo()
    {
        string site = Regex.Replace(Request.QueryString["site"] ?? "12AP58", "[^0-9A-Za-z]", "");
        if (!string.Equals(site, "12AP58", StringComparison.OrdinalIgnoreCase) &&
            !string.Equals(site, "12AP14", StringComparison.OrdinalIgnoreCase)) site = "12AP58";
        string uchartId = Regex.Replace(Request.QueryString["uchart_id"] ?? Request.QueryString["uchartId"] ?? "", "[^0-9]", "");
        string chartSeq = Regex.Replace(Request.QueryString["chart_seq"] ?? Request.QueryString["chartSeq"] ?? "", "[^0-9]", "");
        string pointValue = Regex.Replace(Request.QueryString["PointValue"] ?? Request.QueryString["pointValue"] ?? "10", "[^0-9.]", "");
        if (pointValue.Length == 0) pointValue = "10";
        if (uchartId.Length == 0 || chartSeq.Length == 0)
        {
            Response.StatusCode = 400;
            Response.Write("{\"ok\":false,\"error\":\"uchart_id/chart_seq required\"}");
            return;
        }
        string folder = Server.MapPath(CacheFolder);
        string key = site + "_" + uchartId + "_" + chartSeq + "_" + pointValue;
        string json = CachedJson(folder, "mapinfo", key, NoCacheRequested(),
            delegate { return ScrapeMapInfoJson(site, uchartId, chartSeq, pointValue); },
            delegate(string j) { return MapInfoFound(j) ? TimeSpan.FromDays(30) : TimeSpan.FromMinutes(10); });
        Response.Write(json);
    }

    private static bool MapInfoFound(string json)
    {
        if (json == null) return false;
        return Regex.IsMatch(json, "\"(adderMapImgUrl|preMapImgUrl|measurePU|imgUrl)\":\"[^\"]");
    }

    private static string ScrapeMapInfoJson(string site, string uchartId, string chartSeq, string pointValue)
    {
        string url = "http://10.10.101.170/Project1/_Blob_ShowImage_4WebResultLoop.asp" +
                     "?site=" + Uri.EscapeDataString(site) +
                     "&uchart_id=" + Uri.EscapeDataString(uchartId) +
                     "&chart_seq=" + Uri.EscapeDataString(chartSeq) +
                     "&PointValue=" + Uri.EscapeDataString(pointValue);
        string html = HttpGetText(url);
        var ser = new JavaScriptSerializer { MaxJsonLength = int.MaxValue };
        if (string.IsNullOrWhiteSpace(html))
            return ser.Serialize(new Dictionary<string, object> { { "ok", false }, { "error", "empty response" }, { "url", url } });

        string measurePU = null;
        var m1 = Regex.Match(html, @"MeasurePU\s*\([^)]*\)\s*:\s*=\s*<font[^>]*>\s*([^<\r\n]+)\s*</font>", RegexOptions.IgnoreCase);
        if (m1.Success) measurePU = HttpUtility.HtmlDecode(m1.Groups[1].Value.Trim());
        else
        {
            var m2 = Regex.Match(html, @"MeasurePU[^<]*<font[^>]*>\s*([^<\r\n]+)\s*</font>", RegexOptions.IgnoreCase);
            if (m2.Success) measurePU = HttpUtility.HtmlDecode(m2.Groups[1].Value.Trim());
        }
        // Keep only the last segment, e.g. "KLA-Tencor^SP5^CUSFSCAN-B06" -> "CUSFSCAN-B06"
        if (!string.IsNullOrWhiteSpace(measurePU) && measurePU.Contains("^"))
            measurePU = measurePU.Substring(measurePU.LastIndexOf('^') + 1).Trim();

        // All WaferMap imgs on the page, in order: PRE=0, POST=1, BASELINE=2, ADDER=3
        var waferIds = new List<string>();
        foreach (Match wm in Regex.Matches(html, @"_Blob_Single_WaferInfo\.asp\?WAFERINFOID=(\d+)", RegexOptions.IgnoreCase))
        {
            string wid = wm.Groups[1].Value;
            if (!waferIds.Contains(wid)) waferIds.Add(wid);
        }
        string preWaferInfoId = waferIds.Count >= 1 ? waferIds[0] : null;
        string adderWaferInfoId = waferIds.Count >= 4 ? waferIds[3] : null;
        if (string.IsNullOrWhiteSpace(adderWaferInfoId))
        {
            var ms = Regex.Match(html, @"Surfscan\s+WaferInfoID\s*:\s*=\s*<font[^>]*>\s*(\d+)\s*</font>", RegexOptions.IgnoreCase);
            if (ms.Success) adderWaferInfoId = ms.Groups[1].Value;
        }
        string baseImgUrl = "http://10.10.101.170/Project1/_Blob_Single_WaferInfo.asp?WAFERINFOID=";
        return ser.Serialize(new Dictionary<string, object> {
            { "ok", true }, { "site", site }, { "uchart_id", uchartId }, { "chart_seq", chartSeq }, { "PointValue", pointValue },
            { "measurePU", measurePU },
            { "adderWaferInfoId", adderWaferInfoId },
            { "adderMapImgUrl", string.IsNullOrWhiteSpace(adderWaferInfoId) ? null : baseImgUrl + Uri.EscapeDataString(adderWaferInfoId) },
            { "preWaferInfoId", preWaferInfoId },
            { "preMapImgUrl", string.IsNullOrWhiteSpace(preWaferInfoId) ? null : baseImgUrl + Uri.EscapeDataString(preWaferInfoId) },
            { "debug_waferIds", waferIds.ToArray() }, { "url", url }
        });
    }

    // ===== EMST detail popup (ported from OCAP.aspx, self-contained) =====
    //
    //   GET  ?op=ocapdetail&uchart_id=..&chart_seq=..
    //        OCAP record (NPW_OCAP_P56) joined with the chart row. Unlike
    //        OCAP.aspx this does NOT fail when there is no OCAP record: the chart
    //        row alone is returned with ocapFound=false so the EMST form still
    //        works for every alarm in the table.
    //   GET  ?op=wafercount&tool=SACVD-B06C&scope=CHAMBER|MF
    //        PM wafer count vs SPEC (same rules as OCAP / wafer_count site).
    //   GET  ?op=emst&uchart_id=..&chart_seq=..&date=YYYY-MM-DD -> { ok, exists, note, file }
    //   POST ?op=emst&uchart_id=..&chart_seq=..&date=YYYY-MM-DD body JSON -> { ok, note, file }
    //        All alarms of one day share one JSON file in emst_data/ next to
    //        this page: "YYYY-MM-DD EMST.json" = { date, notes: { "uid_seq": {...} } }.
    //        date = alarm date shown on the dashboard (defaults to today).
    //        A legacy per-alarm file "uid_seq.json" is still read as fallback.
    //        (Folder hidden from direct download by web.config hiddenSegments.)
    private const string OcapTable = "[GPTDB_USPC].[dbo].[NPW_OCAP_P56]";
    private const string UsageMeterTable = "[GPTDB_EAS].[dbo].[XSITEUSAGEMETER_P56]";
    private const string MeterTargetTable = "[GPTPoCDB].[dbo].[_MeterTarget_DB09]";
    private const string EmstFolder = "emst_data";
    private const int EmstMaxText = 4000;

    private static string DigitsOnly(string v)
    {
        if (v == null) return "";
        string s = Regex.Replace(v, "[^0-9]", "");
        return s.Length > 20 ? s.Substring(0, 20) : s;
    }

    private static string TextField(Dictionary<string, object> src, string key, int maxLength)
    {
        object v;
        if (src == null || !src.TryGetValue(key, out v) || v == null) return "";
        string s = Convert.ToString(v).Trim();
        return s.Length > maxLength ? s.Substring(0, maxLength) : s;
    }

    private void HandleOcapDetail()
    {
        string uid = DigitsOnly(Request.QueryString["uchart_id"]);
        string seq = DigitsOnly(Request.QueryString["chart_seq"]);
        if (uid.Length == 0 || seq.Length == 0)
        {
            Response.StatusCode = 400;
            Response.Write("{\"ok\":false,\"error\":\"uchart_id and chart_seq are required\"}");
            return;
        }

        // Times are converted to text in SQL so the JSON is human readable
        // (JavaScriptSerializer would otherwise emit \/Date(...)\/).
        string ocapSql =
            "SELECT TOP (1) o.UCHART_ID, o.CHART_SEQ, o.CHART_NAME, o.STATUS, " +
            "CONVERT(varchar(19), o.CREATE_TIME, 120) AS CREATE_TIME, o.OWNERDEPT, o.PROCESSINGUNIT, " +
            "o.PARAMETER, o.RECIPE, o.LOT, o.MEAS_EQUIPMENT, o.CHART_OWNER, o.X_VIOLATED_RULE, " +
            "o.HOLD_LOT_FLAG, o.HOLD_EQ_FLAG, o.CONTAINMENT_ACTION, o.CORRECTIVE_ACTION, o.ROOT_CAUSE, " +
            "c.PROCESSUNIT, c.CHART_TYPE, c.MONITOR_TYPE, c.MEAN_VALUE, c.WAFER, c.MEASUREPU, " +
            "CONVERT(varchar(19), c.UPDATE_TIME, 120) AS NPW_UPDATE_TIME, " +
            "CONVERT(varchar(19), c.LASTDATATMST, 120) AS LASTDATATMST " +
            "FROM " + OcapTable + " o WITH (NOLOCK) " +
            "LEFT JOIN " + ChartTable + " c WITH (NOLOCK) ON c.CHART_ID = o.UCHART_ID AND c.CHART_SEQ = o.CHART_SEQ " +
            "WHERE o.UCHART_ID = @p0 AND o.CHART_SEQ = @p1 " +
            "ORDER BY o.CREATE_TIME DESC";
        var rows = QueryRows(ocapSql, uid, seq);
        bool found = rows.Count > 0;
        if (!found)
        {
            string chartSql =
                "SELECT TOP (1) CHART_ID AS UCHART_ID, CHART_SEQ, CHART_NAME, PROCESSUNIT, PROCESSUNIT AS PROCESSINGUNIT, " +
                "CHART_TYPE, MONITOR_TYPE, MEAN_VALUE, WAFER, MEASUREPU, LOT, RECIPE, PARAMETER, " +
                "CONVERT(varchar(19), UPDATE_TIME, 120) AS NPW_UPDATE_TIME, " +
                "CONVERT(varchar(19), LASTDATATMST, 120) AS LASTDATATMST " +
                "FROM " + ChartTable + " WITH (NOLOCK) WHERE CHART_ID = @p0 AND CHART_SEQ = @p1";
            rows = QueryRows(chartSql, uid, seq);
        }

        var ser = new JavaScriptSerializer { MaxJsonLength = int.MaxValue };
        Response.Write(ser.Serialize(new Dictionary<string, object> {
            { "ok", true }, { "ocapFound", found }, { "row", rows.Count > 0 ? rows[0] : null }
        }));
    }

    // Meter types that count for each tool (same rules as the wafer_count site):
    //   non-NISACVD: chamber -> WET_CLEAN, main frame -> BUFFER_WET_CLEAN
    //   NISACVD    : MF of B06/B07/B08 -> BUFFER_WET_CLEAN, other MF -> BUFFER-PM;
    //                chamber of B01 -> A-PM/B-PM, other chambers -> A-PM/WET_CLEAN
    private static string[] AllowedMeters(string entity, string mom, bool isMf)
    {
        if (entity != "NISACVD")
            return isMf ? new string[] { "BUFFER_WET_CLEAN" } : new string[] { "WET_CLEAN" };
        if (isMf)
            return (mom == "NISACVD-B06" || mom == "NISACVD-B07" || mom == "NISACVD-B08")
                ? new string[] { "BUFFER_WET_CLEAN" }
                : new string[] { "BUFFER-PM" };
        return mom == "NISACVD-B01"
            ? new string[] { "A-PM", "B-PM" }
            : new string[] { "A-PM", "WET_CLEAN" };
    }

    private void HandleWaferCount()
    {
        string tool = (Request.QueryString["tool"] ?? "").Trim();
        if (tool.Length > 40) tool = tool.Substring(0, 40);
        string scope = (Request.QueryString["scope"] ?? "").Trim();
        bool mfOnly = string.Equals(scope, "MF", StringComparison.OrdinalIgnoreCase);
        string toolUp = tool.ToUpperInvariant();

        string entity, mom, letters;
        Match m = Regex.Match(toolUp, @"^([A-Z0-9]+)-([A-Z])(\d{1,2})\s*([A-Z]*)");
        if (m.Success)
        {
            entity = m.Groups[1].Value;
            mom = entity + "-" + m.Groups[2].Value + m.Groups[3].Value.PadLeft(2, '0');
            letters = m.Groups[4].Value;
        }
        else
        {
            entity = toolUp; mom = toolUp; letters = "";
        }

        // No chamber letter means the main frame itself -> treat as MF.
        bool noSuffixAsMf = !mfOnly && letters.Length == 0;
        if (noSuffixAsMf) mfOnly = true;

        var eqpids = new List<string>();
        var chambers = new List<string>();
        if (mfOnly) eqpids.Add(mom);
        else
            foreach (char ch in letters)
            {
                string e = mom + ch;
                if (!eqpids.Contains(e)) { eqpids.Add(e); chambers.Add(e); }
            }

        var ph = new List<string>();
        for (int i = 0; i < eqpids.Count; i++) ph.Add("@p" + i);

        string sql =
            "SELECT x.EQPID, x.METERTYPE, x.DATA_VAL, sp.SPEC_VAL " +
            "FROM " + UsageMeterTable + " x " +
            "OUTER APPLY (SELECT TOP (1) t.ALARM AS SPEC_VAL FROM " + MeterTargetTable + " t " +
            "WHERE t.EQCH = x.EQPID AND t.METERTYPE = x.METERTYPE ORDER BY t.LASTREADINGTIME DESC) sp " +
            "WHERE x.EQPID IN (" + string.Join(", ", ph.ToArray()) + ") " +
            "ORDER BY x.EQPID, x.METERTYPE";
        var raw = QueryRows(sql, eqpids.ToArray());

        var rows = new List<object>();
        foreach (var r in raw)
        {
            string eqpid = Convert.ToString(r["EQPID"] ?? "").Trim().ToUpperInvariant();
            string meter = Convert.ToString(r["METERTYPE"] ?? "").Trim().ToUpperInvariant();
            bool isMf = eqpid == mom;
            if (Array.IndexOf(AllowedMeters(entity, mom, isMf), meter) < 0) continue;
            string dispMeter = (entity == "NISACVD" && meter == "WET_CLEAN") ? "B-PM" : meter;
            rows.Add(new Dictionary<string, object> {
                { "EQPID", eqpid },
                { "DISP_EQPID", isMf ? eqpid + "-MF" : eqpid },
                { "METERTYPE", meter },
                { "DISP_METERTYPE", dispMeter },
                { "DATA_VAL", r["DATA_VAL"] },
                { "SPEC_VAL", r["SPEC_VAL"] },
                { "ISMF", isMf }
            });
        }

        var ser = new JavaScriptSerializer { MaxJsonLength = int.MaxValue };
        Response.Write(ser.Serialize(new Dictionary<string, object> {
            { "ok", true }, { "tool", tool }, { "scope", mfOnly ? "MF" : "CHAMBER" }, { "supported", true },
            { "entity", entity }, { "mom", mom }, { "chambers", chambers },
            { "noSuffixAsMf", noSuffixAsMf }, { "rows", rows }
        }));
    }

    private static Dictionary<string, object> EmstReadJson(string path)
    {
        string json = ReadTextShared(path);
        if (string.IsNullOrEmpty(json)) return null;
        try { return new JavaScriptSerializer { MaxJsonLength = int.MaxValue }.Deserialize<Dictionary<string, object>>(json); }
        catch { return null; }
    }

    // Daily file content: { date, notes: { "uid_seq": note } }. Returns the notes map (never null).
    private static Dictionary<string, object> EmstReadDayNotes(string path)
    {
        Dictionary<string, object> day = EmstReadJson(path);
        object n;
        Dictionary<string, object> notes = (day != null && day.TryGetValue("notes", out n)) ? n as Dictionary<string, object> : null;
        return notes ?? new Dictionary<string, object>();
    }

    // ?date=YYYY-MM-DD (alarm date on the dashboard); anything else -> today.
    private static string EmstDateKey(string v)
    {
        DateTime d;
        if (v != null && Regex.IsMatch(v.Trim(), "^[0-9]{4}-[0-9]{2}-[0-9]{2}$") &&
            DateTime.TryParseExact(v.Trim(), "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out d))
            return d.ToString("yyyy-MM-dd");
        return DateTime.Now.ToString("yyyy-MM-dd");
    }

    private void HandleEmst()
    {
        string uid = DigitsOnly(Request.QueryString["uchart_id"]);
        string seq = DigitsOnly(Request.QueryString["chart_seq"]);
        if (uid.Length == 0 || seq.Length == 0)
        {
            Response.StatusCode = 400;
            Response.Write("{\"ok\":false,\"error\":\"uchart_id and chart_seq are required\"}");
            return;
        }
        string dateKey = EmstDateKey(Request.QueryString["date"]);
        string folder = Server.MapPath(EmstFolder);
        // Names are built only from validated digits / a validated date (no path traversal possible).
        string fileName = dateKey + " EMST.json";
        string path = Path.Combine(folder, fileName);
        string legacyPath = Path.Combine(folder, uid + "_" + seq + ".json");
        string key = uid + "_" + seq;
        var ser = new JavaScriptSerializer { MaxJsonLength = int.MaxValue };

        if (!string.Equals(Request.HttpMethod, "POST", StringComparison.OrdinalIgnoreCase))
        {
            object found;
            Dictionary<string, object> note = EmstReadDayNotes(path).TryGetValue(key, out found) ? found as Dictionary<string, object> : null;
            if (note == null) note = EmstReadJson(legacyPath);   // saved before the daily-file layout
            Response.Write(ser.Serialize(new Dictionary<string, object> {
                { "ok", true }, { "exists", note != null }, { "note", note }, { "file", fileName }
            }));
            return;
        }

        string body;
        using (var sr = new StreamReader(Request.InputStream, Encoding.UTF8)) body = sr.ReadToEnd();
        Dictionary<string, object> incoming;
        try { incoming = string.IsNullOrEmpty(body) ? new Dictionary<string, object>() : (ser.Deserialize<Dictionary<string, object>>(body) ?? new Dictionary<string, object>()); }
        catch { incoming = new Dictionary<string, object>(); }
        string now = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");

        Directory.CreateDirectory(folder);
        var saved = new Dictionary<string, object>();
        // One lock per day file, and it has to stay: the file holds every note of that day, so a save is read, change
        // one note, write back. Without it two people saving at the same time would lose one note. Reading takes no lock.
        lock (CacheLockFor("emst|" + fileName))
        {
            Dictionary<string, object> notes = EmstReadDayNotes(path);
            object prev;
            Dictionary<string, object> existing = notes.TryGetValue(key, out prev) ? prev as Dictionary<string, object> : null;
            if (existing == null) existing = EmstReadJson(legacyPath);

            saved["uchart_id"] = uid;
            saved["chart_seq"] = seq;
            saved["date"] = dateKey;
            saved["chart_name"] = TextField(incoming, "chart_name", 300);
            saved["block"] = TextField(incoming, "block", 10);
            saved["tool"] = TextField(incoming, "tool", 100);
            saved["waferCount"] = TextField(incoming, "waferCount", 500);
            saved["item"] = TextField(incoming, "item", EmstMaxText);
            saved["action"] = TextField(incoming, "action", EmstMaxText);
            saved["followUp"] = TextField(incoming, "followUp", EmstMaxText);
            saved["createdAt"] = (existing != null && existing.ContainsKey("createdAt")) ? existing["createdAt"] : now;
            saved["updatedAt"] = now;
            notes[key] = saved;

            var day = new Dictionary<string, object>();
            day["date"] = dateKey;
            day["updatedAt"] = now;
            day["notes"] = notes;

            WriteTextSwap(path, ser.Serialize(day));   // swapped in whole, a reader never sees a half file
        }
        Response.Write(ser.Serialize(new Dictionary<string, object> { { "ok", true }, { "note", saved }, { "file", fileName } }));
    }

    // SPC trend series for the inline chart thumbnails. ?cids=ID1,ID2,...
    // Optional ?days=60 history window (default 60), bounded by ?end=YYYY-MM-DD.
    // Returns { ok, series: { CHART_ID: [ {d,xbar,ucl,lcl,mean,alarm,lot,wafer}, ... ] } }.
    // CHART_NAME -> CHART_ID (latest row). Used by the detail modal to find the
    // S1/S2 sibling chart (W1 <-> W2 / ..C1 <-> ..C2) so both trends can be drawn.
    //   GET ?op=chartid&name=<CHART_NAME>  -> { ok, chartId, chartName }
    private void HandleChartId()
    {
        string name = (Request.QueryString["name"] ?? "").Trim();
        var ser = new JavaScriptSerializer();
        if (name.Length == 0 || name.Length > 300)
        {
            Response.Write(ser.Serialize(new Dictionary<string, object> { { "ok", true }, { "chartId", null }, { "chartName", name } }));
            return;
        }
        var rows = QueryRows(
            "SELECT TOP 1 CHART_ID, CHART_NAME FROM " + ChartTable + " WITH (NOLOCK) " +
            "WHERE CHART_NAME = @p0 ORDER BY UPDATE_TIME DESC", name);
        object cid = rows.Count > 0 ? rows[0]["CHART_ID"] : null;
        Response.Write(ser.Serialize(new Dictionary<string, object> {
            { "ok", true }, { "chartId", cid == null ? null : Convert.ToString(cid) }, { "chartName", name }
        }));
    }

    // Points of the partition PA charts of one tool in a time window.
    // ?tool=NISACVD-B12&ch=A (or ABC)&from=yyyy-MM-dd HH:mm:ss&to=... (from exclusive)
    // Chart names: NT-<tool>-<chamber>-<step>-PA009|PA012-ADDER-W1|W2..., step =
    // LTPA... on NISACVD-B03/B12/B13/B14, PAR_... on every other tool.
    private void HandlePartitionPoints()
    {
        string tool = (Request.QueryString["tool"] ?? "").Trim().ToUpperInvariant();
        string ch = (Request.QueryString["ch"] ?? "").Trim().ToUpperInvariant();
        DateTime from, to;
        if (!Regex.IsMatch(tool, "^(NI)?SACVD-B[0-9]{2}$") || !Regex.IsMatch(ch, "^[ABC]{1,3}$") ||
            !DateTime.TryParseExact(Request.QueryString["from"] ?? "", "yyyy-MM-dd HH:mm:ss", CultureInfo.InvariantCulture, DateTimeStyles.None, out from) ||
            !DateTime.TryParseExact(Request.QueryString["to"] ?? "", "yyyy-MM-dd HH:mm:ss", CultureInfo.InvariantCulture, DateTimeStyles.None, out to) ||
            to <= from || (to - from).TotalDays > 7)
        {
            Response.StatusCode = 400;
            Response.Write("{\"ok\":false,\"error\":\"bad tool/ch/from/to\"}");
            return;
        }

        bool ltpa = tool == "NISACVD-B03" || tool == "NISACVD-B12" || tool == "NISACVD-B13" || tool == "NISACVD-B14";
        string step = ltpa ? "LTPA%" : "PAR[_]%";
        string pa = tool.StartsWith("NISACVD", StringComparison.Ordinal) ? "PA009" : "PA012";

        // UPDATE_TS on the page has no fraction of a second, so start one second later.
        var args = new List<object> { from.AddSeconds(1), to.AddSeconds(1) };
        var likes = new List<string>();
        foreach (char c in ch)
        {
            likes.Add("CHART_NAME LIKE @p" + args.Count);
            args.Add("NT-" + tool + "-" + c + "-" + step + "-" + pa + "-ADDER-W[12]%");
        }

        string sql =
            "SELECT CHART_ID, CHART_NAME, CHART_SEQ, CONVERT(varchar(19), UPDATE_TIME, 120) AS D, " +
            "UCL, LCL, MEAN_VALUE, ALARM_COUNT, LOT, WAFER, MONITOR_TYPE, RECIPE " +
            "FROM " + ChartTable + " WITH (NOLOCK) " +
            "WHERE UPDATE_TIME >= @p0 AND UPDATE_TIME < @p1 " +
            "AND (" + string.Join(" OR ", likes.ToArray()) + ") " +
            "ORDER BY UPDATE_TIME, CHART_SEQ";
        var rows = new List<object>();
        foreach (var row in QueryRows(sql, args.ToArray()))
        {
            rows.Add(new Dictionary<string, object> {
                { "cid", row["CHART_ID"] },
                { "name", row["CHART_NAME"] },
                { "seq", row["CHART_SEQ"] },
                { "d", row["D"] },
                { "ucl", row["UCL"] },
                { "lcl", row["LCL"] },
                { "mean", row["MEAN_VALUE"] },
                { "alarm", row["ALARM_COUNT"] },
                { "lot", row["LOT"] },
                { "wafer", row["WAFER"] },
                { "mt", row["MONITOR_TYPE"] },
                { "recipe", row["RECIPE"] }
            });
        }

        var ser = new JavaScriptSerializer { MaxJsonLength = int.MaxValue };
        Response.Write(ser.Serialize(new Dictionary<string, object> { { "ok", true }, { "rows", rows } }));
    }

    private void HandleChartData()
    {
        string cidsRaw = (Request.QueryString["cids"] ?? "").Trim();
        if (cidsRaw.Length == 0)
        {
            Response.Write("{\"ok\":true,\"series\":{}}");
            return;
        }
        // sanitize + cap the id list
        var ids = new List<string>();
        foreach (var part in cidsRaw.Split(','))
        {
            string p = part.Trim();
            if (p.Length > 0 && ids.Count < 60 && !ids.Contains(p)) ids.Add(p);
        }

        int days;
        if (!int.TryParse(Request.QueryString["days"], out days) || days <= 0 || days > 400) days = 60;
        DateTime end;
        if (!DateTime.TryParse(Request.QueryString["end"], out end)) end = DateTime.Today;
        end = end.Date.AddDays(1);                 // inclusive of end date
        DateTime start = end.AddDays(-days);

        var args = new List<object>();
        var ph = new List<string>();
        foreach (var id in ids) { ph.Add("@p" + args.Count); args.Add(id); }
        int pStart = args.Count; args.Add(start);
        int pEnd = args.Count; args.Add(end);

        string sql =
            "SELECT CHART_ID, CHART_SEQ, CONVERT(varchar(19), UPDATE_TIME, 120) AS D, " +
            "XBAR, SIGMA, UCL, LCL, AVG1STD, AVG_1STD, AVG2STD, AVG_2STD, MEAN_VALUE, ALARM_COUNT, LOT, WAFER, MONITOR_TYPE " +
            "FROM " + ChartTable + " WITH (NOLOCK) " +
            "WHERE CHART_ID IN (" + string.Join(",", ph) + ") " +
            "AND UPDATE_TIME >= @p" + pStart + " AND UPDATE_TIME < @p" + pEnd + " " +
            "ORDER BY CHART_ID, UPDATE_TIME";
        var rows = QueryRows(sql, args.ToArray());

        var series = new Dictionary<string, object>();
        foreach (var row in rows)
        {
            string cid = Convert.ToString(row["CHART_ID"]);
            List<object> list;
            object existing;
            if (series.TryGetValue(cid, out existing)) list = (List<object>)existing;
            else { list = new List<object>(); series[cid] = list; }
            list.Add(new Dictionary<string, object> {
                { "d", row["D"] },
                { "seq", row["CHART_SEQ"] },
                { "xbar", row["XBAR"] },
                { "sigma", row["SIGMA"] },
                { "ucl", row["UCL"] },
                { "lcl", row["LCL"] },
                { "avg1", row["AVG1STD"] },
                { "avgn1", row["AVG_1STD"] },
                { "avg2", row["AVG2STD"] },
                { "avgn2", row["AVG_2STD"] },
                { "mean", row["MEAN_VALUE"] },
                { "alarm", row["ALARM_COUNT"] },
                { "lot", row["LOT"] },
                { "wafer", row["WAFER"] },
                { "mt", row["MONITOR_TYPE"] }
            });
        }

        var ser = new JavaScriptSerializer { MaxJsonLength = int.MaxValue };
        Response.Write(ser.Serialize(new Dictionary<string, object> { { "ok", true }, { "series", series } }));
    }

    // Generic read from GPTDB_USPC.dbo.TF2_NPW_CHART, returns JSON.
    // Optional query params: ?area=TF2  &pu=NISACVD  &top=200
    private void HandleData()
    {
        string area = (Request.QueryString["area"] ?? "").Trim();
        string pu = (Request.QueryString["pu"] ?? "").Trim();
        int top;
        if (!int.TryParse(Request.QueryString["top"], out top) || top <= 0 || top > 5000) top = 200;

        var conds = new List<string>();
        var args = new List<object>();
        if (area.Length > 0) { conds.Add("AREA = @p" + args.Count); args.Add(area); }
        if (pu.Length > 0) { conds.Add("PROCESSUNIT LIKE @p" + args.Count + " + '%'"); args.Add(pu); }
        string where = conds.Count > 0 ? " WHERE " + string.Join(" AND ", conds) : "";

        string sql = "SELECT TOP " + top + " * FROM " + ChartTable + " WITH (NOLOCK)"
                     + where + " ORDER BY UPDATE_TIME DESC";
        var rows = QueryRows(sql, args.ToArray());

        // DateTime -> string for the client (avoid /Date(ms)/).
        foreach (var row in rows)
        {
            var keys = new List<string>(row.Keys);
            foreach (var k in keys)
                if (row[k] is DateTime) row[k] = ((DateTime)row[k]).ToString("yyyy-MM-dd HH:mm:ss");
        }

        var ser = new JavaScriptSerializer { MaxJsonLength = int.MaxValue };
        Response.Write(ser.Serialize(new Dictionary<string, object> {
            { "ok", true }, { "count", rows.Count }, { "rows", rows }
        }));
    }

    private void HandleChat()
    {
        string url = ConfigurationManager.AppSettings["AiGatewayUrl"];
        string apiKey = ConfigurationManager.AppSettings["AiApiKey"];
        string userId = ConfigurationManager.AppSettings["AiUserId"];
        string model = ConfigurationManager.AppSettings["AiModel"];
        string systemPrompt = ConfigurationManager.AppSettings["AiSystemPrompt"];
        if (string.IsNullOrEmpty(systemPrompt)) systemPrompt = "You are a helpful assistant.";
        if (string.IsNullOrEmpty(url) || string.IsNullOrEmpty(apiKey))
        {
            Response.StatusCode = 500;
            Response.Write("{\"ok\":false,\"error\":\"AiGatewayUrl / AiApiKey not configured\"}");
            return;
        }

        string body;
        using (var sr = new StreamReader(Request.InputStream, Encoding.UTF8)) body = sr.ReadToEnd();
        var ser = new JavaScriptSerializer { MaxJsonLength = 200 * 1024 * 1024 };
        Dictionary<string, object> req;
        try { req = ser.Deserialize<Dictionary<string, object>>(body) ?? new Dictionary<string, object>(); }
        catch
        {
            Response.StatusCode = 400;
            Response.Write("{\"ok\":false,\"error\":\"invalid json\"}");
            return;
        }

        var messages = new System.Collections.ArrayList();
        messages.Add(new Dictionary<string, object> { { "role", "system" }, { "content", systemPrompt } });
        object clientMessages;
        if (req.TryGetValue("messages", out clientMessages) && clientMessages is System.Collections.ArrayList)
        {
            foreach (var m in (System.Collections.ArrayList)clientMessages)
                if (m != null) messages.Add(m);
        }
        var payload = new Dictionary<string, object> { { "messages", messages } };
        // New gateway routes by the "model" field in the body (not by URL path).
        // Only include it when AiModel is configured; otherwise leave it off.
        if (!string.IsNullOrEmpty(model)) payload["model"] = model;
        byte[] payloadBytes = Encoding.UTF8.GetBytes(ser.Serialize(payload));

        // New gateway is HTTPS; older .NET Framework defaults do not enable
        // TLS 1.2, causing "Could not create SSL/TLS secure channel". Enable
        // TLS 1.2 (3072) and TLS 1.3 (12288) where supported.
        try { ServicePointManager.SecurityProtocol |= (SecurityProtocolType)3072; } catch { }
        try { ServicePointManager.SecurityProtocol |= (SecurityProtocolType)12288; } catch { }

        var hreq = (HttpWebRequest)WebRequest.Create(url);
        // New gateway sits behind Windows Integrated Authentication (Negotiate/
        // NTLM). Send the server's own Windows identity (app pool account) so the
        // gateway is satisfied server-to-server -- the browser never sees a 401
        // challenge, so no Windows login popup for the user.
        hreq.UseDefaultCredentials = true;
        hreq.PreAuthenticate = true;
        hreq.Method = "POST";
        hreq.Accept = "*/*";
        hreq.ContentType = "application/json";
        hreq.Headers["api-key"] = apiKey;
        if (!string.IsNullOrEmpty(userId)) hreq.Headers["user-id"] = userId;
        hreq.Timeout = 120000;
        hreq.ReadWriteTimeout = 120000;
        hreq.ContentLength = payloadBytes.Length;
        try
        {
            using (var s = hreq.GetRequestStream()) s.Write(payloadBytes, 0, payloadBytes.Length);
            using (var resp = (HttpWebResponse)hreq.GetResponse())
            using (var sr = new StreamReader(resp.GetResponseStream(), Encoding.UTF8))
                Response.Write(sr.ReadToEnd());
        }
        catch (WebException wex)
        {
            string detail = "";
            int status = 502;
            var http = wex.Response as HttpWebResponse;
            if (http != null)
            {
                status = (int)http.StatusCode;
                try
                {
                    using (var sr = new StreamReader(http.GetResponseStream(), Encoding.UTF8))
                        detail = sr.ReadToEnd();
                }
                catch { }
            }
            // Never relay a 401/407 to the browser: the app's IIS would attach a
            // WWW-Authenticate: Negotiate challenge and the browser would pop up a
            // Windows login dialog. Surface the failure as 502 instead; the real
            // status/detail still travels in the JSON body (front-end reads it).
            Response.StatusCode = (status == 401 || status == 407) ? 502 : status;
            Response.Write("{\"ok\":false,\"error\":\"" + JsonEscape(wex.Message) + "\",\"detail\":" + ser.Serialize(detail) + "}");
        }
    }

    // NON-ADDER profile single image. ?chartId=&chartSeq=&pointValue=&site=&wafer=
    // Mirrors the SpcMapProxy/.ashx technique but on the CONTOUR path: fetch the
    // contour entry page server-side (it builds myParaList itself, so we don't
    // need the parameter base), follow the DataShowMap page, and extract the RAW
    // wafer-map <img> (preferring the alarm point's WAFER). Returns { ok, imgUrl }.
    private void HandleProfileImg()
    {
        string site = Regex.Replace(Request.QueryString["site"] ?? "12AP58", "[^0-9A-Za-z]", "");
        if (!string.Equals(site, "12AP58", StringComparison.OrdinalIgnoreCase) &&
            !string.Equals(site, "12AP14", StringComparison.OrdinalIgnoreCase)) site = "12AP58";
        string chartId = Regex.Replace(Request.QueryString["chartId"] ?? "", "[^0-9]", "");
        string chartSeq = Regex.Replace(Request.QueryString["chartSeq"] ?? "", "[^0-9]", "");
        string pointValue = Regex.Replace(Request.QueryString["pointValue"] ?? "", "[^0-9.]", "");
        string wafer = (Request.QueryString["wafer"] ?? "").Trim();

        var ser = new JavaScriptSerializer();
        if (chartId.Length == 0 || chartSeq.Length == 0)
        {
            Response.Write(ser.Serialize(new Dictionary<string, object> { { "ok", false }, { "error", "chartId/chartSeq required" } }));
            return;
        }

        // Cached like op=mapinfo: a found profile image never changes (30 days),
        // "not found" is retried after 10 minutes.
        string folder = Server.MapPath(CacheFolder);
        string key = site + "_" + chartId + "_" + chartSeq + "_" + pointValue + "_" + wafer;
        string json = CachedJson(folder, "profile", key, NoCacheRequested(),
            delegate { return ScrapeProfileJson(site, chartId, chartSeq, pointValue, wafer); },
            delegate(string j) { return MapInfoFound(j) ? TimeSpan.FromDays(30) : TimeSpan.FromMinutes(10); });
        Response.Write(json);
    }

    private static string ScrapeProfileJson(string site, string chartId, string chartSeq, string pointValue, string wafer)
    {
        var ser = new JavaScriptSerializer();
        string entryUrl = "http://10.10.101.170/Project1/_Contour_Multi.asp?site=" + Uri.EscapeDataString(site)
            + "&ChartID=" + Uri.EscapeDataString(chartId)
            + "&ChartSEQ=" + Uri.EscapeDataString(chartSeq)
            + (pointValue.Length > 0 ? "&PointValue=" + Uri.EscapeDataString(pointValue) : "");

        string html = HttpGetText(entryUrl);
        string imgUrl = ExtractRawImg(html, wafer);
        string usedUrl = entryUrl;

        // Entry page may only reference the DataShowMap sub-page (with the
        // server-built myParaList). Follow it and extract there.
        if (imgUrl == null && !string.IsNullOrEmpty(html))
        {
            var dm = Regex.Match(html, @"_Contour_Multi_DataShowMap\.asp\?[^""'<>\s]+", RegexOptions.IgnoreCase);
            if (dm.Success)
            {
                string dmUrl = HttpUtility.HtmlDecode(dm.Value).Replace("&amp;", "&");
                if (!dmUrl.StartsWith("http", StringComparison.OrdinalIgnoreCase))
                    dmUrl = "http://10.10.101.170/Project1/" + dmUrl.TrimStart('/');
                string dmHtml = HttpGetText(dmUrl);
                imgUrl = ExtractRawImg(dmHtml, wafer);
                usedUrl = dmUrl;
            }
        }

        return ser.Serialize(new Dictionary<string, object> {
            { "ok", true }, { "imgUrl", imgUrl }, { "wafer", wafer }, { "url", usedUrl }
        });
    }

    // Find the RAW contour <img>; prefer the one whose URL contains the wafer.
    private static string ExtractRawImg(string html, string wafer)
    {
        if (string.IsNullOrEmpty(html)) return null;
        var matches = Regex.Matches(html, @"<img[^>]+src\s*=\s*['""]([^'""]+)['""]", RegexOptions.IgnoreCase);
        string firstRaw = null;
        foreach (Match mm in matches)
        {
            string src = HttpUtility.HtmlDecode(mm.Groups[1].Value);
            if (src.IndexOf("RAW", StringComparison.OrdinalIgnoreCase) < 0) continue;
            string abs = AbsUrl(src);
            if (firstRaw == null) firstRaw = abs;
            if (!string.IsNullOrEmpty(wafer) && abs.IndexOf(wafer, StringComparison.OrdinalIgnoreCase) >= 0) return abs;
        }
        return firstRaw;
    }

    // Same-origin copy of an SPC map / profile image. ?u=<absolute image url>
    // The browser refuses to export a canvas that has a cross-origin image drawn
    // on it, so the "pack and download" picture loads its images through here.
    // Only http://10.10.101.170 is fetched, and only real image bytes
    // (PNG / JPEG / GIF / BMP, checked by signature) are passed on.
    private const int MapImgMaxBytes = 15 * 1024 * 1024;

    private void HandleMapImg()
    {
        string u = (Request.QueryString["u"] ?? "").Trim();
        Uri uri;
        if (!Uri.TryCreate(u, UriKind.Absolute, out uri) ||
            !string.Equals(uri.Scheme, "http", StringComparison.OrdinalIgnoreCase) ||
            !string.Equals(uri.Host, "10.10.101.170", StringComparison.OrdinalIgnoreCase) ||
            uri.Port != 80)
        {
            Response.StatusCode = 400;
            Response.ContentType = "text/plain; charset=utf-8";
            Response.Write("url not allowed");
            return;
        }

        var req = (HttpWebRequest)WebRequest.Create(uri);
        req.Method = "GET";
        req.UserAgent = "Mozilla/5.0";
        req.Timeout = 20000;
        req.ReadWriteTimeout = 20000;
        req.AllowAutoRedirect = false;   // a redirect could leave the allowed host
        req.UseDefaultCredentials = true;
        req.Credentials = CredentialCache.DefaultCredentials;

        byte[] data;
        using (var resp = (HttpWebResponse)req.GetResponse())
        using (var stream = resp.GetResponseStream())
        using (var ms = new MemoryStream())
        {
            if (stream == null) throw new InvalidOperationException("empty response");
            byte[] buf = new byte[81920];
            int n;
            while ((n = stream.Read(buf, 0, buf.Length)) > 0)
            {
                ms.Write(buf, 0, n);
                if (ms.Length > MapImgMaxBytes) throw new InvalidOperationException("image too large");
            }
            data = ms.ToArray();
        }

        string ctype = SniffImageType(data);
        if (ctype == null)
        {
            Response.StatusCode = 415;
            Response.ContentType = "text/plain; charset=utf-8";
            Response.Write("not an image");
            return;
        }

        Response.ContentType = ctype;
        Response.Cache.SetCacheability(HttpCacheability.Private);
        Response.Cache.SetMaxAge(TimeSpan.FromDays(1));
        Response.BinaryWrite(data);
    }

    private static string SniffImageType(byte[] d)
    {
        if (d == null || d.Length < 4) return null;
        if (d[0] == 0x89 && d[1] == 0x50 && d[2] == 0x4E && d[3] == 0x47) return "image/png";
        if (d[0] == 0xFF && d[1] == 0xD8) return "image/jpeg";
        if (d[0] == 0x47 && d[1] == 0x49 && d[2] == 0x46) return "image/gif";
        if (d[0] == 0x42 && d[1] == 0x4D) return "image/bmp";
        return null;
    }

    private static string AbsUrl(string src)
    {
        if (src.StartsWith("http", StringComparison.OrdinalIgnoreCase)) return src;
        if (src.StartsWith("/")) return "http://10.10.101.170" + src;
        return "http://10.10.101.170/Project1/" + src.TrimStart('~').TrimStart('/');
    }

    // GET a page server-side with Windows integrated auth (intranet pages).
    private static string HttpGetText(string url)
    {
        var req = (HttpWebRequest)WebRequest.Create(url);
        req.Method = "GET";
        req.UserAgent = "Mozilla/5.0";
        req.Timeout = 15000;
        req.ReadWriteTimeout = 15000;
        req.AllowAutoRedirect = true;
        req.UseDefaultCredentials = true;
        req.Credentials = CredentialCache.DefaultCredentials;
        using (var resp = (HttpWebResponse)req.GetResponse())
        using (var stream = resp.GetResponseStream())
        {
            if (stream == null) return null;
            using (var sr = new StreamReader(stream, Encoding.UTF8))
                return sr.ReadToEnd();
        }
    }

    private static string JsonEscape(string s)
    {
        if (s == null) return "";
        return s.Replace("\\", "\\\\").Replace("\"", "\\\"").Replace("\n", "\\n").Replace("\r", "");
    }

    // ---- Inlined DB helper (self-contained, no App_Code dependency) ----
    // App_Code only auto-compiles at the application root. This page may be
    // dropped into a subfolder of an existing app, so the helper lives here.
    private static string ConnStr()
    {
        ConnectionStringSettings cs = ConfigurationManager.ConnectionStrings["EMST"];
        if (cs != null && !string.IsNullOrWhiteSpace(cs.ConnectionString))
            return cs.ConnectionString;
        // Fallback if the app's web.config has no EMST entry.
        return "Server=UMCESIDB02;Database=GPTPoCDB;User ID=GPTPoCDBUser;Password=DB02.2026;TrustServerCertificate=True;";
    }

    // Parameters map to @p0, @p1, ... in order.
    private static List<Dictionary<string, object>> QueryRows(string sql, params object[] args)
    {
        var rows = new List<Dictionary<string, object>>();
        using (SqlConnection conn = new SqlConnection(ConnStr()))
        {
            conn.Open();
            using (SqlCommand cmd = conn.CreateCommand())
            {
                cmd.CommandType = CommandType.Text;
                cmd.CommandText = sql;
                cmd.CommandTimeout = 120;
                if (args != null)
                    for (int i = 0; i < args.Length; i++)
                        cmd.Parameters.AddWithValue("@p" + i, args[i] ?? DBNull.Value);

                using (SqlDataReader rdr = cmd.ExecuteReader())
                {
                    while (rdr.Read())
                    {
                        var row = new Dictionary<string, object>(StringComparer.OrdinalIgnoreCase);
                        for (int i = 0; i < rdr.FieldCount; i++)
                            row[rdr.GetName(i)] = rdr.IsDBNull(i) ? null : rdr.GetValue(i);
                        rows.Add(row);
                    }
                }
            }
        }
        return rows;
    }
}
