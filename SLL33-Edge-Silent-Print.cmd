@echo off
setlocal
set "EDGE=%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe"
if not exist "%EDGE%" set "EDGE=%ProgramFiles%\Microsoft\Edge\Application\msedge.exe"
if not exist "%EDGE%" (
  echo Microsoft Edge 144 or newer is required.
  pause
  exit /b 1
)
if not exist "%~dp0SLL33-ticket.html" exit /b 1
set "POLICY=HKCU\Software\Policies\Microsoft\Edge"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0SLL33-Select-Printer.ps1"
if errorlevel 1 (
  pause
  exit /b 1
)
for /f "tokens=3" %%V in ('reg query "%POLICY%" /v SilentPrintingEnabled 2^>nul') do (
  if /i "%%V"=="0x1" goto launch
  echo SilentPrintingEnabled is already configured. Check edge://policy.
  pause
  exit /b 1
)
echo This enables silent printing for all Edge pages in your Windows account.
choice /c YN /m "Enable silent printing and open the SLL receipt"
if errorlevel 2 exit /b 0
reg add "%POLICY%" /v SilentPrintingEnabled /t REG_DWORD /d 1 /f
if errorlevel 1 (
  pause
  exit /b 1
)
:launch
start "" "%EDGE%" "%~dp0SLL33-ticket.html"
