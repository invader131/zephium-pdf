@echo off
rem Trusts the local "Zephium Local PDF CA" so https://localhost pages show as secure.
rem Windows will ask you to confirm - click Yes.
certutil -user -addstore Root "%~dp0ca.cer"
echo.
pause
