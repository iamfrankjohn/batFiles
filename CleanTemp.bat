@echo off
title Windows 11 Auto Cleaner
color 0a

echo ===========================================
echo   FULLY AUTOMATED WINDOWS 11 CLEANUP
echo ===========================================
echo.

:: ============================================================
:: 1. Delete User & System Temp Files
:: ============================================================
echo Deleting temp files...
del /s /f /q "%temp%\*.*" >nul 2>&1
rd /s /q "%temp%" >nul 2>&1
del /s /f /q "C:\Windows\Temp\*.*" >nul 2>&1
rd /s /q "C:\Windows\Temp" >nul 2>&1

:: ============================================================
:: 2. Delete Prefetch
:: ============================================================
echo Deleting Prefetch files...
del /s /f /q "C:\Windows\Prefetch\*.*" >nul 2>&1

:: ============================================================
:: 3. Clean Windows Update Cache
:: ============================================================
echo Cleaning Windows Update cache...
net stop wuauserv >nul 2>&1
net stop bits >nul 2>&1
rd /s /q "C:\Windows\SoftwareDistribution\Download" >nul 2>&1
net start wuauserv >nul 2>&1
net start bits >nul 2>&1

:: ============================================================
:: 4. Empty Recycle Bin
:: ============================================================
echo Emptying Recycle Bin...
rd /s /q %systemdrive%\$Recycle.bin >nul 2>&1

:: ============================================================
:: 5. Clear Delivery Optimization
:: ============================================================
echo Clearing Delivery Optimization cache...
rd /s /q "C:\Windows\SoftwareDistribution\DeliveryOptimization" >nul 2>&1

:: ============================================================
:: 6. Delete Windows.old if exists
:: ============================================================
if exist "C:\Windows.old" (
    echo Deleting Windows.old...
    takeown /F C:\Windows.old /R /D Y >nul 2>&1
    icacls C:\Windows.old /grant administrators:F /T >nul 2>&1
    rd /s /q "C:\Windows.old" >nul 2>&1
)

:: ============================================================
:: 7. Auto Disk Cleanup (no selection)
:: ============================================================
echo Running silent Disk Cleanup...
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VolumeCaches\Active Setup Temp Folders" /v StateFlags65535 /t REG_DWORD /d 2 /f >nul
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VolumeCaches\Temporary Files" /v StateFlags65535 /t REG_DWORD /d 2 /f >nul
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VolumeCaches\Recycle Bin" /v StateFlags65535 /t REG_DWORD /d 2 /f >nul
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VolumeCaches\Temporary Setup Files" /v StateFlags65535 /t REG_DWORD /d 2 /f >nul
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VolumeCaches\Windows Error Reporting Files" /v StateFlags65535 /t REG_DWORD /d 2 /f >nul
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VolumeCaches\Update Cleanup" /v StateFlags65535 /t REG_DWORD /d 2 /f >nul
cleanmgr /sagerun:65535 >nul 2>&1

:: ============================================================
:: 8. Clear Logs & Crash Dumps
:: ============================================================
echo Deleting crash dumps and logs...
del /s /f /q "C:\Windows\Minidump\*.*" >nul 2>&1
del /s /f /q "C:\Windows\Logs\*.*" >nul 2>&1

echo.
echo ===========================================
echo    FULLY AUTOMATED CLEANUP COMPLETED
echo ===========================================
exit
