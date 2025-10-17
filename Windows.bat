@echo off
:: Run as Administrator

echo ==========================================
echo Windows Update & OneDrive Toggle Script
echo ==========================================
echo.
echo 1. Disable Windows Update (with version lock)
echo 2. Enable Windows Update (remove lock)
echo 3. Remove OneDrive
echo 4. Restore OneDrive
echo.
set /p choice="Choose an option (1-4): "

if "%choice%"=="1" goto DISABLE_UPDATE
if "%choice%"=="2" goto ENABLE_UPDATE
if "%choice%"=="3" goto REMOVE_ONEDRIVE
if "%choice%"=="4" goto RESTORE_ONEDRIVE

echo Invalid choice!
pause
exit

::=======================
:DISABLE_UPDATE
echo ==========================================
echo Disabling Windows Update Services
echo ==========================================
sc stop wuauserv >nul 2>&1
sc config wuauserv start= disabled >nul 2>&1

sc stop UsoSvc >nul 2>&1
sc config UsoSvc start= disabled >nul 2>&1

sc stop WaaSMedicSvc >nul 2>&1
sc config WaaSMedicSvc start= disabled >nul 2>&1

echo Disabling Windows Update via Group Policy (Registry)
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" /v NoAutoUpdate /t REG_DWORD /d 1 /f >nul

echo Disabling Windows Update Scheduled Tasks
schtasks /Change /TN "\Microsoft\Windows\UpdateOrchestrator\Schedule Scan" /Disable >nul 2>&1
schtasks /Change /TN "\Microsoft\Windows\UpdateOrchestrator\USO_UxBroker" /Disable >nul 2>&1
schtasks /Change /TN "\Microsoft\Windows\UpdateOrchestrator\Reboot" /Disable >nul 2>&1
schtasks /Change /TN "\Microsoft\Windows\WindowsUpdate\sih" /Disable >nul 2>&1
schtasks /Change /TN "\Microsoft\Windows\WindowsUpdate\sihboot" /Disable >nul 2>&1

echo Applying Windows Version Lock (stay on current version)
for /f "tokens=4-5 delims=[.] " %%i in ('ver') do set WINVER=%%i
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /v TargetReleaseVersion /t REG_DWORD /d 1 /f >nul
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /v TargetReleaseVersionInfo /t REG_SZ /d %WINVER% /f >nul

echo Windows Update has been disabled and locked to version: %WINVER%
pause
exit

::=======================
:ENABLE_UPDATE
echo ==========================================
echo Enabling Windows Update Services
echo ==========================================
sc config wuauserv start= auto >nul 2>&1
sc start wuauserv >nul 2>&1

sc config UsoSvc start= auto >nul 2>&1
sc start UsoSvc >nul 2>&1

sc config WaaSMedicSvc start= auto >nul 2>&1
sc start WaaSMedicSvc >nul 2>&1

echo Enabling Windows Update via Group Policy (Registry)
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" /v NoAutoUpdate /t REG_DWORD /d 0 /f >nul

echo Enabling Windows Update Scheduled Tasks
schtasks /Change /TN "\Microsoft\Windows\UpdateOrchestrator\Schedule Scan" /Enable >nul 2>&1
schtasks /Change /TN "\Microsoft\Windows\UpdateOrchestrator\USO_UxBroker" /Enable >nul 2>&1
schtasks /Change /TN "\Microsoft\Windows\UpdateOrchestrator\Reboot" /Enable >nul 2>&1
schtasks /Change /TN "\Microsoft\Windows\WindowsUpdate\sih" /Enable >nul 2>&1
schtasks /Change /TN "\Microsoft\Windows\WindowsUpdate\sihboot" /Enable >nul 2>&1

echo Removing TargetReleaseVersion Lock (if any)
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /v TargetReleaseVersion /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /v TargetReleaseVersionInfo /f >nul 2>&1

echo Windows Update has been enabled.
echo Please restart your PC for all changes to take effect.
pause
exit

::=======================
:REMOVE_ONEDRIVE
echo ==========================================
echo Removing OneDrive
echo ==========================================
taskkill /f /im OneDrive.exe >nul 2>&1
taskkill /f /im explorer.exe >nul 2>&1

:: 64-bit system uninstall
if exist "%SystemRoot%\System32\OneDriveSetup.exe" (
    "%SystemRoot%\System32\OneDriveSetup.exe" /uninstall
)

:: 32-bit system uninstall
if exist "%SystemRoot%\SysWOW64\OneDriveSetup.exe" (
    "%SystemRoot%\SysWOW64\OneDriveSetup.exe" /uninstall
)

echo Cleaning leftover OneDrive folders...
rd "%UserProfile%\OneDrive" /Q /S >nul 2>&1
rd "C:\OneDriveTemp" /Q /S >nul 2>&1
rd "%LocalAppData%\Microsoft\OneDrive" /Q /S >nul 2>&1
rd "%ProgramData%\Microsoft OneDrive" /Q /S >nul 2>&1

echo Blocking OneDrive from coming back...
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\OneDrive" /v DisableFileSync /t REG_DWORD /d 1 /f >nul

start explorer.exe
echo OneDrive has been removed.
pause
exit

::=======================
:RESTORE_ONEDRIVE
echo ==========================================
echo Restoring OneDrive
echo ==========================================
:: Remove block policy
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\OneDrive" /v DisableFileSync /f >nul 2>&1

:: Reinstall OneDrive
if exist "%SystemRoot%\SysWOW64\OneDriveSetup.exe" (
    "%SystemRoot%\SysWOW64\OneDriveSetup.exe" /install
) else if exist "%SystemRoot%\System32\OneDriveSetup.exe" (
    "%SystemRoot%\System32\OneDriveSetup.exe" /install
)

echo OneDrive has been restored.
pause
exit
