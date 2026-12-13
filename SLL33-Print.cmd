@echo off
setlocal
set "BROWSER=%ProgramFiles%\Google\Chrome\Application\chrome.exe"
if not exist "%BROWSER%" set "BROWSER=%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe"
if not exist "%BROWSER%" set "BROWSER=%LocalAppData%\Google\Chrome\Application\chrome.exe"
if not exist "%BROWSER%" (
  echo Google Chrome is required.
  pause
  exit /b 1
)
if not exist "%~dp0SLL33-ticket.html" (
  echo Extract the ZIP and keep SLL33-Print.cmd beside SLL33-ticket.html.
  pause
  exit /b 1
)
start "" "%BROWSER%" --user-data-dir="%~dp0SLL33-Chrome-Profile" --no-first-run --no-default-browser-check --kiosk --kiosk-printing "%~dp0SLL33-ticket.html"
