# Builds ZephiumPdf.exe - a tiny windowless launcher for the .pdf handler.
# Requires the .NET Framework C# compiler that ships with Windows.

$ErrorActionPreference = "Stop"
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$zephium = Join-Path $env:LOCALAPPDATA "Zephium\zephium-desktop.exe"

if (-not (Test-Path $zephium)) { throw "Zephium is not installed for the current user." }

Add-Type -AssemblyName System.Drawing
$icon = [System.Drawing.Icon]::ExtractAssociatedIcon($zephium)
$iconPath = Join-Path $here "zephium.ico"
$stream = [System.IO.File]::Create($iconPath)
$icon.Save($stream)
$stream.Close()

$csc = Join-Path $env:SystemRoot "Microsoft.NET\Framework64\v4.0.30319\csc.exe"
if (-not (Test-Path $csc)) { $csc = Join-Path $env:SystemRoot "Microsoft.NET\Framework\v4.0.30319\csc.exe" }
if (-not (Test-Path $csc)) { throw "The .NET Framework C# compiler (csc.exe) was not found." }

$exePath = Join-Path $here "ZephiumPdf.exe"
& $csc /nologo /target:winexe /optimize+ "/win32icon:$iconPath" "/out:$exePath" (Join-Path $here "ZephiumPdfLauncher.cs")
if ($LASTEXITCODE -ne 0) { throw "Compilation failed." }

Write-Host "Built $exePath"
