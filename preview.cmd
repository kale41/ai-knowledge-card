@echo off
rem ------------------------------------------------------------
rem  Double-click to open index.html in Edge or Chrome.
rem  (Pure ASCII on purpose: batch files break on UTF-8 Chinese.)
rem ------------------------------------------------------------

set "PAGE=%~dp0index.html"

if not exist "%PAGE%" (
  echo index.html not found next to this script.
  pause
  exit /b 1
)

set "BROWSER="
for %%P in (
  "%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe"
  "%ProgramFiles%\Microsoft\Edge\Application\msedge.exe"
  "%ProgramFiles%\Google\Chrome\Application\chrome.exe"
  "%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe"
  "%LOCALAPPDATA%\Google\Chrome\Application\chrome.exe"
) do (
  if exist %%P if not defined BROWSER set "BROWSER=%%~P"
)

if defined BROWSER (
  start "" "%BROWSER%" "%PAGE%"
) else (
  echo Browser not found, falling back to system default...
  start "" "%PAGE%"
)
