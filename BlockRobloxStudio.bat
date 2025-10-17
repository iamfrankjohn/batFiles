@echo off
setlocal enabledelayedexpansion

echo =======================================
echo   Roblox Studio Full Uninstaller & Blocker
echo =======================================
echo.

:: Step 1: Try uninstall via Windows Installer
echo Attempting to uninstall Roblox Studio from system...
wmic product where "Name like 'Roblox Studio%%'" call uninstall /nointeractive >nul 2>&1

:: Step 2: Delete leftover Roblox Studio files
set "roblox=%LocalAppData%\Roblox\Versions"
for /d %%i in ("%roblox%\*") do (
    if exist "%%i\RobloxStudioLauncherBeta.exe" (
        echo Deleting Roblox Studio launcher in %%i...
        del /f /q "%%i\RobloxStudioLauncherBeta.exe"
    )
    if exist "%%i\RobloxStudio" (
        echo Deleting RobloxStudio folder in %%i...
        rmdir /s /q "%%i\RobloxStudio"
    )
    :: Create read-only folder to block reinstall
    if not exist "%%i\RobloxStudio" (
        echo Creating fake read-only RobloxStudio folder in %%i to block reinstall...
        mkdir "%%i\RobloxStudio"
        attrib +r "%%i\RobloxStudio"
    )
)

:: Step 3: Optional cleanup of old shortcuts
echo Removing Roblox Studio shortcuts from desktop and start menu...
del /f /q "%UserProfile%\Desktop\Roblox Studio.lnk"
del /f /q "%AppData%\Microsoft\Windows\Start Menu\Programs\Roblox Studio.lnk"

echo.
echo Roblox Studio has been fully uninstalled and blocked.
pause
