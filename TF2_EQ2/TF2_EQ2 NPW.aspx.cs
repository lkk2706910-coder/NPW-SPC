using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web;
using System.Web.Script.Serialization;
using System.Web.UI;

public partial class TF2_EQ2_NPW : Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        string opStr = Request.QueryString["op"];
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
        if (string.Equals(opStr, "waferCount", StringComparison.OrdinalIgnoreCase))
        {
            Response.ContentType = "application/json; charset=utf-8";
            Response.Cache.SetCacheability(HttpCacheability.NoCache);
            try { HandleWaferCount(); }
            catch (Exception ex)
            {
                Response.StatusCode = 500;
                Response.Write("{\"ok\":false,\"error\":\"" + JsonEscape(ex.Message) + "\"}");
            }
            Response.End();
            return;
        }
    }

    private void HandleAlarm()
    {
        DateTime refDate;
        if (!DateTime.TryParse(Request.QueryString["date"], out refDate)) refDate = DateTime.Today;
        
        int diff = (((int)refDate.DayOfWeek) - ((int)DayOfWeek.Tuesday) + 7) % 7;
        DateTime weekStart = refDate.Date.AddDays(-diff);
        DateTime weekEndExcl = weekStart.AddDays(7);

        string sql =
            "SELECT PROCESSUNIT, CONVERT(varchar(10), UPDATE_TIME, 23) AS UPDATE_TIME, " +
            "MONITOR_TYPE, CHART_TYPE, CHART_NAME, CHART_ID, CHART_SEQ, CHART_DESC, ALARM_COUNT, MEASUREPU, MEAN_VALUE, WAFER, PARAMETER, LOT, RECIPE, LASTDATATMST " +
            "FROM GPTDB_USPC.dbo.TF2_NPW_CHART WITH (NOLOCK) " +
            "WHERE UPDATE_TIME >= @p0 AND UPDATE_TIME < @p1 " +
            "AND MONITOR_TYPE IN ('NORMAL','PM') " +
            "AND ISNULL(CHART_DESC,'') <> 'Engineering' " +
            "AND CHART_TYPE IN ('C-C','XBAR') " +
            "AND ISNULL(PROCESSUNIT,'') NOT LIKE '*%'";
            
        var rows = new List<Dictionary<string, object>>();
        
        ConnectionStringSettings cs = ConfigurationManager.ConnectionStrings["EMST"];
        string connStr = (cs != null && !string.IsNullOrWhiteSpace(cs.ConnectionString)) 
            ? cs.ConnectionString 
            : "Server=UMCESIDB02;Database=GPTPoCDB;User ID=GPTPoCDBUser;Password=DB02.2026;TrustServerCertificate=True;";

        using (SqlConnection conn = new SqlConnection(connStr))
        {
            conn.Open();
            using (SqlCommand cmd = conn.CreateCommand())
            {
                cmd.CommandType = CommandType.Text;
                cmd.CommandText = sql;
                cmd.CommandTimeout = 120;
                cmd.Parameters.AddWithValue("@p0", weekStart);
                cmd.Parameters.AddWithValue("@p1", weekEndExcl);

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

        var ser = new JavaScriptSerializer { MaxJsonLength = int.MaxValue };
        Response.Write(ser.Serialize(new Dictionary<string, object> {
            { "ok", true },
            { "rows", rows }
        }));
    }

    private void HandlePort()
    {
        DateTime refDate;
        if (!DateTime.TryParse(Request.QueryString["date"], out refDate)) refDate = DateTime.Today;
        int diff = (((int)refDate.DayOfWeek) - ((int)DayOfWeek.Tuesday) + 7) % 7;
        DateTime weekStart = refDate.Date.AddDays(-diff);
        DateTime weekEndExcl = weekStart.AddDays(7);

        string sql =
            "SELECT DISTINCT c.LOT, CONVERT(varchar(10), c.UPDATE_TIME, 23) AS UPDATE_TIME, lh.PORTID, " +
            "CASE WHEN c.CHART_TYPE = 'C-C' THEN 'A' ELSE 'N' END AS BLK " +
            "FROM GPTDB_USPC.dbo.TF2_NPW_CHART c WITH (NOLOCK) " +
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
            "AND ISNULL(c.PROCESSUNIT,'') NOT LIKE '*%' " +
            "AND (c.PROCESSUNIT LIKE 'APF-%' OR c.PROCESSUNIT LIKE 'BLOKCVD-%' " +
            "OR c.PROCESSUNIT LIKE 'TEOSPE-%' OR c.PROCESSUNIT LIKE 'ULKCVD-%' " +
            "OR c.PROCESSUNIT LIKE 'OXSE-%')";

        var rows = new List<Dictionary<string, object>>();
        ConnectionStringSettings cs = ConfigurationManager.ConnectionStrings["EMST"];
        string connStr = (cs != null && !string.IsNullOrWhiteSpace(cs.ConnectionString))
            ? cs.ConnectionString
            : "Server=UMCESIDB02;Database=GPTPoCDB;User ID=GPTPoCDBUser;Password=DB02.2026;TrustServerCertificate=True;";
        using (SqlConnection conn = new SqlConnection(connStr))
        {
            conn.Open();
            using (SqlCommand cmd = conn.CreateCommand())
            {
                cmd.CommandType = CommandType.Text;
                cmd.CommandText = sql;
                cmd.CommandTimeout = 120;
                cmd.Parameters.AddWithValue("@p0", weekStart);
                cmd.Parameters.AddWithValue("@p1", weekEndExcl);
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
        var ser = new JavaScriptSerializer { MaxJsonLength = int.MaxValue };
        Response.Write(ser.Serialize(new Dictionary<string, object> {
            { "ok", true }, { "rows", rows }
        }));
    }

    private void HandleWaferCount()
    {
        const string sql = @"
SELECT EQPID, METERTYPE, COALESCE(NULLIF(LASTREADINGVALUE, 0), DATA_VAL) AS LASTVALUE
FROM GPTDB_EAS.dbo.XSITEUSAGEMETER_P14 WITH (NOLOCK)
WHERE (EQPID LIKE 'APF-%' OR EQPID LIKE 'BLOKCVD-%' OR EQPID LIKE 'TEOSPE-%' OR EQPID LIKE 'ULKCVD-%' OR EQPID LIKE 'OXSE-%')

  AND (METERTYPE LIKE '%WET%CLEAN%' OR METERTYPE LIKE '%WET%CLN%' OR METERTYPE IN ('BUFFER_WET_CLEAN','SLIT_VALVE_DOOR','SLIT_VALUE','SLIT_VALVE','DOOR','FACE_PLATE','HEATER_BASE','MAINFOLD','WET_CLEAN','WAFERCOUNT','LASTVALUE'))
UNION ALL
SELECT EQPID, METERTYPE, COALESCE(NULLIF(LASTREADINGVALUE, 0), DATA_VAL) AS LASTVALUE
FROM GPTDB_EAS.dbo.XSITEUSAGEMETER_P56 WITH (NOLOCK)
WHERE (EQPID LIKE 'APF-%' OR EQPID LIKE 'BLOKCVD-%' OR EQPID LIKE 'TEOSPE-%' OR EQPID LIKE 'ULKCVD-%' OR EQPID LIKE 'OXSE-%')

  AND (METERTYPE LIKE '%WET%CLEAN%' OR METERTYPE LIKE '%WET%CLN%' OR METERTYPE IN ('BUFFER_WET_CLEAN','SLIT_VALVE_DOOR','SLIT_VALUE','SLIT_VALVE','DOOR','FACE_PLATE','HEATER_BASE','MAINFOLD','WET_CLEAN','WAFERCOUNT','LASTVALUE'))";

        var rows = new List<Dictionary<string, object>>();
        ConnectionStringSettings cs = ConfigurationManager.ConnectionStrings["EMST"];
        string connStr = (cs != null && !string.IsNullOrWhiteSpace(cs.ConnectionString))
            ? cs.ConnectionString
            : "Server=UMCESIDB02;Database=GPTPoCDB;User ID=GPTPoCDBUser;Password=DB02.2026;TrustServerCertificate=True;";

        using (SqlConnection conn = new SqlConnection(connStr))
        using (SqlCommand cmd = new SqlCommand(sql, conn))
        {
            cmd.CommandTimeout = 120;
            conn.Open();
            using (SqlDataReader rdr = cmd.ExecuteReader())
            {
                while (rdr.Read())
                {
                    var row = new Dictionary<string, object>(StringComparer.OrdinalIgnoreCase);
                    row["EQPID"] = rdr.IsDBNull(0) ? null : rdr.GetValue(0);
                    row["METERTYPE"] = rdr.IsDBNull(1) ? null : rdr.GetValue(1);
                    row["LASTVALUE"] = rdr.IsDBNull(2) ? null : rdr.GetValue(2);
                    rows.Add(row);
                }
            }
        }

        var ser = new JavaScriptSerializer { MaxJsonLength = int.MaxValue };
        Response.Write(ser.Serialize(new Dictionary<string, object> {
            { "ok", true }, { "rows", rows }
        }));
    }

    private static string JsonEscape(string s)
    {
        if (s == null) return "";
        return s.Replace("\\", "\\\\").Replace("\"", "\\\"").Replace("\n", "\\n").Replace("\r", "");
    }
}
