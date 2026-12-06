@echo off
rem Earphone Volume Limiter - install / update and start
rem Double-click this once. After that it starts by itself with Windows.
if not exist "%~dp0EarphoneLimiter.ps1" (
  echo EarphoneLimiter.ps1 not found. Keep all project files in the same folder.
  pause
  exit /b 1
)
set "EL_MODE=install"
start "" /min powershell -STA -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0EarphoneLimiter.ps1"
exit /b
