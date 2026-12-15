# Registers "Zephium PDF Viewer" as a per-user .pdf handler.
# Reversible: delete HKCU\Software\Classes\Zephium.Pdf,
# HKCU\Software\ZephiumPdf and the ZephiumPdf value of RegisteredApplications.

$ErrorActionPreference = "Stop"

$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$helper = Join-Path $here "ZephiumPdf.ps1"
$exe = Join-Path $env:LOCALAPPDATA "Zephium\zephium-desktop.exe"
$powershell = Join-Path $env:SystemRoot "System32\WindowsPowerShell\v1.0\powershell.exe"

$command = "`"$powershell`" -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$helper`" `"%1`""

New-Item -Path "HKCU:\Software\Classes\Zephium.Pdf\shell\open\command" -Force | Out-Null
Set-ItemProperty -Path "HKCU:\Software\Classes\Zephium.Pdf" -Name "(default)" -Value "PDF in Zephium"
Set-ItemProperty -Path "HKCU:\Software\Classes\Zephium.Pdf" -Name "Icon" -Value $exe
Set-ItemProperty -Path "HKCU:\Software\Classes\Zephium.Pdf\shell\open\command" -Name "(default)" -Value $command

New-Item -Path "HKCU:\Software\Classes\.pdf\OpenWithProgids" -Force | Out-Null
New-ItemProperty -Path "HKCU:\Software\Classes\.pdf\OpenWithProgids" -Name "Zephium.Pdf" -PropertyType None -Value ([byte[]]@()) -Force | Out-Null

New-Item -Path "HKCU:\Software\ZephiumPdf\Capabilities\FileAssociations" -Force | Out-Null
Set-ItemProperty -Path "HKCU:\Software\ZephiumPdf\Capabilities" -Name "ApplicationName" -Value "Zephium PDF Viewer"
Set-ItemProperty -Path "HKCU:\Software\ZephiumPdf\Capabilities" -Name "ApplicationIcon" -Value $exe
Set-ItemProperty -Path "HKCU:\Software\ZephiumPdf\Capabilities\FileAssociations" -Name ".pdf" -Value "Zephium.Pdf"

New-Item -Path "HKCU:\Software\RegisteredApplications" -Force | Out-Null
Set-ItemProperty -Path "HKCU:\Software\RegisteredApplications" -Name "ZephiumPdf" -Value "Software\ZephiumPdf\Capabilities"

Write-Host "Registered. Right-click a PDF -> Open with -> Zephium PDF Viewer -> Always."
