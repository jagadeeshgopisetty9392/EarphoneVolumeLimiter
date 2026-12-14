@echo off
rem Earphone Volume Limiter - check if it is installed, running and set to start with Windows
if not exist "%~dp0EarphoneLimiter.ps1" (
  echo EarphoneLimiter.ps1 not found. Keep all project files in the same folder.
  pause
  exit /b 1
)
set "EL_MODE=status"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0EarphoneLimiter.ps1"
pause
