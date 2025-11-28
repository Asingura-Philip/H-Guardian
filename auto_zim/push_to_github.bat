@echo off
echo ========================================
echo GitHub Push Script for Auto Zim
echo ========================================
echo.

REM Check if git is installed
where git >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo ========================================
    echo ERROR: Git is not installed!
    echo ========================================
    echo.
    echo You tried to configure Git with username: wangobinicholas
    echo But Git needs to be installed first!
    echo.
    echo QUICK INSTALL:
    echo   1. Download: https://git-scm.com/download/win
    echo   2. Run installer (use defaults)
    echo   3. RESTART PowerShell/terminal
    echo   4. Then configure:
    echo      git config --global user.name "wangobinicholas"
    echo      git config --global user.email "your.email@example.com"
    echo.
    echo ALTERNATIVE: Use GitHub Desktop
    echo   Download: https://desktop.github.com/
    echo   (No command line needed!)
    echo.
    echo ========================================
    pause
    exit /b 1
)

echo [1/5] Checking git status...
git status >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo Initializing git repository...
    git init
)

echo.
echo [2/5] Adding all files...
git add .

echo.
echo [3/5] Creating commit...
git commit -m "Update: Harmony Guardian project with ESP8266 dashboard integration" 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo No changes to commit, or commit already exists.
)

echo.
echo [4/5] Checking remote repository...
git remote get-url origin >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo.
    echo ========================================
    echo REMOTE REPOSITORY NOT CONFIGURED
    echo ========================================
    echo.
    echo Please provide your GitHub repository URL.
    echo Example: https://github.com/yourusername/auto_zim.git
    echo.
    set /p REPO_URL="Enter your GitHub repository URL: "
    if "!REPO_URL!"=="" (
        echo No URL provided. Exiting.
        pause
        exit /b 1
    )
    git remote add origin !REPO_URL!
    echo Remote added successfully!
)

echo.
echo [5/5] Pushing to GitHub...
git branch -M main 2>nul
git push -u origin main

if %ERRORLEVEL% EQU 0 (
    echo.
    echo ========================================
    echo SUCCESS! Files pushed to GitHub!
    echo ========================================
) else (
    echo.
    echo ========================================
    echo ERROR: Push failed!
    echo ========================================
    echo.
    echo Possible issues:
    echo - Authentication required (use Personal Access Token)
    echo - Remote repository doesn't exist
    echo - Network connection issue
    echo.
    echo Try running these commands manually:
    echo   git push -u origin main
    echo.
)

echo.
pause

