@echo off
rem Earphone Volume Limiter - stop it now (it will still start again with Windows)
powershell -NoProfile -ExecutionPolicy Bypass -Command "Get-CimInstance Win32_Process | Where-Object { $_.Name -eq 'powershell.exe' -and $_.ProcessId -ne $PID -and ($_.CommandLine -like '*EarphoneLimiter.ps1*' -or $_.CommandLine -like '*Volume_Limiter*') } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force }"
echo Earphone Volume Limiter stopped.
timeout /t 2 >nul
