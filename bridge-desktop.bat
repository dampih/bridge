@echo off
setlocal
title Bridge Desktop
pushd "%~dp0" || goto :failed

where npm.cmd >nul 2>&1
if errorlevel 1 (
    echo Node.js and npm are required. Install Node.js 22.12 or later.
    goto :failed_in_repo
)

if not exist "desktop\node_modules\.bin\electron.cmd" (
    echo Desktop dependencies are missing. Run this command in the Bridge folder first:
    echo   npm --prefix desktop ci
    goto :failed_in_repo
)

call npm --prefix desktop start
if errorlevel 1 goto :failed_in_repo
popd
exit /b 0

:failed_in_repo
popd
:failed
pause
exit /b 1
