param(
    [Parameter(Mandatory = $true)]
    [string]$Path
)

$ErrorActionPreference = "Stop"

$helperDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$share     = Join-Path $env:LOCALAPPDATA "Temp\opencode\pdf-share"
$exe       = Join-Path $env:LOCALAPPDATA "Zephium\zephium-desktop.exe"
$port      = 8765

if (-not (Test-Path -LiteralPath $Path)) { exit 1 }

# Use HTTPS only when our local CA is already trusted by Windows.
$trusted = $null -ne (@(
    Get-ChildItem Cert:\CurrentUser\Root -ErrorAction SilentlyContinue
    Get-ChildItem Cert:\LocalMachine\Root -ErrorAction SilentlyContinue
) | Where-Object { $_.Subject -like "*Zephium Local PDF CA*" } | Select-Object -First 1)
$scheme = if ($trusted) { "https" } else { "http" }

New-Item -ItemType Directory -Force -Path $share | Out-Null
$hash = (Get-FileHash -Algorithm SHA1 -LiteralPath $Path).Hash.Substring(0, 10).ToLower()
$leaf = (Split-Path -Leaf $Path) -replace '[^\w\.\-]', '_'
$name = "$hash-$leaf"
Copy-Item -LiteralPath $Path -Destination (Join-Path $share $name) -Force

$base = "${scheme}://localhost:$port/"
$up = $false
try {
    Invoke-WebRequest -Uri ($base + $name) -UseBasicParsing -TimeoutSec 8 | Out-Null
    $up = $true
} catch {
    $up = $false
}

if (-not $up) {
    Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue |
        ForEach-Object { Stop-Process -Id $_.OwningProcess -Force -ErrorAction SilentlyContinue }
    Start-Process -FilePath "python" `
        -ArgumentList @("`"$(Join-Path $helperDir 'serve.py')`"", "$port", "$scheme") `
        -WindowStyle Hidden
    Start-Sleep -Milliseconds 1500
}

Start-Process -FilePath $exe -ArgumentList @("$base$name")
