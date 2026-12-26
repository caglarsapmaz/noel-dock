using System;
using System.Net;
using System.Reflection;
using System.Text.RegularExpressions;

/// GitHub'daki son sürümü sorar; bu sürümden yeniyse haber verir. İnternet yoksa sessizce geçer.
static class Guncelleme
{
    public const string Sayfa = "https://github.com/caglarsapmaz/noel-dock/releases/latest";

    public static void Bak(Action<string> yeni)
    {
        var w = new WebClient();
        w.Headers[HttpRequestHeader.UserAgent] = "NoelBaba"; // GitHub zorunlu tutar
        w.DownloadStringCompleted += (s, e) =>
        {
            w.Dispose();
            if (e.Error == null && Yenisi(e.Result, Assembly.GetExecutingAssembly().GetName().Version) is string v) yeni(v);
        };
        w.DownloadStringAsync(new Uri("https://api.github.com/repos/caglarsapmaz/noel-dock/releases/latest"));
    }

    public static string Yenisi(string json, Version bu)
    {
        var m = Regex.Match(json, "\"tag_name\"\\s*:\\s*\"v?([0-9.]+)\"");
        return m.Success && Version.TryParse(m.Groups[1].Value, out var v) && v > bu ? m.Groups[1].Value : null;
    }
}
