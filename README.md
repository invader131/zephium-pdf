# Zephium PDF Helper

Zephium can display PDFs that come from a web URL, but it does not accept local
files: dragging a PDF onto the window, `Ctrl+O` and `file:///...` paths do
nothing. This helper makes a double-clicked PDF open in Zephium anyway.

1. The PDF is copied into a local folder.
2. A tiny local web server is started for that folder (reused if already running).
3. Zephium is opened at `http://localhost:8765/...` or `https://localhost:8765/...`.

The `.pdf` handler is a small native launcher (`ZephiumPdf.exe`): it opens
without a console window, carries the Zephium icon, and starts in milliseconds.

## Requirements

- Windows with Zephium installed for the current user
  (`%LOCALAPPDATA%\Zephium\zephium-desktop.exe`).
- PowerShell 5.1 or newer.
- Python 3 (for the local server).
- The .NET Framework C# compiler (`csc.exe`) that ships with Windows, to build
  the launcher.
- OpenSSL only if you want the HTTPS mode (see below).

## Setup

```powershell
powershell -ExecutionPolicy Bypass -File .\Register-PdfHandler.ps1
```

The script builds `ZephiumPdf.exe` if needed and registers the handler. Then
right-click a PDF -> **Open with** -> **Choose another app** ->
**Zephium PDF Viewer** -> **Always**, or set it in
Settings -> Apps -> Default apps -> **Zephium PDF Viewer**.

Windows does not allow a program to silently take over a file association, so
this one-time confirmation is required.

## The "not secure" label

Plain `http://localhost` is shown as "not secure" even though the traffic never
leaves the machine. To remove the label, use HTTPS with a certificate that
Windows trusts:

```powershell
powershell -ExecutionPolicy Bypass -File .\Setup-Certificate.ps1
```

Then run `Trust-Certificate.cmd` once and confirm the Windows dialog. The
launcher detects the trusted certificate and automatically switches to
`https://localhost`.

## Files

| File | Purpose |
| --- | --- |
| `ZephiumPdfLauncher.cs` | Source of the windowless `.pdf` handler. |
| `Build-Launcher.ps1` | Extracts the Zephium icon and compiles `ZephiumPdf.exe`. |
| `serve.py` | Local static file server (HTTP, or HTTPS with the local certificate). |
| `Register-PdfHandler.ps1` | Registers the handler in `HKCU` (per-user, reversible). |
| `Setup-Certificate.ps1` | Creates the local CA and `localhost` certificate. |
| `Trust-Certificate.cmd` | Imports `ca.cer` into the current user's trusted roots. |

## Notes

- The server listens on `127.0.0.1` only; nothing is exposed to the network.
- Generated keys and certificates are ignored by `.gitignore` and must never
  be committed.
- Uninstalling: delete the registry keys mentioned at the top of
  `Register-PdfHandler.ps1` and remove the helper folder.

## License

MIT - see [LICENSE](LICENSE).
