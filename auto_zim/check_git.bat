@echo off
echo ========================================
echo Git Installation Checker
echo ========================================
echo.

REM Check if git is installed
where git >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo [X] Git is NOT installed
    echo.
    echo ========================================
    echo INSTALLATION REQUIRED
    echo ========================================
    echo.
    echo To push to GitHub, you need to install Git first.
    echo.
    echo OPTION 1: Install Git (Command Line)
    echo   1. Visit: https://git-scm.com/download/win
    echo   2. Download and run the installer
    echo   3. Use default settings
    echo   4. Restart PowerShell after installation
    echo.
    echo OPTION 2: Use GitHub Desktop (Easier)
    echo   1. Visit: https://desktop.github.com/
    echo   2. Download and install GitHub Desktop
    echo   3. Sign in with your GitHub account
    echo   4. Add this folder and publish
    echo.
    echo After installing, restart PowerShell and try again!
    echo.
    echo ========================================
    pause
    exit /b 1
) else (
    echo [OK] Git is installed!
    echo.
    git --version
    echo.
    echo You can now use push_to_github.bat
    echo.
    pause
)

