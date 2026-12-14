@echo off
rem Earphone Volume Limiter - remove completely
echo Removing Earphone Volume Limiter...
powershell -NoProfile -ExecutionPolicy Bypass -Command "Get-CimInstance Win32_Process | Where-Object { $_.Name -eq 'powershell.exe' -and $_.ProcessId -ne $PID -and ($_.CommandLine -like '*EarphoneLimiter.ps1*' -or $_.CommandLine -like '*Volume_Limiter*') } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force }"
del /q "%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\Earphone Volume Limiter.lnk" 2>nul
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v EarphoneVolumeLimiter /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run" /v EarphoneVolumeLimiter /f >nul 2>&1
schtasks /delete /tn "EarphoneVolumeLimiter" /f >nul 2>&1
powershell -NoProfile -Command "Remove-Item (Join-Path ([Environment]::GetFolderPath('Desktop')) 'Earphone Volume Limiter.lnk') -ErrorAction SilentlyContinue"
rmdir /s /q "%APPDATA%\EarphoneLimiter" 2>nul
echo Done. Earphone Volume Limiter has been removed.
pause
