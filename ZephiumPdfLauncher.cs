using System;
using System.Diagnostics;
using System.IO;
using System.Security.Cryptography;
using System.Security.Cryptography.X509Certificates;
using System.Threading;

[assembly: System.Reflection.AssemblyTitle("Zephium PDF Viewer")]
[assembly: System.Reflection.AssemblyDescription("Opens local PDF files in Zephium")]
[assembly: System.Reflection.AssemblyProduct("Zephium PDF Viewer")]
[assembly: System.Reflection.AssemblyCompany("Zephium PDF Helper contributors")]
[assembly: System.Reflection.AssemblyVersion("1.1.0.0")]
[assembly: System.Reflection.AssemblyFileVersion("1.1.0.0")]

static class Program
{
    const int Port = 8765;
    static readonly string HelperDir = AppDomain.CurrentDomain.BaseDirectory;
    static readonly string ShareDir = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), @"Temp\opencode\pdf-share");
    static readonly string ZephiumExe = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), @"Zephium\zephium-desktop.exe");

    [STAThread]
    static void Main(string[] args)
    {
        try { Run(args); }
        catch { }
    }

    static void Run(string[] args)
    {
        if (args.Length < 1 || !File.Exists(args[0])) return;

        Directory.CreateDirectory(ShareDir);

        string name = HashPrefix(args[0]) + "-" + Sanitize(Path.GetFileName(args[0]));
        string dest = Path.Combine(ShareDir, name);
        File.Copy(args[0], dest, true);

        string scheme = IsTrusted() ? "https" : "http";
        EnsureServer(scheme);

        string url = scheme + "://localhost:" + Port + "/" + Uri.EscapeDataString(name);
        Process.Start(new ProcessStartInfo(ZephiumExe, url) { UseShellExecute = true });
    }

    static string HashPrefix(string path)
    {
        using (SHA1 sha = SHA1.Create())
        using (FileStream fs = File.OpenRead(path))
        {
            byte[] hash = sha.ComputeHash(fs);
            return BitConverter.ToString(hash).Replace("-", "").Substring(0, 10).ToLowerInvariant();
        }
    }

    static string Sanitize(string name)
    {
        char[] invalid = Path.GetInvalidFileNameChars();
        foreach (char c in invalid) name = name.Replace(c, '_');
        return name;
    }

    static bool IsTrusted()
    {
        StoreLocation[] locations = new StoreLocation[] { StoreLocation.CurrentUser, StoreLocation.LocalMachine };
        foreach (StoreLocation location in locations)
        {
            try
            {
                using (X509Store store = new X509Store(StoreName.Root, location))
                {
                    store.Open(OpenFlags.ReadOnly | OpenFlags.OpenExistingOnly);
                    foreach (X509Certificate2 cert in store.Certificates)
                    {
                        if (cert.Subject.IndexOf("Zephium Local PDF CA", StringComparison.OrdinalIgnoreCase) >= 0) return true;
                    }
                }
            }
            catch { }
        }
        return false;
    }

    static void EnsureServer(string scheme)
    {
        string pidFile = Path.Combine(ShareDir, ".server.pid");
        string modeFile = Path.Combine(ShareDir, ".server.mode");

        if (File.Exists(pidFile) && File.Exists(modeFile) && File.ReadAllText(modeFile).Trim() == scheme)
        {
            int pid;
            if (int.TryParse(File.ReadAllText(pidFile).Trim(), out pid))
            {
                try
                {
                    Process p = Process.GetProcessById(pid);
                    if (!p.HasExited) return;
                }
                catch { }
            }
        }

        KillPort(Port);

        ProcessStartInfo psi = new ProcessStartInfo("python", "\"" + Path.Combine(HelperDir, "serve.py") + "\" " + Port + " " + scheme);
        psi.UseShellExecute = false;
        psi.CreateNoWindow = true;
        psi.WindowStyle = ProcessWindowStyle.Hidden;
        Process server = Process.Start(psi);
        Thread.Sleep(500);

        try
        {
            File.WriteAllText(pidFile, server.Id.ToString());
            File.WriteAllText(modeFile, scheme);
        }
        catch { }
    }

    static void KillPort(int port)
    {
        try
        {
            ProcessStartInfo psi = new ProcessStartInfo("netstat", "-ano");
            psi.UseShellExecute = false;
            psi.CreateNoWindow = true;
            psi.RedirectStandardOutput = true;
            Process p = Process.Start(psi);
            string output = p.StandardOutput.ReadToEnd();
            p.WaitForExit(2000);

            string marker = ":" + port;
            foreach (string raw in output.Split('\n'))
            {
                string line = raw.Trim();
                if (line.IndexOf("LISTENING", StringComparison.OrdinalIgnoreCase) < 0) continue;

                string[] parts = line.Split(new char[] { ' ' }, StringSplitOptions.RemoveEmptyEntries);
                if (parts.Length < 5) continue;
                if (!parts[1].EndsWith(marker, StringComparison.Ordinal)) continue;

                int pid;
                if (!int.TryParse(parts[parts.Length - 1], out pid)) continue;
                try { Process.GetProcessById(pid).Kill(); } catch { }
            }
        }
        catch { }
    }
}
