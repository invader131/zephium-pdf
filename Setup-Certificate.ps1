# Creates a local certificate authority and a localhost server certificate
# for the HTTPS mode of the helper. Requires OpenSSL on PATH.
#
# After running this, run Trust-Certificate.cmd once and confirm the Windows
# dialog. Without that step the helper simply uses plain HTTP.

$ErrorActionPreference = "Stop"
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
Push-Location $here
try {
    if (-not (Get-Command openssl -ErrorAction SilentlyContinue)) {
        throw "OpenSSL was not found on PATH."
    }

    openssl req -x509 -newkey rsa:2048 -sha256 -days 3650 -nodes `
        -keyout ca-key.pem -out ca.pem -subj "/CN=Zephium Local PDF CA" `
        -addext "basicConstraints=critical,CA:TRUE" `
        -addext "keyUsage=critical,keyCertSign,cRLSign"

    openssl req -newkey rsa:2048 -nodes -keyout server-key.pem -out server.csr `
        -subj "/CN=localhost"

    "subjectAltName=DNS:localhost,IP:127.0.0.1`nbasicConstraints=CA:FALSE`nkeyUsage=digitalSignature,keyEncipherment`nextendedKeyUsage=serverAuth" |
        Set-Content server.ext -NoNewline

    openssl x509 -req -in server.csr -CA ca.pem -CAkey ca-key.pem -CAcreateserial `
        -out server-cert.pem -days 3650 -sha256 -extfile server.ext

    openssl x509 -in ca.pem -outform der -out ca.cer

    Write-Host "Certificates created. Now run Trust-Certificate.cmd and click Yes."
} finally {
    Pop-Location
}
