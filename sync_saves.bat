@echo off
chcp 65001 >nul
setlocal

:: --- CONFIGURATION ---
set "REPO_DIR=%~dp0"
set "KEY_PATH=%~dp0..\nfsu2_key"
set "GIT_PATH=%~dp0..\PortableGit\cmd"
set "REPO_URL=git@github.com:vvld7/memcards.git"
set "ZIP_URL=https://github.com"

set "PATH=%GIT_PATH%;%PATH%"
set "GIT_SSH_COMMAND=ssh -i "%KEY_PATH%" -o IdentitiesOnly=yes -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"

cd /d "%REPO_DIR%"

:: Clean up stray NUL file if created earlier
if exist "NUL" del /f /q "\\?\%REPO_DIR%NUL" >nul 2>&1

:: Check if PortableGit is available
where git >nul 2>&1
if errorlevel 1 (
    echo [WARNING] PortableGit not found at "%GIT_PATH%".
    echo Only public ZIP download [Option 2] will work without PortableGit.
    echo.
    pause
    goto MENU
)

:: Auto-initialize Git repository if not done yet
if not exist ".git" (
    echo [Setup] Initializing Git inside memcards...
    git init
    git config user.name "vvld7"
    git config user.email "vvld7@://github.com"
    git branch -M main
    git remote add origin "%REPO_URL%"
) else (
    git remote set-url origin "%REPO_URL%"
)

:: Keep .gitignore updated (backs up sync_saves.bat, blocks keys & PortableGit)
(
    echo PortableGit/
    echo nfsu2_key*
    echo NUL
) > .gitignore

:MENU
cls
echo ==================================================
echo      PCSX2 Memory Card Sync (vvld7/memcards)
echo ==================================================
echo  Folder: %REPO_DIR%
echo.
echo  [1] PUSH  - Upload memcards + sync_saves.bat
echo  [2] PULL  - Download latest from GitHub
echo  [3] CHECK - View local files ^& Git status
echo  [4] EXIT
echo ==================================================
set /p choice="Choose an option (1-4): "

if "%choice%"=="1" goto PUSH
if "%choice%"=="2" goto PULL
if "%choice%"=="3" goto CHECK
if "%choice%"=="4" exit /b
goto MENU

:PUSH
if not exist "%KEY_PATH%" (
    echo.
    echo [ERROR] SSH key not found at: "%KEY_PATH%"
    echo Make sure 'nfsu2_key' is placed one folder above 'memcards'.
    pause
    goto MENU
)
echo.
echo [1/3] Staging memory cards and sync_saves.bat...
git add -A
git status -s
echo.
echo [2/3] Committing changes...
git commit -m "PCSX2 Memcards & Script Update - %date% %time%"
echo.
echo [3/3] Pushing to GitHub...
git push -u origin main
echo.
echo DONE!
pause
goto MENU

:PULL
where git >nul 2>&1
if errorlevel 1 goto PULL_ZIP

echo.
echo Pulling latest files from GitHub...
git fetch origin main
git reset --hard origin/main
echo.
echo DONE! Memory cards updated.
echo (If sync_saves.bat was updated, close and reopen it to use the new version.)
pause
goto MENU

:PULL_ZIP
echo.
echo Downloading public ZIP fallback (no Git/Key required)...
set "TEMP_ZIP=%TEMP%\memcards_sync.zip"
set "TEMP_EXT=%TEMP%\memcards_ext"
curl -L -s "%ZIP_URL%" -o "%TEMP_ZIP%"
if exist "%TEMP_EXT%" rmdir /s /q "%TEMP_EXT%"
powershell -NoProfile -Command "Expand-Archive -Path '%TEMP_ZIP%' -DestinationPath '%TEMP_EXT%' -Force"
for /d %%D in ("%TEMP_EXT%\*") do (
    xcopy "%%D\*" "%REPO_DIR%" /E /Y /Q >nul
)
del "%TEMP_ZIP%" >nul 2>&1
rmdir /s /q "%TEMP_EXT%" >nul 2>&1
echo DONE! Latest files extracted into memcards.
pause
goto MENU

:CHECK
echo.
echo --- Files in memcards ---
dir /b
echo.
echo --- Git Status ---
git status
echo.
pause
goto MENU
