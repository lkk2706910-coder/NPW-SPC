using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Net;
using System.Text;
using System.Text.RegularExpressions;
using System.Web;
using System.Web.Script.Serialization;
using System.Web.UI;

// No-auth home page + AI chat proxy + NPW weekly alarm data.
//
// Routes:
//   GET  NPW_Alarm.aspx            -> renders the page (no auth required)
//   POST NPW_Alarm.aspx?op=chat    -> proxy to LLM
//   GET  NPW_Alarm.aspx?op=data    -> generic TF2_NPW_CHART query
//   GET  NPW_Alarm.aspx?op=alarm   -> raw rows for the weekly alarm report
//   ...  NPW_Alarm.aspx?op=iauto*  -> iAUTO automation job queue (see the iAUTO section below)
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
        if (string.Equals(opStr, "port", StringComparison.OrdinalIgnoreCase))
        {
            Response.ContentType = "application/json; charset=utf-8";
            Response.Cache.SetCacheability(HttpCacheability.NoCache);
            try { HandlePort(); }
            catch (Exception ex)
            {
                Response.StatusCode = 500;
                Response.Write("{\"ok\":false,\"error\":\"" + JsonEscape(ex.Message) + "\"}");
            }
            Response.End();
            return;
        }
        if (string.Equals(opStr, "chartdata", StringComparison.OrdinalIgnoreCase))
        {
            Response.ContentType = "application/json; charset=utf-8";
            Response.Cache.SetCacheability(HttpCacheability.NoCache);
            try { HandleChartData(); }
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
        if (opStr != null && opStr.StartsWith("iauto", StringComparison.OrdinalIgnoreCase))
        {
            Response.Cache.SetCacheability(HttpCacheability.NoCache);
            try
            {
                if (string.Equals(opStr, "iautoimage", StringComparison.OrdinalIgnoreCase)) HandleIautoImage();
                else if (string.Equals(opStr, "iautotool", StringComparison.OrdinalIgnoreCase)) HandleIautoTool();
                else
                {
                    Response.ContentType = "application/json; charset=utf-8";
                    if (string.Equals(opStr, "iautomap", StringComparison.OrdinalIgnoreCase)) HandleIautoMap();
                    else if (string.Equals(opStr, "iautocreate", StringComparison.OrdinalIgnoreCase)) HandleIautoCreate();
                    else if (string.Equals(opStr, "iautostatus", StringComparison.OrdinalIgnoreCase)) HandleIautoStatus();
                    else if (string.Equals(opStr, "iautojobs", StringComparison.OrdinalIgnoreCase)) HandleIautoJobs();
                    else if (string.Equals(opStr, "iautohealth", StringComparison.OrdinalIgnoreCase)) HandleIautoHealth();
                    else if (string.Equals(opStr, "iautoworkers", StringComparison.OrdinalIgnoreCase)) HandleIautoWorkers();
                    else if (string.Equals(opStr, "iautolog", StringComparison.OrdinalIgnoreCase)) HandleIautoLog();
                    else if (string.Equals(opStr, "iautocancel", StringComparison.OrdinalIgnoreCase)) HandleIautoCancel();
                    else if (string.Equals(opStr, "iautodelete", StringComparison.OrdinalIgnoreCase)) HandleIautoDelete();
                    else if (string.Equals(opStr, "iautoportstatus", StringComparison.OrdinalIgnoreCase)) HandlePortStatus();
                    // worker API (the tool on the user's PC, see "Worker API" below)
                    else if (string.Equals(opStr, "iautostart", StringComparison.OrdinalIgnoreCase)) HandleIautoStart();
                    else if (string.Equals(opStr, "iautocancelqueued", StringComparison.OrdinalIgnoreCase)) HandleIautoCancelQueued();
                    else if (string.Equals(opStr, "iautoclaim", StringComparison.OrdinalIgnoreCase)) HandleIautoClaim();
                    else if (string.Equals(opStr, "iautoheartbeat", StringComparison.OrdinalIgnoreCase)) HandleIautoHeartbeat();
                    else if (string.Equals(opStr, "iautoupdate", StringComparison.OrdinalIgnoreCase)) HandleIautoUpdate();
                    else if (string.Equals(opStr, "iautorequeue", StringComparison.OrdinalIgnoreCase)) HandleIautoRequeue();
                    else if (string.Equals(opStr, "iautorelease", StringComparison.OrdinalIgnoreCase)) HandleIautoRelease();
                    else if (string.Equals(opStr, "iautocancelled", StringComparison.OrdinalIgnoreCase)) HandleIautoCancelled();
                    else if (string.Equals(opStr, "iautologappend", StringComparison.OrdinalIgnoreCase)) HandleIautoLogAppend();
                    else if (string.Equals(opStr, "iautoupload", StringComparison.OrdinalIgnoreCase)) HandleIautoUpload();
                    else if (string.Equals(opStr, "iautoshared", StringComparison.OrdinalIgnoreCase)) HandleIautoShared();
                    else if (string.Equals(opStr, "iautoprune", StringComparison.OrdinalIgnoreCase)) HandleIautoPrune();
                    else { Response.StatusCode = 400; Response.Write("{\"ok\":false,\"error\":\"unknown op\"}"); }
                }
            }
            catch (Exception ex)
            {
                Response.Clear();
                Response.ContentType = "application/json; charset=utf-8";
                Response.StatusCode = 500;
                Response.Write("{\"ok\":false,\"error\":\"" + JsonEscape(ex.Message) + "\"}");
            }
            Response.End();
            return;
        }
        // Otherwise fall through to render the page.
    }

    // ===== iAUTO automation jobs (down chart work area -> local worker on the user's PC) =====
    //
    // Same idea as the eFDC personal worker in refer/: the page writes a job file
    // into a queue folder; a worker running on the user's own PC (see
    // iauto_worker/) picks it up, drives the iAUTO User Interface with UI
    // Automation (NPW Customization extend / adhoc monitor), takes a screenshot and reports
    // the result back. Since tool 2.0 the worker talks to this page over HTTP only
    // (see "Worker API" below), so the app pool account is the only one that touches
    // the queue folder and users need no share permissions. Everything is files, no DB:
    //
    //   <IautoQueueRoot>\users\<ownerKey>\
    //        jobs\<id>.xml        job definition + state (web creates, worker updates)
    //        pending\<ts>-<id>.ticket   waiting for the worker (worker moves it to running\)
    //        running\...
    //        images\<id>.png     screenshot after SUBMIT
    //        logs\<id>.txt       worker log for the job
    //        heartbeat.xml        worker alive + machine + version
    //
    // ownerKey = SHA256(upper(user name)). The page is anonymous, so the name is
    // the Windows identity when IIS provides one, else the name the user typed on
    // the page (npw.user). Routes:
    //   GET/POST ?op=iautomap                  mapping file (machine/item -> form values), JSON
    //   POST     ?op=iautocreate   body JSON    { user, action: extend|adhoc, machine, item, date, fields:{}, actions:[{}] }
    //   GET      ?op=iautostatus&user=&id=[&owner=]   one job (owner = another user's queue; badges are shared)
    //   GET      ?op=iautojobs&user=[&days=][&all=1]  recent jobs of that user, or of everyone (all=1)
    //   GET      ?op=iautohealth&user=         worker heartbeat
    //   GET      ?op=iautoworkers              every user's worker heartbeat (overview pane)
    //   GET      ?op=iautolog&user=&id=[&owner=]    worker log text (JSON)
    //   GET      ?op=iautoimage&user=&id=[&owner=]  screenshot PNG
    //   POST     ?op=iautocancel  body JSON    { user, id }  (only while queued)
    //   POST     ?op=iautodelete  body JSON    { user, id }  (own finished job: record, image and log removed)
    //   GET      ?op=iautoportstatus&tool=        load-port states from GPTDB_EAS vw_eqstatus (XFER adhoc port choice)
    private const string IautoMapFile = "iauto_map.json";
    // Whole-file reads and writes shared by every user (iauto_map.json, shared\*, sched_checks.json) take no lock:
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
                System.Threading.Thread.Sleep(20);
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
            System.Threading.Thread.Sleep(20);
        }
    }
    // One lock per user queue folder: users no longer wait on each other's file operations.
    private static readonly Dictionary<string, object> _iautoUserLocks = new Dictionary<string, object>(StringComparer.OrdinalIgnoreCase);
    private static object IautoLock(string root)
    {
        lock (_iautoUserLocks)
        {
            object o; string k = root ?? "";
            if (!_iautoUserLocks.TryGetValue(k, out o)) { o = new object(); _iautoUserLocks[k] = o; }
            return o;
        }
    }
    // Job list cache for ?op=iautojobs: every open page polls it; within IautoJobsCacheSeconds all callers share one
    // scan of the job files. Any route that changes a job calls IautoJobsChanged() so the next poll rescans at once.
    private const double IautoJobsCacheSeconds = 2;
    private static long _iautoJobsGen = 0;
    private sealed class IautoJobsCacheEntry { public long Gen; public DateTime At; public List<object> List; }
    private static readonly Dictionary<string, IautoJobsCacheEntry> _iautoJobsCache = new Dictionary<string, IautoJobsCacheEntry>(StringComparer.OrdinalIgnoreCase);
    private static void IautoJobsChanged() { System.Threading.Interlocked.Increment(ref _iautoJobsGen); }
    // Version of the worker script in the tool folder ($ToolVersion = 'x.y'), so workers and the page can tell an old copy.
    private static string _iautoToolVer = ""; private static DateTime _iautoToolVerStamp = DateTime.MinValue;
    private string IautoLatestToolVersion()
    {
        try
        {
            string dir = ConfigurationManager.AppSettings["IautoToolDir"];
            if (string.IsNullOrWhiteSpace(dir)) dir = Server.MapPath("iauto_worker"); else dir = dir.Trim();
            string f = Path.Combine(dir, "NpwIautoWorker.ps1");
            if (!File.Exists(f)) return "";
            DateTime w = File.GetLastWriteTimeUtc(f);
            if (w == _iautoToolVerStamp) return _iautoToolVer;
            var m = Regex.Match(File.ReadAllText(f, Encoding.UTF8), @"\$ToolVersion\s*=\s*'([0-9.]+)'");
            _iautoToolVer = m.Success ? m.Groups[1].Value : ""; _iautoToolVerStamp = w;
            return _iautoToolVer;
        }
        catch { return ""; }
    }

    private string IautoQueueRoot()
    {
        string cfg = ConfigurationManager.AppSettings["IautoQueueRoot"];
        if (!string.IsNullOrWhiteSpace(cfg)) return cfg.Trim();
        return Server.MapPath("iauto_queue");
    }

    private static string IautoOwnerKey(string name)
    {
        if (string.IsNullOrWhiteSpace(name)) throw new ArgumentException("user name required");
        using (var sha = System.Security.Cryptography.SHA256.Create())
            return BitConverter.ToString(sha.ComputeHash(Encoding.UTF8.GetBytes(name.Trim().ToUpperInvariant()))).Replace("-", "");
    }

    // Windows identity when the site is authenticated, otherwise the name sent by the page.
    private string IautoUserName(string fromRequest)
    {
        if (Context != null && Context.User != null && Context.User.Identity != null && Context.User.Identity.IsAuthenticated)
        {
            // Windows auth gives DOMAIN\name; the worker uses the bare account name (%USERNAME%)
            string n = Context.User.Identity.Name ?? "";
            int bs = n.LastIndexOf('\\'); if (bs >= 0) n = n.Substring(bs + 1);
            int at = n.IndexOf('@'); if (at > 0) n = n.Substring(0, at);
            if (n.Trim().Length > 0) return n.Trim();
        }
        string u = (fromRequest ?? "").Trim();
        if (u.Length > 60) u = u.Substring(0, 60);
        return u;
    }

    private string IautoUserRoot(string userName, bool create)
    {
        string root = Path.Combine(Path.Combine(IautoQueueRoot(), "users"), IautoOwnerKey(userName));
        if (create)
            foreach (string d in new[] { "", "jobs", "pending", "running", "images", "logs", "cancel" })
                Directory.CreateDirectory(Path.Combine(root, d));
        return root;
    }

    private static bool IautoValidId(string id) { return id != null && Regex.IsMatch(id, "^[a-f0-9]{32}$"); }

    private static string XmlText(System.Xml.XmlElement root, string name)
    {
        var n = root == null ? null : root.SelectSingleNode(name);
        return n == null ? "" : n.InnerText;
    }

    private static Dictionary<string, object> IautoReadJob(string path)
    {
        var doc = new System.Xml.XmlDocument();
        using (var fs = new FileStream(path, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete)) doc.Load(fs);
        var r = doc.DocumentElement;
        var fields = new Dictionary<string, object>();
        foreach (System.Xml.XmlNode f in r.SelectNodes("fields/field")) fields[f.Attributes["name"].Value] = f.InnerText;
        var actions = new List<object>();
        foreach (System.Xml.XmlNode a in r.SelectNodes("actions/action"))
        {
            var one = new Dictionary<string, object>();
            foreach (System.Xml.XmlNode f in a.SelectNodes("field")) one[f.Attributes["name"].Value] = f.InnerText;
            actions.Add(one);
        }
        return new Dictionary<string, object> {
            { "id", r.GetAttribute("id") }, { "action", XmlText(r, "action") }, { "ownerName", XmlText(r, "ownerName") },
            { "machine", XmlText(r, "machine") }, { "item", XmlText(r, "item") }, { "date", XmlText(r, "date") },
            { "state", XmlText(r, "state") }, { "phase", XmlText(r, "phase") }, { "error", XmlText(r, "error") },
            { "createdUtc", XmlText(r, "createdUtc") }, { "updatedUtc", XmlText(r, "updatedUtc") },
            // written by the worker: startedUtc when it first marks the job running, finishedUtc on completed / failed,
            // retryCount / notBeforeUtc when a transient failure put the job back into the queue, workerMachine = PC that ran it
            { "startedUtc", XmlText(r, "startedUtc") }, { "finishedUtc", XmlText(r, "finishedUtc") },
            { "retryCount", XmlText(r, "retryCount") }, { "notBeforeUtc", XmlText(r, "notBeforeUtc") }, { "workerMachine", XmlText(r, "workerMachine") },
            { "fields", fields }, { "actions", actions }
        };
    }

    private static void IautoWriteJob(string path, string id, string action, string ownerKey, string ownerName, string machine, string item, string date,
        Dictionary<string, object> fields, List<object> actions, string state, string phase)
    {
        var doc = new System.Xml.XmlDocument();
        var root = doc.CreateElement("job"); root.SetAttribute("id", id); root.SetAttribute("version", "1"); doc.AppendChild(root);
        Action<string, string> add = (n, v) => { var e = doc.CreateElement(n); e.InnerText = v ?? ""; root.AppendChild(e); };
        add("action", action); add("ownerKey", ownerKey); add("ownerName", ownerName);
        add("machine", machine); add("item", item); add("date", date);
        add("state", state); add("phase", phase); add("error", "");
        string now = DateTime.UtcNow.ToString("o");
        add("createdUtc", now); add("updatedUtc", now);
        var fe = doc.CreateElement("fields"); root.AppendChild(fe);
        foreach (var kv in fields) { var f = doc.CreateElement("field"); f.SetAttribute("name", kv.Key); f.InnerText = Convert.ToString(kv.Value ?? ""); fe.AppendChild(f); }
        var ae = doc.CreateElement("actions"); root.AppendChild(ae);
        foreach (var o in actions)
        {
            var one = o as Dictionary<string, object>; if (one == null) continue;
            var a = doc.CreateElement("action"); ae.AppendChild(a);
            foreach (var kv in one) { var f = doc.CreateElement("field"); f.SetAttribute("name", kv.Key); f.InnerText = Convert.ToString(kv.Value ?? ""); a.AppendChild(f); }
        }
        string tmp = path + "." + Guid.NewGuid().ToString("N") + ".tmp";
        using (var fs = new FileStream(tmp, FileMode.CreateNew, FileAccess.Write, FileShare.None)) { doc.Save(fs); fs.Flush(true); }
        if (File.Exists(path)) File.Delete(path);
        File.Move(tmp, path);
    }

    private Dictionary<string, object> ReadJsonBody()
    {
        string body;
        using (var sr = new StreamReader(Request.InputStream, Encoding.UTF8)) body = sr.ReadToEnd();
        var ser = new JavaScriptSerializer { MaxJsonLength = int.MaxValue };
        try { return string.IsNullOrEmpty(body) ? new Dictionary<string, object>() : (ser.Deserialize<Dictionary<string, object>>(body) ?? new Dictionary<string, object>()); }
        catch { return new Dictionary<string, object>(); }
    }

    private static string Str(Dictionary<string, object> d, string key, int max)
    {
        object v; if (d == null || !d.TryGetValue(key, out v) || v == null) return "";
        string s = Convert.ToString(v).Trim();
        return s.Length > max ? s.Substring(0, max) : s;
    }

    // Mapping file: free-form JSON edited on the page (defaults / machines / items / machineItems).
    private void HandleIautoMap()
    {
        string path = Server.MapPath(IautoMapFile);
        if (string.Equals(Request.HttpMethod, "POST", StringComparison.OrdinalIgnoreCase))
        {
            string body;
            using (var sr = new StreamReader(Request.InputStream, Encoding.UTF8)) body = sr.ReadToEnd();
            var ser = new JavaScriptSerializer { MaxJsonLength = int.MaxValue };
            Dictionary<string, object> parsed;
            try { parsed = ser.Deserialize<Dictionary<string, object>>(body); }
            catch (Exception ex) { Response.StatusCode = 400; Response.Write("{\"ok\":false,\"error\":\"invalid JSON: " + JsonEscape(ex.Message) + "\"}"); return; }
            if (parsed == null) { Response.StatusCode = 400; Response.Write("{\"ok\":false,\"error\":\"invalid JSON\"}"); return; }
            WriteTextSwap(path, body);
            Response.Write("{\"ok\":true}");
            return;
        }
        string json = ReadTextShared(path);
        if (string.IsNullOrWhiteSpace(json)) json = "{}";
        Response.Write("{\"ok\":true,\"map\":" + json + "}");
    }

    private void HandleIautoCreate()
    {
        var req = ReadJsonBody();
        string user = IautoUserName(Str(req, "user", 60));
        if (user.Length == 0) { Response.StatusCode = 400; Response.Write("{\"ok\":false,\"error\":\"user required\"}"); return; }
        string action = Str(req, "action", 10).ToLowerInvariant();
        if (action != "extend" && action != "adhoc") { Response.StatusCode = 400; Response.Write("{\"ok\":false,\"error\":\"action must be extend or adhoc\"}"); return; }
        string machine = Str(req, "machine", 60), item = Str(req, "item", 60), date = Str(req, "date", 10);
        if (machine.Length == 0 || !Regex.IsMatch(date, "^[0-9]{4}-[0-9]{2}-[0-9]{2}$")) { Response.StatusCode = 400; Response.Write("{\"ok\":false,\"error\":\"machine and date required\"}"); return; }

        var fields = new Dictionary<string, object>();
        object fo; req.TryGetValue("fields", out fo);
        var fd = fo as Dictionary<string, object>;
        if (fd != null) foreach (var kv in fd) { string k = Regex.Replace(kv.Key ?? "", "[^A-Za-z0-9_]", ""); if (k.Length > 0 && fields.Count < 40) fields[k] = Convert.ToString(kv.Value ?? "").Trim(); }
        var actions = new List<object>();
        object ao; req.TryGetValue("actions", out ao);
        var al = ao as System.Collections.ArrayList;
        if (al != null) foreach (var o in al)
        {
            var one = o as Dictionary<string, object>; if (one == null) continue;
            var clean = new Dictionary<string, object>();
            foreach (var kv in one) { string k = Regex.Replace(kv.Key ?? "", "[^A-Za-z0-9_]", ""); if (k.Length > 0 && clean.Count < 40) clean[k] = Convert.ToString(kv.Value ?? "").Trim(); }
            if (actions.Count < 20) actions.Add(clean);
        }

        string root = IautoUserRoot(user, true);
        IautoJobsChanged();
        lock (IautoLock(root))
        {
            if (Directory.GetFiles(Path.Combine(root, "pending"), "*.ticket").Length >= 50)
            { Response.StatusCode = 409; Response.Write("{\"ok\":false,\"error\":\"too many queued jobs\"}"); return; }
            string id = Guid.NewGuid().ToString("N");
            IautoWriteJob(Path.Combine(Path.Combine(root, "jobs"), id + ".xml"), id, action, IautoOwnerKey(user), user, machine, item, date, fields, actions, "queued", "queued, waiting for the worker");
            string ticket = DateTime.UtcNow.ToString("yyyyMMddHHmmssfffffff") + "-" + id + ".ticket";
            using (new FileStream(Path.Combine(Path.Combine(root, "pending"), ticket), FileMode.CreateNew)) { }
            var ser = new JavaScriptSerializer { MaxJsonLength = int.MaxValue };
            var job = IautoReadJob(Path.Combine(Path.Combine(root, "jobs"), id + ".xml"));
            Response.Write(ser.Serialize(new Dictionary<string, object> { { "ok", true }, { "job", job }, { "workerOnline", IautoWorkerOnline(root) }, { "workerIautoHung", IautoWorkerHung(root) } }));
        }
    }

    // state / age of a user's heartbeat.xml (age < 0 = no heartbeat or unreadable)
    private static void IautoReadHeartbeat(string root, out string state, out double age)
    {
        state = ""; age = -1;
        try
        {
            string hb = Path.Combine(root, "heartbeat.xml");
            if (!File.Exists(hb)) return;
            var doc = new System.Xml.XmlDocument();
            using (var fs = new FileStream(hb, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete)) doc.Load(fs);
            state = XmlText(doc.DocumentElement, "state");
            DateTime t = DateTime.Parse(XmlText(doc.DocumentElement, "updatedUtc"), System.Globalization.CultureInfo.InvariantCulture, System.Globalization.DateTimeStyles.RoundtripKind);
            age = (DateTime.UtcNow - t.ToUniversalTime()).TotalSeconds;
        }
        catch { state = ""; age = -1; }
    }

    // A job left in "running" while its owner's worker is gone (stopped heartbeat, or none for IautoStaleRunningSeconds:
    // process killed, PC off or asleep) is marked failed here, when the page lists the jobs, instead of waiting for the
    // worker's next start. Never re-run: the NC may already have been submitted. Texts are ASCII; the page translates them.
    private const int IautoStaleRunningSeconds = 120;
    // no heartbeat for this long = offline; an idle worker (2.11+) reports every 30 s
    private const int IautoOnlineSeconds = 90;
    private static bool IautoFailIfOrphaned(string root, string jobPath, Dictionary<string, object> job, string hbState, double hbAge)
    {
        if (Convert.ToString(job["state"]) != "running") return false;
        bool gone = hbState == "stopped" || hbAge < 0 || hbAge > IautoStaleRunningSeconds;
        if (!gone) return false;
        string id = Convert.ToString(job["id"]);
        try
        {
            IautoJobsChanged();
            lock (IautoLock(root))
            {
                if (!File.Exists(jobPath)) return false;
                var doc = IautoLoadXml(jobPath); var r = doc.DocumentElement;
                if (XmlText(r, "state") != "running") return false;
                string now = DateTime.UtcNow.ToString("o");
                IautoSetText(r, "state", "failed", true); IautoSetText(r, "phase", "worker offline, job interrupted", true);
                IautoSetText(r, "error", "worker stopped while running this job (heartbeat " + (hbState == "stopped" ? "stopped" : (hbAge < 0 ? "missing" : Math.Round(hbAge) + "s old")) + "); not re-run because the NC may already be submitted - check iAUTO, then resend from the page", true);
                IautoSetText(r, "updatedUtc", now, true); IautoSetText(r, "finishedUtc", now, true);
                IautoSaveXml(doc, jobPath);
                try { foreach (string t in Directory.GetFiles(Path.Combine(root, "running"), "*-" + id + ".ticket")) File.Delete(t); } catch { }
                try { string cf = Path.Combine(Path.Combine(root, "cancel"), id + ".cancel"); if (File.Exists(cf)) File.Delete(cf); } catch { }
            }
            job["state"] = "failed"; job["phase"] = "worker offline, job interrupted";
            job["error"] = "worker stopped while running this job; not re-run because the NC may already be submitted - check iAUTO, then resend from the page";
            return true;
        }
        catch { return false; }
    }

    private static bool IautoWorkerOnline(string root)
    {
        try
        {
            string hb = Path.Combine(root, "heartbeat.xml");
            if (!File.Exists(hb)) return false;
            var doc = new System.Xml.XmlDocument();
            using (var fs = new FileStream(hb, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete)) doc.Load(fs);
            DateTime t = DateTime.Parse(XmlText(doc.DocumentElement, "updatedUtc"), System.Globalization.CultureInfo.InvariantCulture, System.Globalization.DateTimeStyles.RoundtripKind);
            TimeSpan age = DateTime.UtcNow - t.ToUniversalTime();
            return XmlText(doc.DocumentElement, "state") != "stopped" && age.TotalSeconds < IautoOnlineSeconds;
        }
        catch { return false; }
    }

    // The worker reports iautoHung = true in its heartbeat when the iAUTO window stops processing messages
    // (IsHungAppWindow). Only meaningful while the worker is online.
    private static bool IautoWorkerHung(string root)
    {
        try
        {
            if (!IautoWorkerOnline(root)) return false;
            string hb = Path.Combine(root, "heartbeat.xml");
            var doc = new System.Xml.XmlDocument();
            using (var fs = new FileStream(hb, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete)) doc.Load(fs);
            return XmlText(doc.DocumentElement, "iautoHung") == "true";
        }
        catch { return false; }
    }

    // GET ?op=iautoportstatus&tool=NISACVD-B14 : load-port states from the EQ status view (same data as the EQ_status page).
    // One row per port (latest UPDATETMST), port number = CHAMBER suffix after "<EQPID>-". The page shows them in the
    // confirm dialog and the worker uses them to keep an XFER adhoc off a DOWN port.
    private void HandlePortStatus()
    {
        string tool = (Request.QueryString["tool"] ?? "").Trim();
        if (tool.Length == 0 || tool.Length > 40 || !Regex.IsMatch(tool, "^[A-Za-z0-9_-]+$")) { Response.StatusCode = 400; Response.Write("{\"ok\":false,\"error\":\"tool required\"}"); return; }
        var ports = new List<object>();
        try
        {
            var rows = QueryRows(
                "SELECT [CHAMBER], [STATE], [UPDATETMST] FROM [GPTDB_EAS].[dbo].[vw_eqstatus] WITH (NOLOCK) " +
                "WHERE [EQPID] = @p0 AND [EQPTYPE] = 'PORT'", tool);
            var latest = new Dictionary<int, Dictionary<string, object>>();
            var latestT = new Dictionary<int, DateTime>();
            string prefix = tool + "-";
            foreach (var r in rows)
            {
                string ch = Convert.ToString(r["CHAMBER"] ?? "").Trim();
                if (!ch.StartsWith(prefix, StringComparison.OrdinalIgnoreCase)) continue;
                int no; if (!int.TryParse(ch.Substring(prefix.Length), out no)) continue;
                DateTime t = DateTime.MinValue;
                object tv = r["UPDATETMST"];
                if (tv is DateTime) t = (DateTime)tv; else DateTime.TryParse(Convert.ToString(tv ?? ""), out t);
                if (latest.ContainsKey(no) && latestT[no] >= t) continue;
                latest[no] = r; latestT[no] = t;
            }
            var keys = new List<int>(latest.Keys); keys.Sort();
            foreach (int no in keys)
            {
                var r = latest[no];
                ports.Add(new Dictionary<string, object> {
                    { "port", no },
                    { "state", Convert.ToString(r["STATE"] ?? "").Trim().ToUpperInvariant() },
                    { "updated", latestT[no] == DateTime.MinValue ? "" : latestT[no].ToString("yyyy-MM-dd HH:mm:ss") } });
            }
        }
        catch (Exception ex)
        {
            Response.StatusCode = 500;
            Response.Write("{\"ok\":false,\"error\":\"" + JsonEscape(ex.Message) + "\"}");
            return;
        }
        Response.Write(new JavaScriptSerializer().Serialize(new Dictionary<string, object> { { "ok", true }, { "tool", tool }, { "ports", ports }, { "fetchedUtc", DateTime.UtcNow.ToString("o") } }));
    }

    private void HandleIautoHealth()
    {
        string user = IautoUserName(Request.QueryString["user"]);
        if (user.Length == 0) { Response.Write("{\"ok\":true,\"online\":false,\"error\":\"user required\"}"); return; }
        string root = IautoUserRoot(user, false);
        var info = new Dictionary<string, object> { { "ok", true }, { "online", IautoWorkerOnline(root) }, { "iautoHung", IautoWorkerHung(root) }, { "user", user }, { "queueRoot", IautoQueueRoot() } };
        info["authenticated"] = Context != null && Context.User != null && Context.User.Identity != null && Context.User.Identity.IsAuthenticated;
        info["requestUser"] = Request.QueryString["user"] ?? "";
        info["userRoot"] = root;
        info["userRootExists"] = Directory.Exists(root);
        try { info["mapPath"] = Server.MapPath("iauto_queue"); } catch (Exception ex) { info["mapPath"] = "error: " + ex.Message; }
        info["queueRootExists"] = Directory.Exists(IautoQueueRoot());
        // write probe: can the app pool account create a file under queueRoot?
        try
        {
            string probeDir = Path.Combine(IautoQueueRoot(), "probe");
            Directory.CreateDirectory(probeDir);
            string probe = Path.Combine(probeDir, "web_" + Guid.NewGuid().ToString("N") + ".tmp");
            File.WriteAllText(probe, DateTime.UtcNow.ToString("o"));
            File.Delete(probe);
            info["writable"] = true;
        }
        catch (Exception ex) { info["writable"] = false; info["writeError"] = ex.Message; }
        try { info["appPoolUser"] = System.Security.Principal.WindowsIdentity.GetCurrent().Name; } catch { }
        info["serverUtc"] = DateTime.UtcNow.ToString("o");
        try
        {
            string hb = Path.Combine(root, "heartbeat.xml");
            info["heartbeatExists"] = File.Exists(hb);
            if (File.Exists(hb))
            {
                var doc = new System.Xml.XmlDocument();
                using (var fs = new FileStream(hb, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete)) doc.Load(fs);
                info["machine"] = XmlText(doc.DocumentElement, "machine"); info["toolVersion"] = XmlText(doc.DocumentElement, "toolVersion");
                info["state"] = XmlText(doc.DocumentElement, "state"); info["updatedUtc"] = XmlText(doc.DocumentElement, "updatedUtc");
                info["heartbeatIautoHung"] = XmlText(doc.DocumentElement, "iautoHung");
                info["heartbeatUser"] = XmlText(doc.DocumentElement, "userName");
                try
                {
                    DateTime t = DateTime.Parse(XmlText(doc.DocumentElement, "updatedUtc"), System.Globalization.CultureInfo.InvariantCulture, System.Globalization.DateTimeStyles.RoundtripKind);
                    info["ageSeconds"] = Math.Round((DateTime.UtcNow - t.ToUniversalTime()).TotalSeconds, 1);
                }
                catch { }
            }
        }
        catch (Exception ex) { info["error"] = ex.Message; }
        Response.Write(new JavaScriptSerializer().Serialize(info));
    }

    // Overview of every user's worker: one row per users\<ownerKey>\heartbeat.xml. The worker writes the heartbeat
    // every few seconds (also while running a job, with jobId / jobDesc / jobSinceUtc); online = not stopped and younger than 30 s.
    private void HandleIautoWorkers()
    {
        var list = new List<object>();
        string usersDir = Path.Combine(IautoQueueRoot(), "users");
        if (Directory.Exists(usersDir))
        {
            foreach (string dir in Directory.GetDirectories(usersDir))
            {
                try
                {
                    string hb = Path.Combine(dir, "heartbeat.xml");
                    if (!File.Exists(hb)) continue;
                    var doc = new System.Xml.XmlDocument();
                    using (var fs = new FileStream(hb, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete)) doc.Load(fs);
                    var r = doc.DocumentElement;
                    var w = new Dictionary<string, object>();
                    foreach (string k in new[] { "userName", "machine", "toolVersion", "state", "updatedUtc", "startedUtc", "jobId", "jobDesc", "jobSinceUtc", "pendingCount", "iautoHung" }) w[k] = XmlText(r, k);
                    double age = -1;
                    try
                    {
                        DateTime t = DateTime.Parse(XmlText(r, "updatedUtc"), System.Globalization.CultureInfo.InvariantCulture, System.Globalization.DateTimeStyles.RoundtripKind);
                        age = Math.Round((DateTime.UtcNow - t.ToUniversalTime()).TotalSeconds, 1);
                    }
                    catch { }
                    w["ageSeconds"] = age;
                    w["online"] = XmlText(r, "state") != "stopped" && age >= 0 && age < IautoOnlineSeconds;
                    // tickets waiting right now (the count inside the heartbeat can be a few seconds old)
                    try { string pd = Path.Combine(dir, "pending"); w["pending"] = Directory.Exists(pd) ? Directory.GetFiles(pd, "*.ticket").Length : 0; } catch { w["pending"] = -1; }
                    list.Add(w);
                }
                catch { }
            }
        }
        Response.Write(new JavaScriptSerializer { MaxJsonLength = int.MaxValue }.Serialize(new Dictionary<string, object> { { "ok", true }, { "workers", list }, { "latestToolVersion", IautoLatestToolVersion() }, { "serverUtc", DateTime.UtcNow.ToString("o") } }));
    }

    // owner = whose queue holds the job. Badges are shared between users, so the page may look at another
    // user's job (status / log / screenshot) by passing owner=; without it the caller's own queue is used.
    private string IautoJobPath(out string root)
    {
        string owner = (Request.QueryString["owner"] ?? "").Trim();
        if (owner.Length > 60) owner = owner.Substring(0, 60);
        string user = owner.Length > 0 ? owner : IautoUserName(Request.QueryString["user"]);
        string id = Request.QueryString["id"];
        if (user.Length == 0 || !IautoValidId(id)) throw new ArgumentException("user and id required");
        root = IautoUserRoot(user, false);
        return Path.Combine(Path.Combine(root, "jobs"), id + ".xml");
    }

    private void HandleIautoStatus()
    {
        string root; string path = IautoJobPath(out root);
        if (!File.Exists(path)) { Response.StatusCode = 404; Response.Write("{\"ok\":false,\"error\":\"job not found\"}"); return; }
        var job = IautoReadJob(path);
        job["hasImage"] = File.Exists(Path.Combine(Path.Combine(root, "images"), Convert.ToString(job["id"]) + ".png"));
        // stop requested from the page but the worker has not acted on it yet (flag file still there)
        job["stopRequested"] = File.Exists(Path.Combine(Path.Combine(root, "cancel"), Convert.ToString(job["id"]) + ".cancel"));
        Response.Write(new JavaScriptSerializer { MaxJsonLength = int.MaxValue }.Serialize(new Dictionary<string, object> { { "ok", true }, { "job", job }, { "workerOnline", IautoWorkerOnline(root) }, { "workerIautoHung", IautoWorkerHung(root) } }));
    }

    // all=1: every user's jobs (the work area shows everyone's badges; each job carries ownerName).
    // workerOnline still refers to the calling user's own worker.
    private void HandleIautoJobs()
    {
        bool all = Request.QueryString["all"] == "1";
        string user = IautoUserName(Request.QueryString["user"]);
        if (user.Length == 0 && !all) { Response.Write("{\"ok\":true,\"jobs\":[]}"); return; }
        int days; if (!int.TryParse(Request.QueryString["days"], out days) || days < 1 || days > 90) days = 21;
        var roots = new List<string>();
        if (all)
        {
            string usersDir = Path.Combine(IautoQueueRoot(), "users");
            if (Directory.Exists(usersDir)) roots.AddRange(Directory.GetDirectories(usersDir));
        }
        else roots.Add(IautoUserRoot(user, false));
        var list = new List<object>();
        DateTime since = DateTime.UtcNow.AddDays(-days);
        string cacheKey = (all ? "*" : roots[0]) + "|" + days;
        long genNow = System.Threading.Interlocked.Read(ref _iautoJobsGen);
        IautoJobsCacheEntry hit = null;
        lock (_iautoJobsCache) { _iautoJobsCache.TryGetValue(cacheKey, out hit); }
        bool fresh = hit != null && hit.Gen == genNow && (DateTime.UtcNow - hit.At).TotalSeconds < IautoJobsCacheSeconds;
        if (fresh) { list = hit.List; roots.Clear(); }
        foreach (string root in roots)
        {
            string jobsDir = Path.Combine(root, "jobs");
            if (!Directory.Exists(jobsDir)) continue;
            string[] files;
            try { files = Directory.GetFiles(jobsDir, "*.xml"); } catch { continue; }
            string hbState; double hbAge; IautoReadHeartbeat(root, out hbState, out hbAge);
            foreach (string f in files)
            {
                try
                {
                    if (File.GetLastWriteTimeUtc(f) < since) continue;
                    var j = IautoReadJob(f); j.Remove("fields"); j.Remove("actions");
                    IautoFailIfOrphaned(root, f, j, hbState, hbAge);
                    j["hasImage"] = File.Exists(Path.Combine(Path.Combine(root, "images"), Convert.ToString(j["id"]) + ".png"));
                    list.Add(j);
                }
                catch { }
            }
        }
        if (!fresh)
        {
            // stored under the generation read before the scan: a change made during the scan forces a rescan
            lock (_iautoJobsCache)
            {
                if (_iautoJobsCache.Count > 200) _iautoJobsCache.Clear();
                _iautoJobsCache[cacheKey] = new IautoJobsCacheEntry { Gen = genNow, At = DateTime.UtcNow, List = list };
            }
        }
        bool online = user.Length > 0 && IautoWorkerOnline(IautoUserRoot(user, false));
        bool hung = online && IautoWorkerHung(IautoUserRoot(user, false));
        Response.Write(new JavaScriptSerializer { MaxJsonLength = int.MaxValue }.Serialize(new Dictionary<string, object> { { "ok", true }, { "jobs", list }, { "workerOnline", online }, { "workerIautoHung", hung } }));
    }

    private void HandleIautoLog()
    {
        string root; IautoJobPath(out root);
        string path = Path.Combine(Path.Combine(root, "logs"), Request.QueryString["id"] + ".txt");
        string text = File.Exists(path) ? File.ReadAllText(path, Encoding.UTF8) : "";
        if (text.Length > 20000) text = text.Substring(text.Length - 20000);
        Response.Write(new JavaScriptSerializer { MaxJsonLength = int.MaxValue }.Serialize(new Dictionary<string, object> { { "ok", true }, { "log", text } }));
    }

    private void HandleIautoImage()
    {
        string root; IautoJobPath(out root);
        string path = Path.Combine(Path.Combine(root, "images"), Request.QueryString["id"] + ".png");
        if (!File.Exists(path)) { Response.StatusCode = 404; Response.ContentType = "application/json; charset=utf-8"; Response.Write("{\"ok\":false,\"error\":\"no image\"}"); return; }
        Response.ContentType = "image/png";
        Response.AddHeader("X-Content-Type-Options", "nosniff");
        Response.TransmitFile(path);
    }

    // GET ?op=iautotool -> zip of the worker folder (iauto_worker\ next to this page, or appSetting IautoToolDir)
    // so a new user can download the tool from the page instead of copying it from the share.
    // Only the files a user needs are included (no probe / dump / screenshot leftovers).
    // The zip is written by hand (local headers + central directory, deflate via DeflateStream) so no extra
    // assembly reference is needed in web.config.
    private static readonly string[] IautoToolFiles = new string[] {
        "NpwIautoWorker.ps1", "Start-NpwWorker.cmd", "DryRun-NpwWorker.cmd",
        "Inspect-IautoUi.ps1", "Inspect-IautoUi.cmd", "Inspect-Dropdown.cmd",
        "iauto.config.xml", "readme.md" };

    private class ZipEntry { public string Name; public byte[] Data; public DateTime Time; }

    private void HandleIautoTool()
    {
        string dir = ConfigurationManager.AppSettings["IautoToolDir"];
        if (string.IsNullOrWhiteSpace(dir)) dir = Server.MapPath("iauto_worker"); else dir = dir.Trim();
        var found = new List<string>();
        foreach (string f in IautoToolFiles) { string p = Path.Combine(dir, f); if (File.Exists(p)) found.Add(p); }
        if (found.Count == 0)
        {
            Response.StatusCode = 404; Response.ContentType = "application/json; charset=utf-8";
            Response.Write("{\"ok\":false,\"error\":\"tool folder not found: " + JsonEscape(dir) + "\"}");
            return;
        }
        // the URL the user opened this page with (host as seen from their PC) goes into the config's <webUrl>,
        // so the downloaded tool is preconfigured for this site
        string pageUrl = "";
        try { pageUrl = Request.Url.GetLeftPart(UriPartial.Path); } catch { pageUrl = ""; }
        var entries = new List<ZipEntry>();
        foreach (string p in found)
        {
            byte[] raw = File.ReadAllBytes(p);
            string fn = Path.GetFileName(p);
            if (string.Equals(fn, "iauto.config.xml", StringComparison.OrdinalIgnoreCase) && pageUrl.Length > 0)
            {
                string text = Encoding.UTF8.GetString(raw);   // a BOM survives as U+FEFF and is written back below
                string filled = "<webUrl>" + System.Security.SecurityElement.Escape(pageUrl) + "</webUrl>";
                string patched = Regex.Replace(text, "<webUrl>\\s*</webUrl>", m => filled);
                raw = Encoding.UTF8.GetBytes(patched);
            }
            entries.Add(new ZipEntry { Name = "iauto_worker/" + fn, Data = raw, Time = File.GetLastWriteTime(p) });
        }
        byte[] zip = BuildZip(entries);
        // always rebuilt from the folder on disk: tell browsers and proxies not to reuse an older download
        Response.Cache.SetCacheability(HttpCacheability.NoCache);
        Response.Cache.SetNoStore();
        Response.ContentType = "application/zip";
        Response.AddHeader("Content-Disposition", "attachment; filename=iauto_worker_" + DateTime.Now.ToString("yyyyMMdd") + ".zip");
        Response.AddHeader("Content-Length", zip.Length.ToString());
        Response.AddHeader("X-Content-Type-Options", "nosniff");
        Response.BinaryWrite(zip);
    }

    private static uint[] _crcTable;
    private static uint Crc32(byte[] data)
    {
        if (_crcTable == null)
        {
            var t = new uint[256];
            for (uint n = 0; n < 256; n++) { uint c = n; for (int k = 0; k < 8; k++) c = (c & 1) != 0 ? 0xEDB88320u ^ (c >> 1) : c >> 1; t[n] = c; }
            _crcTable = t;
        }
        uint crc = 0xFFFFFFFFu;
        foreach (byte b in data) crc = _crcTable[(crc ^ b) & 0xFF] ^ (crc >> 8);
        return crc ^ 0xFFFFFFFFu;
    }

    private static void WriteLE(Stream s, ushort v) { s.WriteByte((byte)(v & 0xFF)); s.WriteByte((byte)(v >> 8)); }
    private static void WriteLE(Stream s, uint v) { for (int i = 0; i < 4; i++) s.WriteByte((byte)((v >> (8 * i)) & 0xFF)); }

    // Minimal ZIP (PKZIP 2.0, method 8 deflate or 0 stored, no zip64). Entry names are ASCII and may contain a folder prefix.
    private static byte[] BuildZip(List<ZipEntry> entries)
    {
        var ms = new MemoryStream();
        var central = new MemoryStream();
        int count = 0;
        foreach (ZipEntry entry in entries)
        {
            byte[] raw = entry.Data;
            byte[] packed;
            using (var cm = new MemoryStream())
            {
                using (var ds = new System.IO.Compression.DeflateStream(cm, System.IO.Compression.CompressionMode.Compress, true)) ds.Write(raw, 0, raw.Length);
                packed = cm.ToArray();
            }
            ushort method = 8;
            if (packed.Length >= raw.Length) { packed = raw; method = 0; }
            uint crc = Crc32(raw);
            DateTime mt = entry.Time;
            if (mt.Year < 1980) mt = new DateTime(1980, 1, 1);
            ushort dosTime = (ushort)((mt.Hour << 11) | (mt.Minute << 5) | (mt.Second / 2));
            ushort dosDate = (ushort)(((mt.Year - 1980) << 9) | (mt.Month << 5) | mt.Day);
            byte[] name = Encoding.ASCII.GetBytes(entry.Name);
            uint offset = (uint)ms.Position;
            // local file header
            WriteLE(ms, 0x04034b50u); WriteLE(ms, (ushort)20); WriteLE(ms, (ushort)0); WriteLE(ms, method);
            WriteLE(ms, dosTime); WriteLE(ms, dosDate); WriteLE(ms, crc); WriteLE(ms, (uint)packed.Length); WriteLE(ms, (uint)raw.Length);
            WriteLE(ms, (ushort)name.Length); WriteLE(ms, (ushort)0);
            ms.Write(name, 0, name.Length); ms.Write(packed, 0, packed.Length);
            // central directory entry
            WriteLE(central, 0x02014b50u); WriteLE(central, (ushort)20); WriteLE(central, (ushort)20); WriteLE(central, (ushort)0); WriteLE(central, method);
            WriteLE(central, dosTime); WriteLE(central, dosDate); WriteLE(central, crc); WriteLE(central, (uint)packed.Length); WriteLE(central, (uint)raw.Length);
            WriteLE(central, (ushort)name.Length); WriteLE(central, (ushort)0); WriteLE(central, (ushort)0); WriteLE(central, (ushort)0); WriteLE(central, (ushort)0);
            WriteLE(central, 0u); WriteLE(central, offset);
            central.Write(name, 0, name.Length);
            count++;
        }
        uint cdOffset = (uint)ms.Position;
        byte[] cd = central.ToArray();
        ms.Write(cd, 0, cd.Length);
        // end of central directory
        WriteLE(ms, 0x06054b50u); WriteLE(ms, (ushort)0); WriteLE(ms, (ushort)0); WriteLE(ms, (ushort)count); WriteLE(ms, (ushort)count);
        WriteLE(ms, (uint)cd.Length); WriteLE(ms, cdOffset); WriteLE(ms, (ushort)0);
        return ms.ToArray();
    }

    // Cancel: while the ticket is still in pending\ (worker has not claimed it) the job is failed right here.
    // Once the worker has taken it (state queued-without-ticket or running) a flag file cancel\<id>.cancel is
    // written instead; the worker checks it before every step, cleans the iAUTO screen and marks the job failed.
    private void HandleIautoCancel()
    {
        var req = ReadJsonBody();
        string user = IautoUserName(Str(req, "user", 60)); string id = Str(req, "id", 40);
        if (user.Length == 0 || !IautoValidId(id)) { Response.StatusCode = 400; Response.Write("{\"ok\":false,\"error\":\"user and id required\"}"); return; }
        string root = IautoUserRoot(user, false);
        IautoJobsChanged();
        lock (IautoLock(root))
        {
            string path = Path.Combine(Path.Combine(root, "jobs"), id + ".xml");
            string[] tickets = Directory.Exists(Path.Combine(root, "pending")) ? Directory.GetFiles(Path.Combine(root, "pending"), "*-" + id + ".ticket") : new string[0];
            if (tickets.Length > 0)
            {
                foreach (string t in tickets) File.Delete(t);
                if (File.Exists(path))
                {
                    var doc = new System.Xml.XmlDocument(); doc.Load(path);
                    var r = doc.DocumentElement;
                    r.SelectSingleNode("state").InnerText = "failed"; r.SelectSingleNode("phase").InnerText = "cancelled by user";
                    r.SelectSingleNode("error").InnerText = "cancelled before the worker picked it up"; r.SelectSingleNode("updatedUtc").InnerText = DateTime.UtcNow.ToString("o");
                    doc.Save(path);
                }
                Response.Write("{\"ok\":true,\"stopping\":false}");
                return;
            }
            if (!File.Exists(path)) { Response.StatusCode = 404; Response.Write("{\"ok\":false,\"error\":\"job not found\"}"); return; }
            var doc2 = new System.Xml.XmlDocument(); doc2.Load(path);
            var r2 = doc2.DocumentElement;
            string state = r2.SelectSingleNode("state") != null ? r2.SelectSingleNode("state").InnerText : "";
            if (state != "running" && state != "queued") { Response.StatusCode = 409; Response.Write("{\"ok\":false,\"error\":\"job already finished (" + state + ")\"}"); return; }
        }
        // Only the flag file is written: the worker owns jobs\<id>.xml while running and rewrites it on every step.
        // Outside the lock: the flag belongs to this job id alone and nothing else has to stay in step with it.
        string cdir = Path.Combine(root, "cancel");
        Directory.CreateDirectory(cdir);
        File.WriteAllText(Path.Combine(cdir, id + ".cancel"), DateTime.UtcNow.ToString("o"));
        Response.Write("{\"ok\":true,\"stopping\":true}");
    }

    // POST ?op=iautodelete { user, id }: remove a finished job record (jobs\<id>.xml, image, log) from the
    // caller's own queue so its badge disappears for everyone. Queued / running jobs are refused (cancel first);
    // the NC already created in iAUTO is not touched.
    private void HandleIautoDelete()
    {
        var req = ReadJsonBody();
        string user = IautoUserName(Str(req, "user", 60)); string id = Str(req, "id", 40);
        if (user.Length == 0 || !IautoValidId(id)) { Response.StatusCode = 400; Response.Write("{\"ok\":false,\"error\":\"user and id required\"}"); return; }
        string root = IautoUserRoot(user, false);
        IautoJobsChanged();
        lock (IautoLock(root))
        {
            string path = Path.Combine(Path.Combine(root, "jobs"), id + ".xml");
            if (!File.Exists(path)) { Response.StatusCode = 404; Response.Write("{\"ok\":false,\"error\":\"job not found\"}"); return; }
            string state = "";
            try { var doc = IautoLoadXml(path); state = XmlText(doc.DocumentElement, "state"); } catch { }
            bool ticket = false;
            try
            {
                ticket = Directory.GetFiles(Path.Combine(root, "pending"), "*-" + id + ".ticket").Length > 0
                      || Directory.GetFiles(Path.Combine(root, "running"), "*-" + id + ".ticket").Length > 0;
            }
            catch { }
            if (ticket || state == "queued" || state == "running") { Response.StatusCode = 409; Response.Write("{\"ok\":false,\"error\":\"job still queued or running (" + JsonEscape(state) + "), cancel it first\"}"); return; }
            File.Delete(path);
            foreach (string extra in new[] { Path.Combine(Path.Combine(root, "images"), id + ".png"), Path.Combine(Path.Combine(root, "logs"), id + ".txt"), Path.Combine(Path.Combine(root, "cancel"), id + ".cancel") })
            { try { if (File.Exists(extra)) File.Delete(extra); } catch { } }
        }
        Response.Write("{\"ok\":true}");
    }

    // ===== Worker API =====
    // The worker (iauto_worker/NpwIautoWorker.ps1 2.0) never opens the queue folder itself: every read / write goes
    // through these routes, so the app pool account is the only identity that needs access to IautoQueueRoot.
    // The user is resolved like the page routes (Windows identity when IIS authenticates, else the name sent).
    // Texts shown on the page (phase / error) are sent by the worker, this file stays ASCII.
    //   POST ?op=iautostart       { user, machine, toolVersion, crashPhase, crashError }
    //                              create the user folders; tickets left in running\ by a crashed worker -> job failed
    //   POST ?op=iautoclaim       { user, heartbeat?, machine, toolVersion, pid, startedUtc }
    //                              oldest due ticket pending\ -> running\, returns the job (null = nothing to do);
    //                              heartbeat = true also writes an idle heartbeat (the idle poll is then a single request)
    //   POST ?op=iautoheartbeat   { user, state, machine, toolVersion, pid, startedUtc, jobId, jobDesc, jobSinceUtc, iautoHung }
    //                              writes heartbeat.xml; returns cancel = true when the page asked to stop jobId
    //   POST ?op=iautoupdate      { user, id, state, phase, error, machine }   state / phase / error + startedUtc / finishedUtc stamps
    //   POST ?op=iautorequeue     { user, id, attempt, delaySeconds, phase }   transient failure: back to queued, ticket due later
    //   POST ?op=iautorelease     { user, id }                   job finished: drop the running ticket and the cancel flag
    //   GET  ?op=iautocancelled&user=&id=                        { cancel: true } while cancel\<id>.cancel exists
    //   POST ?op=iautologappend   { user, id, text }             append to logs\<id>.txt
    //   POST ?op=iautoupload&user=&id=   body = PNG bytes        screenshot -> images\<id>.png
    //   GET  ?op=iautoshared&user=&name=  /  POST { user, name, text }   shared\strategy.json | sched_cache.json
    //   POST ?op=iautoprune       { user, keepDays }             delete logs / images / jobs older than keepDays
    private static readonly Regex IautoTicketRx = new Regex("^([0-9]{21})-([a-f0-9]{32})\\.ticket$");
    private static readonly string[] IautoSharedFiles = new string[] { "strategy.json", "sched_cache.json", "alarm_targets.json" };

    private string IautoWorkerUser(Dictionary<string, object> req)
    {
        string user = IautoUserName(Str(req, "user", 60));
        if (user.Length == 0) throw new ArgumentException("user required");
        return user;
    }

    private static string IautoRequireId(Dictionary<string, object> req)
    {
        string id = Str(req, "id", 40);
        if (!IautoValidId(id)) throw new ArgumentException("id required");
        return id;
    }

    private static void IautoSetText(System.Xml.XmlElement root, string name, string value, bool overwrite)
    {
        var n = root.SelectSingleNode(name) as System.Xml.XmlElement;
        if (n == null) { n = root.OwnerDocument.CreateElement(name); root.AppendChild(n); }
        if (overwrite || n.InnerText.Length == 0) n.InnerText = value ?? "";
    }

    private static System.Xml.XmlDocument IautoLoadXml(string path)
    {
        var doc = new System.Xml.XmlDocument();
        using (var fs = new FileStream(path, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete)) doc.Load(fs);
        return doc;
    }

    // write to a temp file first and swap, so a reader never sees a half-written file
    private static void IautoSaveXml(System.Xml.XmlDocument doc, string path)
    {
        string tmp = path + "." + Guid.NewGuid().ToString("N") + ".tmp";
        using (var fs = new FileStream(tmp, FileMode.CreateNew, FileAccess.Write, FileShare.None)) { doc.Save(fs); fs.Flush(true); }
        if (File.Exists(path)) File.Delete(path);
        File.Move(tmp, path);
    }

    private static string IautoBodyText(Dictionary<string, object> req, string key, int max)
    {
        object v; if (req == null || !req.TryGetValue(key, out v) || v == null) return "";
        string s = Convert.ToString(v);
        return s.Length > max ? s.Substring(0, max) : s;
    }

    // Worker startup, the user chose "cancel all": every job still waiting in pending\ is failed as cancelled.
    private void HandleIautoCancelQueued()
    {
        var req = ReadJsonBody();
        string user = IautoWorkerUser(req);
        string root = IautoUserRoot(user, false);
        int n = 0;
        IautoJobsChanged();
        lock (IautoLock(root))
        {
            string pd = Path.Combine(root, "pending");
            if (Directory.Exists(pd))
                foreach (string t in Directory.GetFiles(pd, "*.ticket"))
                {
                    var m = IautoTicketRx.Match(Path.GetFileName(t));
                    if (m.Success)
                    {
                        string jp = Path.Combine(Path.Combine(root, "jobs"), m.Groups[2].Value + ".xml");
                        if (File.Exists(jp))
                        {
                            try
                            {
                                var doc = IautoLoadXml(jp); var r = doc.DocumentElement;
                                string now = DateTime.UtcNow.ToString("o");
                                IautoSetText(r, "state", "failed", true); IautoSetText(r, "phase", "cancelled by user", true);
                                IautoSetText(r, "error", "cancelled when the worker started", true);
                                IautoSetText(r, "updatedUtc", now, true); IautoSetText(r, "finishedUtc", now, true);
                                IautoSaveXml(doc, jp);
                            }
                            catch { }
                        }
                    }
                    try { File.Delete(t); n++; } catch { }
                }
        }
        Response.Write("{\"ok\":true,\"cancelled\":" + n.ToString() + "}");
    }

    private void HandleIautoStart()
    {
        var req = ReadJsonBody();
        string user = IautoWorkerUser(req);
        string root = IautoUserRoot(user, true);
        Directory.CreateDirectory(Path.Combine(IautoQueueRoot(), "shared"));
        string crashPhase = Str(req, "crashPhase", 200), crashError = Str(req, "crashError", 500);
        if (crashPhase.Length == 0) crashPhase = "interrupted";
        int failed = 0;
        IautoJobsChanged();
        lock (IautoLock(root))
        {
            // a ticket still in running\ means the previous worker died mid-job; the job is not retried
            // (it may already have been submitted), the user resends it from the page
            foreach (string t in Directory.GetFiles(Path.Combine(root, "running"), "*.ticket"))
            {
                var m = IautoTicketRx.Match(Path.GetFileName(t));
                if (m.Success)
                {
                    string jp = Path.Combine(Path.Combine(root, "jobs"), m.Groups[2].Value + ".xml");
                    if (File.Exists(jp))
                    {
                        try
                        {
                            var doc = IautoLoadXml(jp); var r = doc.DocumentElement;
                            string now = DateTime.UtcNow.ToString("o");
                            IautoSetText(r, "state", "failed", true); IautoSetText(r, "phase", crashPhase, true); IautoSetText(r, "error", crashError, true);
                            IautoSetText(r, "updatedUtc", now, true); IautoSetText(r, "finishedUtc", now, true);
                            IautoSaveXml(doc, jp); failed++;
                        }
                        catch { }
                    }
                }
                File.Delete(t);
            }
        }
        // jobs still waiting in pending\: the worker lists them and asks the user whether to run or cancel them
        var queued = new List<object>();
        try
        {
            var pend = new List<string>(Directory.GetFiles(Path.Combine(root, "pending"), "*.ticket")); pend.Sort(StringComparer.Ordinal);
            foreach (string t in pend)
            {
                var m = IautoTicketRx.Match(Path.GetFileName(t)); if (!m.Success) continue;
                var q = new Dictionary<string, object> { { "id", m.Groups[2].Value } };
                try
                {
                    string jp = Path.Combine(Path.Combine(root, "jobs"), m.Groups[2].Value + ".xml");
                    if (File.Exists(jp)) { var j = IautoReadJob(jp); foreach (string k in new[] { "action", "machine", "item", "date" }) q[k] = j.ContainsKey(k) ? j[k] : ""; }
                }
                catch { }
                queued.Add(q);
            }
        }
        catch { }
        Response.Write(new JavaScriptSerializer().Serialize(new Dictionary<string, object> {
            { "ok", true }, { "user", user }, { "userRoot", root }, { "failedRunning", failed }, { "queued", queued }, { "latestToolVersion", IautoLatestToolVersion() }, { "serverUtc", DateTime.UtcNow.ToString("o") } }));
    }

    // heartbeat.xml: what the page's "online" check and the workers overview read
    private static void IautoWriteHeartbeat(string root, string user, Dictionary<string, object> req, string state, string jobId)
    {
        int pendingN = 0; try { pendingN = Directory.GetFiles(Path.Combine(root, "pending"), "*.ticket").Length; } catch { }
        var doc = new System.Xml.XmlDocument();
        var w = doc.CreateElement("worker"); doc.AppendChild(w);
        Action<string, string> add = (n, v) => { var e = doc.CreateElement(n); e.InnerText = v ?? ""; w.AppendChild(e); };
        add("updatedUtc", DateTime.UtcNow.ToString("o")); add("state", state); add("machine", Str(req, "machine", 80));
        add("ownerKey", IautoOwnerKey(user)); add("userName", user); add("toolVersion", Str(req, "toolVersion", 20));
        add("pid", Str(req, "pid", 20)); add("pendingCount", pendingN.ToString()); add("startedUtc", Str(req, "startedUtc", 40));
        add("iautoHung", string.Equals(Str(req, "iautoHung", 5), "true", StringComparison.OrdinalIgnoreCase) ? "true" : "false");
        if (IautoValidId(jobId) && state != "idle" && state != "stopped")
        { add("jobId", jobId); add("jobDesc", Str(req, "jobDesc", 200)); add("jobSinceUtc", Str(req, "jobSinceUtc", 40)); }
        lock (IautoLock(root)) { IautoSaveXml(doc, Path.Combine(root, "heartbeat.xml")); }
    }

    private void HandleIautoClaim()
    {
        var req = ReadJsonBody();
        string user = IautoWorkerUser(req);
        string root = IautoUserRoot(user, true);
        // idle worker: the heartbeat rides along with the poll (heartbeat = true), one request instead of two
        // the worker may send a JSON boolean (Convert.ToString gives "True") or the string "true"
        if (string.Equals(Str(req, "heartbeat", 5), "true", StringComparison.OrdinalIgnoreCase)) IautoWriteHeartbeat(root, user, req, "idle", "");
        string pending = Path.Combine(root, "pending"), running = Path.Combine(root, "running"), jobs = Path.Combine(root, "jobs");
        string nowStamp = DateTime.UtcNow.ToString("yyyyMMddHHmmssfffffff");
        var ser = new JavaScriptSerializer { MaxJsonLength = int.MaxValue };
        lock (IautoLock(root))
        {
            var tickets = new List<string>(Directory.GetFiles(pending, "*.ticket"));
            tickets.Sort(StringComparer.Ordinal);   // same folder, so this is the ticket-name (time stamp) order
            foreach (string t in tickets)
            {
                string name = Path.GetFileName(t);
                var m = IautoTicketRx.Match(name);
                if (!m.Success) continue;
                // a requeued ticket carries its "not before" time in the stamp
                if (string.CompareOrdinal(m.Groups[1].Value, nowStamp) > 0) continue;
                string id = m.Groups[2].Value;
                string dest = Path.Combine(running, name);
                try { if (File.Exists(dest)) File.Delete(dest); File.Move(t, dest); } catch { continue; }
                string jp = Path.Combine(jobs, id + ".xml");
                if (!File.Exists(jp)) { File.Delete(dest); continue; }
                Dictionary<string, object> job;
                try { job = IautoReadJob(jp); } catch { File.Delete(dest); continue; }
                if (Convert.ToString(job["state"]) != "queued") { File.Delete(dest); continue; }
                IautoJobsChanged();
                Response.Write(ser.Serialize(new Dictionary<string, object> { { "ok", true }, { "job", job }, { "ticket", name } }));
                return;
            }
        }
        Response.Write("{\"ok\":true,\"job\":null}");
    }

    private void HandleIautoHeartbeat()
    {
        var req = ReadJsonBody();
        string user = IautoWorkerUser(req);
        string root = IautoUserRoot(user, true);
        string state = Str(req, "state", 20); if (state.Length == 0) state = "idle";
        string jobId = Str(req, "jobId", 40);
        IautoWriteHeartbeat(root, user, req, state, jobId);
        bool cancel = IautoValidId(jobId) && File.Exists(Path.Combine(Path.Combine(root, "cancel"), jobId + ".cancel"));
        Response.Write("{\"ok\":true,\"cancel\":" + (cancel ? "true" : "false") + "}");
    }

    private void HandleIautoUpdate()
    {
        var req = ReadJsonBody();
        string user = IautoWorkerUser(req); string id = IautoRequireId(req);
        string state = Str(req, "state", 20);
        if (state != "queued" && state != "running" && state != "completed" && state != "failed") throw new ArgumentException("bad state");
        string jp = Path.Combine(Path.Combine(IautoUserRoot(user, false), "jobs"), id + ".xml");
        IautoJobsChanged();
        lock (IautoLock(IautoUserRoot(user, false)))
        {
            if (!File.Exists(jp)) { Response.StatusCode = 404; Response.Write("{\"ok\":false,\"error\":\"job not found\"}"); return; }
            var doc = IautoLoadXml(jp); var r = doc.DocumentElement;
            string now = DateTime.UtcNow.ToString("o");
            IautoSetText(r, "state", state, true); IautoSetText(r, "phase", Str(req, "phase", 2000), true);
            IautoSetText(r, "error", Str(req, "error", 4000), true); IautoSetText(r, "updatedUtc", now, true);
            // the page shows start / finish / elapsed: startedUtc is kept from the first running update, finishedUtc on completed / failed
            if (state == "running") { IautoSetText(r, "startedUtc", now, false); IautoSetText(r, "workerMachine", Str(req, "machine", 80), true); }
            else if (state == "completed" || state == "failed") IautoSetText(r, "finishedUtc", now, true);
            IautoSaveXml(doc, jp);
        }
        Response.Write("{\"ok\":true}");
    }

    private void HandleIautoRequeue()
    {
        var req = ReadJsonBody();
        string user = IautoWorkerUser(req); string id = IautoRequireId(req);
        int attempt; if (!int.TryParse(Str(req, "attempt", 5), out attempt) || attempt < 1) attempt = 1;
        int delay; if (!int.TryParse(Str(req, "delaySeconds", 6), out delay) || delay < 0 || delay > 86400) delay = 60;
        string root = IautoUserRoot(user, true);
        string jp = Path.Combine(Path.Combine(root, "jobs"), id + ".xml");
        IautoJobsChanged();
        lock (IautoLock(root))
        {
            if (!File.Exists(jp)) { Response.StatusCode = 404; Response.Write("{\"ok\":false,\"error\":\"job not found\"}"); return; }
            var doc = IautoLoadXml(jp); var r = doc.DocumentElement;
            DateTime when = DateTime.UtcNow.AddSeconds(delay);
            IautoSetText(r, "state", "queued", true); IautoSetText(r, "phase", Str(req, "phase", 2000), true); IautoSetText(r, "error", "", true);
            IautoSetText(r, "updatedUtc", DateTime.UtcNow.ToString("o"), true);
            IautoSetText(r, "retryCount", attempt.ToString(), true); IautoSetText(r, "notBeforeUtc", when.ToString("o"), true);
            IautoSaveXml(doc, jp);
            // the ticket stamp is the "not before" time; iautoclaim skips it until then
            string ticket = when.ToString("yyyyMMddHHmmssfffffff") + "-" + id + ".ticket";
            using (new FileStream(Path.Combine(Path.Combine(root, "pending"), ticket), FileMode.Create)) { }
        }
        Response.Write("{\"ok\":true}");
    }

    private void HandleIautoRelease()
    {
        var req = ReadJsonBody();
        string user = IautoWorkerUser(req); string id = IautoRequireId(req);
        string root = IautoUserRoot(user, true);
        lock (IautoLock(root))
        {
            foreach (string t in Directory.GetFiles(Path.Combine(root, "running"), "*-" + id + ".ticket")) File.Delete(t);
            string cf = Path.Combine(Path.Combine(root, "cancel"), id + ".cancel");
            if (File.Exists(cf)) File.Delete(cf);
        }
        Response.Write("{\"ok\":true}");
    }

    private void HandleIautoCancelled()
    {
        string root; IautoJobPath(out root);   // validates user + id from the query string
        bool cancel = File.Exists(Path.Combine(Path.Combine(root, "cancel"), Request.QueryString["id"] + ".cancel"));
        Response.Write("{\"ok\":true,\"cancel\":" + (cancel ? "true" : "false") + "}");
    }

    private void HandleIautoLogAppend()
    {
        var req = ReadJsonBody();
        string user = IautoWorkerUser(req); string id = IautoRequireId(req);
        string text = IautoBodyText(req, "text", 200000);
        if (text.Length > 0)
        {
            string dir = Path.Combine(IautoUserRoot(user, true), "logs");
            lock (IautoLock(IautoUserRoot(user, true))) { File.AppendAllText(Path.Combine(dir, id + ".txt"), text, new UTF8Encoding(false)); }
        }
        Response.Write("{\"ok\":true}");
    }

    // body = the PNG itself (Content-Type image/png); user and id come from the query string
    private void HandleIautoUpload()
    {
        string root; IautoJobPath(out root);
        string id = Request.QueryString["id"];
        byte[] data;
        using (var ms = new MemoryStream())
        {
            var buf = new byte[65536]; int n; long total = 0;
            while ((n = Request.InputStream.Read(buf, 0, buf.Length)) > 0)
            {
                total += n;
                if (total > 20 * 1024 * 1024) { Response.StatusCode = 413; Response.Write("{\"ok\":false,\"error\":\"image too large\"}"); return; }
                ms.Write(buf, 0, n);
            }
            data = ms.ToArray();
        }
        if (data.Length < 8 || data[0] != 0x89 || data[1] != (byte)'P' || data[2] != (byte)'N' || data[3] != (byte)'G')
        { Response.StatusCode = 400; Response.Write("{\"ok\":false,\"error\":\"PNG expected\"}"); return; }
        string dir = Path.Combine(root, "images"); Directory.CreateDirectory(dir);
        string path = Path.Combine(dir, id + ".png");
        IautoJobsChanged();
        WriteFileSwap(path, data);
        Response.Write("{\"ok\":true,\"bytes\":" + data.Length.ToString() + "}");
    }

    // strategy.json (how each field was filled successfully) and sched_cache.json (schedule time per monitor item)
    // are shared by every worker; the worker reads them at start / before a job and writes them back whole.
    private void HandleIautoShared()
    {
        bool post = string.Equals(Request.HttpMethod, "POST", StringComparison.OrdinalIgnoreCase);
        Dictionary<string, object> req = post ? ReadJsonBody() : null;
        string name = post ? Str(req, "name", 40) : (Request.QueryString["name"] ?? "").Trim();
        if (Array.IndexOf(IautoSharedFiles, name) < 0) { Response.StatusCode = 400; Response.Write("{\"ok\":false,\"error\":\"unknown shared file\"}"); return; }
        string dir = Path.Combine(IautoQueueRoot(), "shared"); Directory.CreateDirectory(dir);
        string path = Path.Combine(dir, name);
        if (post)
        {
            string text = IautoBodyText(req, "text", 2000000);
            WriteTextSwap(path, text);
            Response.Write("{\"ok\":true}");
            return;
        }
        string current = ReadTextShared(path) ?? "";
        Response.Write(new JavaScriptSerializer { MaxJsonLength = int.MaxValue }.Serialize(new Dictionary<string, object> { { "ok", true }, { "name", name }, { "text", current } }));
    }

    private void HandleIautoPrune()
    {
        var req = ReadJsonBody();
        string user = IautoWorkerUser(req);
        int keep; if (!int.TryParse(Str(req, "keepDays", 4), out keep) || keep < 1 || keep > 365) keep = 30;
        string root = IautoUserRoot(user, false);
        DateTime cut = DateTime.UtcNow.AddDays(-keep); int n = 0;
        foreach (string[] spec in new[] { new[] { "logs", "*.txt" }, new[] { "images", "*.png" }, new[] { "jobs", "*.xml" } })
        {
            string dir = Path.Combine(root, spec[0]);
            if (!Directory.Exists(dir)) continue;
            foreach (string f in Directory.GetFiles(dir, spec[1]))
            {
                try { if (File.GetLastWriteTimeUtc(f) < cut) { File.Delete(f); n++; } } catch { }
            }
        }
        Response.Write("{\"ok\":true,\"deleted\":" + n.ToString() + "}");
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
    //   - exclude Engineering: CHART_DESC <> 'Engineering'
    //   - MONITOR_TYPE IN (NORMAL, PM)
    //   - Alarm: ALARM_COUNT >= 1 (decided on the client)
    // The SQL pre-filters only drop rows the client would discard anyway, so it
    // does not change results, it only shrinks the payload.
    private void HandleAlarm()
    {
        DateTime refDate;
        if (!DateTime.TryParse(Request.QueryString["date"], out refDate)) refDate = DateTime.Today;
        // week start = most recent Tuesday on or before refDate
        int diff = (((int)refDate.DayOfWeek) - ((int)DayOfWeek.Tuesday) + 7) % 7;
        DateTime weekStart = refDate.Date.AddDays(-diff);   // Tuesday
        DateTime weekEndExcl = weekStart.AddDays(7);        // next Tuesday (exclusive)
        DateTime weekEnd = weekStart.AddDays(6);            // Monday

        var days = new List<string>();
        for (int i = 0; i < 7; i++) days.Add(weekStart.AddDays(i).ToString("yyyy-MM-dd"));

        string sql =
            "SELECT PROCESSUNIT, CONVERT(varchar(10), UPDATE_TIME, 23) AS UPDATE_TIME, " +
            "MONITOR_TYPE, CHART_TYPE, CHART_NAME, CHART_ID, CHART_SEQ, CHART_DESC, ALARM_COUNT, MEASUREPU, MEAN_VALUE, WAFER, PARAMETER, " +
            "LOT, RECIPE " +
            "FROM " + ChartTable + " WITH (NOLOCK) " +
            "WHERE UPDATE_TIME >= @p0 AND UPDATE_TIME < @p1 " +
            "AND MONITOR_TYPE IN ('NORMAL','PM') " +
            "AND ISNULL(CHART_DESC,'') <> 'Engineering' " +
            "AND CHART_TYPE IN ('C-C','XBAR') " +
            "AND (PROCESSUNIT LIKE 'NISACVD%' OR PROCESSUNIT LIKE 'SACVD%')";
        var rows = QueryRows(sql, weekStart, weekEndExcl);

        var ser = new JavaScriptSerializer { MaxJsonLength = int.MaxValue };
        Response.Write(ser.Serialize(new Dictionary<string, object> {
            { "ok", true },
            { "week", new Dictionary<string, object> {
                { "label", "W" + IsoWeek(weekStart) },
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
    private void HandlePort()
    {
        DateTime refDate;
        if (!DateTime.TryParse(Request.QueryString["date"], out refDate)) refDate = DateTime.Today;
        int diff = (((int)refDate.DayOfWeek) - ((int)DayOfWeek.Tuesday) + 7) % 7;
        DateTime weekStart = refDate.Date.AddDays(-diff);   // Tuesday
        DateTime weekEndExcl = weekStart.AddDays(7);        // next Tuesday (exclusive)

        string sql =
            "SELECT DISTINCT c.LOT, CONVERT(varchar(10), c.UPDATE_TIME, 23) AS UPDATE_TIME, lh.PORTID, " +
            "CASE WHEN c.CHART_TYPE = 'C-C' THEN 'A' ELSE 'N' END AS BLK " +
            "FROM " + ChartTable + " c WITH (NOLOCK) " +
            "CROSS APPLY (SELECT TOP 1 h.PORTID FROM [MESI_DB].[dbo].[ews_lothist] h WITH (NOLOCK) " +
            "WHERE h.LOTID = CASE WHEN RIGHT(c.LOT,4)='_ADD' THEN LEFT(c.LOT, LEN(c.LOT)-4) ELSE c.LOT END " +
            "AND (c.CHART_TYPE = 'XBAR' OR c.RECIPE LIKE h.PPID + '%') " +
            "AND h.JPTIME >= DATEADD(day, -7, c.LASTDATATMST) " +
            "AND h.JPTIME <= CASE WHEN c.CHART_TYPE = 'C-C' THEN c.LASTDATATMST ELSE DATEADD(day, 7, c.LASTDATATMST) END " +
            "AND h.PORTID IS NOT NULL " +
            "ORDER BY ABS(DATEDIFF(second, h.JPTIME, c.LASTDATATMST))) lh " +
            "WHERE c.UPDATE_TIME >= @p0 AND c.UPDATE_TIME < @p1 " +
            "AND c.ALARM_COUNT >= 1 AND c.LOT IS NOT NULL AND c.LASTDATATMST IS NOT NULL " +
            "AND (c.CHART_TYPE = 'XBAR' OR c.RECIPE IS NOT NULL) " +
            "AND c.MONITOR_TYPE IN ('NORMAL','PM') " +
            "AND ISNULL(c.CHART_DESC,'') <> 'Engineering' " +
            "AND c.CHART_TYPE IN ('C-C','XBAR') " +
            "AND (c.PROCESSUNIT LIKE 'NISACVD%' OR c.PROCESSUNIT LIKE 'SACVD%')";
        var rows = QueryRows(sql, weekStart, weekEndExcl);

        var ser = new JavaScriptSerializer { MaxJsonLength = int.MaxValue };
        Response.Write(ser.Serialize(new Dictionary<string, object> {
            { "ok", true }, { "rows", rows }
        }));
    }

    // SPC trend series for the inline chart thumbnails. ?cids=ID1,ID2,...
    // Optional ?days=60 history window (default 60), bounded by ?end=YYYY-MM-DD.
    // Returns { ok, series: { CHART_ID: [ {d,xbar,ucl,lcl,mean,alarm,lot,wafer}, ... ] } }.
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
            "XBAR, SIGMA, UCL, LCL, AVG1STD, AVG_1STD, AVG2STD, AVG_2STD, MEAN_VALUE, ALARM_COUNT, LOT, WAFER " +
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
                { "wafer", row["WAFER"] }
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

        Response.Write(ser.Serialize(new Dictionary<string, object> {
            { "ok", true }, { "imgUrl", imgUrl }, { "wafer", wafer }, { "url", usedUrl }
        }));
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
        // No fallback: credentials live in web.config only.
        throw new ConfigurationErrorsException("connection string 'EMST' is missing in web.config");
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
