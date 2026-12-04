@echo off
setlocal

:: --- CONFIGURATION ---
set "KEY_PATH=%~dp0nfsu2_key"
set "GIT_PATH=%~dp0PortableGit\cmd"
set "REPO_DIR=%~dp0memcards"
set "REPO_URL=git@github.com:vvld7/memcards.git"

set "PATH=%GIT_PATH%;%PATH%"
set "GIT_SSH_COMMAND=ssh -i "%KEY_PATH%" -o IdentitiesOnly=yes -o StrictHostKeyChecking=no -o UserKnownHostsFile=NUL"


if not exist "%REPO_DIR%" mkdir "%REPO_DIR%"
cd /d "%REPO_DIR%"

:: Auto-initialize git inside PCSX2\memcards if not done yet
if not exist ".git" (
    echo [Setup] Initializing Git inside memcards folder...
    git init
    git config user.name "vvld7"
    git config user.email "vvld7@://github.com"
    git branch -M main
    git remote add origin "%REPO_URL%"
) else (
    git remote set-url origin "%REPO_URL%"
)

:: Safety check: ensure private keys or PortableGit are never uploaded if placed inside memcards
if not exist ".gitignore" (
    (
        echo PortableGit/
        echo *key*
        echo *.bat
    ) > .gitignore
)

:MENU
cls
echo ==========================================
echo     PCSX2 Memory Card Sync (memcards)
echo ==========================================
echo  [1] PUSH  - Upload local memcards to GitHub
echo  [2] PULL  - Download latest memcards from GitHub
echo  [3] EXIT
echo ==========================================
set /p choice="Choose an option (1-3): "

if "%choice%"=="1" goto PUSH
if "%choice%"=="2" goto PULL
if "%choice%"=="3" exit /b
goto MENU

:PUSH
echo.
echo [1/3] Staging memory cards (.ps2)...
git add .
echo [2/3] Committing changes...
git commit -m "PCSX2 Memcard Update - %date% %time%"
echo [3/3] Pushing to vvld7/memcards...
git push -u origin main
echo.
echo DONE! Memory cards backed up to GitHub.
pause
goto MENU

:PULL
echo.
echo Pulling latest memory cards into PCSX2\memcards...
git fetch origin main
git reset --hard origin/main
echo.
echo DONE! Local memcards updated.
pause
goto MENU
