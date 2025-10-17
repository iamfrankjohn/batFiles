@echo off
title Clear Windows Defender Protection History
echo ============================================
echo   Clearing Protection History Logs...
echo ============================================

:: Disable error messages and delete all files in Service folder
del "C:\ProgramData\Microsoft\Windows Defender\Scans\History\Service\*" /s /f /q

echo.
echo Protection History has been cleared.
pause
