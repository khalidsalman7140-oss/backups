@echo off
setlocal EnableExtensions
chcp 65001 >nul
title Khaled Salman - GitHub Auto Push

cd /d "%~dp0"
for %%I in ("%CD%") do set "PROJECT=%%~nxI"
set "OWNER=khalidsalman7140-oss"
set "REPO=https://github.com/%OWNER%/%PROJECT%.git"

echo ==========================================
echo       KHALED SALMAN - AUTO GITHUB
echo       Project: %PROJECT%
echo ==========================================

where git >nul 2>&1 || (
    echo ERROR: Git is not installed.
    pause
    exit /b 1
)

where gh >nul 2>&1 || (
    echo ERROR: GitHub CLI is not installed.
    pause
    exit /b 1
)

gh auth status >nul 2>&1 || (
    echo ERROR: Sign in once using: gh auth login
    pause
    exit /b 1
)

for /f "delims=" %%U in ('gh api user --jq .login') do set "USER=%%U"
if /i not "%USER%"=="%OWNER%" (
    echo ERROR: Signed in as %USER%, expected %OWNER%.
    echo Run: gh auth switch --user %OWNER%
    pause
    exit /b 1
)

if not exist "exports" mkdir "exports"

if not exist ".gitignore" (
    >".gitignore" echo .env
    >>".gitignore" echo .venv/
    >>".gitignore" echo venv/
    >>".gitignore" echo __pycache__/
    >>".gitignore" echo *.pyc
    >>".gitignore" echo exports/*
    >>".gitignore" echo !exports/.gitkeep
    >>".gitignore" echo secrets/
    >>".gitignore" echo *.pem
    >>".gitignore" echo *.key
)
if not exist "exports\.gitkeep" type nul > "exports\.gitkeep"

if not exist "README.md" (
    >"README.md" echo # %PROJECT%
    >>"README.md" echo.
    >>"README.md" echo **Developer:** Khaled Salman - الباشمهندس خالد سلمان
    >>"README.md" echo.
    >>"README.md" echo ## English
    >>"README.md" echo Describe the project's purpose, features, requirements, and startup steps here.
    >>"README.md" echo.
    >>"README.md" echo ## العربية
    >>"README.md" echo اكتب هنا هدف المشروع وميزاته ومتطلباته وطريقة تشغيله.
)

if not exist ".git" git init
if errorlevel 1 goto error

git branch -M main
if errorlevel 1 goto error

git remote get-url origin >nul 2>&1
if errorlevel 1 (
    gh repo create "%OWNER%/%PROJECT%" --private
    if errorlevel 1 (
        echo Repository may already exist. Trying to connect...
    )
    git remote add origin "%REPO%" 2>nul
    if errorlevel 1 (
        git remote set-url origin "%REPO%"
        if errorlevel 1 goto error
    )
)

git add -A
if errorlevel 1 goto error

git diff --cached --quiet
if not errorlevel 1 (
    echo No new changes to commit.
) else (
    git commit -m "Update %PROJECT%"
    if errorlevel 1 goto error
)

git push -u origin main
if errorlevel 1 goto error

echo.
echo SUCCESS! Project uploaded:
echo https://github.com/%OWNER%/%PROJECT%
pause
exit /b 0

:error
echo.
echo Upload failed. Read the error above.
pause
exit /b 1