@echo off
REM Obsidian PKM Setup Script for Claude Code and Codex on Windows
REM This script automates the initial setup of your PKM system

setlocal enabledelayedexpansion

REM Colors setup (Windows 10+)
echo.

echo =====================================
echo   Obsidian PKM Setup for Claude and Codex
echo   Version 1.0 for Windows
echo =====================================
echo.

REM Step 1: Check Prerequisites
echo Step 1: Checking Prerequisites
echo ==============================

REM Check for Git
where git >nul 2>nul
if %errorlevel%==0 (
    echo [OK] Git is installed
    git --version
) else (
    echo [ERROR] Git is not installed
    echo Please install Git from: https://git-scm.com/
    pause
    exit /b 1
)

set CLAUDE_AVAILABLE=0
set CODEX_AVAILABLE=0

REM Check for Claude Code
where claude >nul 2>nul
if %errorlevel%==0 (
    echo [OK] Claude Code is installed
    set CLAUDE_AVAILABLE=1
) else (
    echo [WARNING] Claude Code CLI not found
    echo Install from: https://code.claude.com/docs
)

REM Check for Codex
where codex >nul 2>nul
if %errorlevel%==0 (
    echo [OK] Codex is installed
    set CODEX_AVAILABLE=1
) else (
    echo [WARNING] Codex CLI not found
)

if "!CLAUDE_AVAILABLE!!CODEX_AVAILABLE!"=="00" (
    set /p CONTINUE="Continue without Claude Code or Codex? (y/n): "
    if /i not "!CONTINUE!"=="y" exit /b 1
)

echo.

REM Step 2: Get Vault Location
echo Step 2: Choose Vault Location
echo ==============================

set DEFAULT_VAULT=%USERPROFILE%\Documents\ObsidianPKM
set /p VAULT_PATH="Where should we create your vault? [%DEFAULT_VAULT%]: "
if "%VAULT_PATH%"=="" set VAULT_PATH=%DEFAULT_VAULT%

REM Check if directory exists
if exist "%VAULT_PATH%" (
    echo [WARNING] Directory already exists: %VAULT_PATH%
    set /p USE_EXISTING="Use existing directory? Files may be overwritten (y/n): "
    if /i not "!USE_EXISTING!"=="y" (
        echo Setup cancelled
        pause
        exit /b 1
    )
) else (
    mkdir "%VAULT_PATH%"
    echo [OK] Created vault directory: %VAULT_PATH%
)

echo.

REM Step 3: Copy Vault Template
echo Step 3: Setting Up Vault Structure
echo ===================================

set SCRIPT_DIR=%~dp0
set TEMPLATE_DIR=%SCRIPT_DIR%..\vault-template

echo Copying template files...
xcopy /E /I /Y "%TEMPLATE_DIR%\*" "%VAULT_PATH%\" >nul 2>nul
echo [OK] Vault structure created

if not exist "%VAULT_PATH%\.claude" mkdir "%VAULT_PATH%\.claude"
if not exist "%VAULT_PATH%\.codex" mkdir "%VAULT_PATH%\.codex"
if not exist "%VAULT_PATH%\.agents" mkdir "%VAULT_PATH%\.agents"

if exist "%VAULT_PATH%\.claude\skills" rmdir /S /Q "%VAULT_PATH%\.claude\skills" >nul 2>nul
if exist "%VAULT_PATH%\.agents\skills" rmdir /S /Q "%VAULT_PATH%\.agents\skills" >nul 2>nul
if exist "%VAULT_PATH%\.codex\skills" rmdir /S /Q "%VAULT_PATH%\.codex\skills" >nul 2>nul

mklink /D "%VAULT_PATH%\.claude\skills" "%VAULT_PATH%\skills" >nul 2>nul
if %errorlevel%==0 (
    echo [OK] Linked .claude\skills to skills
) else (
    mklink /J "%VAULT_PATH%\.claude\skills" "%VAULT_PATH%\skills" >nul 2>nul
    if %errorlevel%==0 (
        echo [OK] Linked .claude\skills to skills via junction
    ) else (
        xcopy /E /I /Y "%VAULT_PATH%\skills" "%VAULT_PATH%\.claude\skills" >nul 2>nul
        echo [WARNING] Could not create link for .claude\skills - copied skills instead
    )
)

mklink /D "%VAULT_PATH%\.agents\skills" "%VAULT_PATH%\skills" >nul 2>nul
if %errorlevel%==0 (
    echo [OK] Linked .agents\skills to skills
) else (
    mklink /J "%VAULT_PATH%\.agents\skills" "%VAULT_PATH%\skills" >nul 2>nul
    if %errorlevel%==0 (
        echo [OK] Linked .agents\skills to skills via junction
    ) else (
        xcopy /E /I /Y "%VAULT_PATH%\skills" "%VAULT_PATH%\.agents\skills" >nul 2>nul
        echo [WARNING] Could not create link for .agents\skills - copied skills instead
    )
)

mklink /D "%VAULT_PATH%\.codex\skills" "%VAULT_PATH%\.agents\skills" >nul 2>nul
if %errorlevel%==0 (
    echo [OK] Linked legacy .codex\skills to .agents\skills
) else (
    mklink /J "%VAULT_PATH%\.codex\skills" "%VAULT_PATH%\.agents\skills" >nul 2>nul
    if %errorlevel%==0 (
        echo [OK] Linked legacy .codex\skills to .agents\skills via junction
    ) else (
        xcopy /E /I /Y "%VAULT_PATH%\skills" "%VAULT_PATH%\.codex\skills" >nul 2>nul
        echo [WARNING] Could not create legacy link for .codex\skills - copied skills instead
    )
)

echo.

REM Step 4: Set Up AI Agent Files
echo Step 4: Setting Up AI Agent Files
echo ===================================

if "!CLAUDE_AVAILABLE!"=="1" (
    REM Shared skills are linked into .claude\skills during setup
    REM Just need to initialize Claude
    cd /d "%VAULT_PATH%"
    
    REM Check if the Claude skills link is in place
    if exist "%VAULT_PATH%\.claude\skills" (
        echo [OK] Claude skills are available
    ) else (
        echo [WARNING] Claude skills link not found
    )
    
    REM Initialize Claude in vault
    claude init >nul 2>nul
    if errorlevel 1 (
        echo [WARNING] Claude Code initialization did not complete. You can run 'claude init' inside "%VAULT_PATH%" later.
    ) else (
        echo [OK] Claude Code initialized in vault
    )
) else (
    echo [WARNING] Skipping Claude Code setup - not installed
)

if "!CODEX_AVAILABLE!"=="1" (
    echo [OK] Codex is available - use AGENTS.md, .codex\config.toml, and the linked .agents\skills directory
    echo [NOTE] A legacy .codex\skills link is also created during the migration
    echo [NOTE] Native Windows Codex sessions do not run hooks yet, even though .codex\hooks.json is prepared
) else (
    echo [NOTE] AGENTS.md, .codex\config.toml, .codex\hooks.json, and .agents\skills were prepared even though Codex is not installed yet
    echo [NOTE] A legacy .codex\skills link is also created during the migration
)

echo.

REM Step 5: Initialize Git
echo Step 5: Git Repository Setup
echo ============================

cd /d "%VAULT_PATH%"

if exist .git (
    echo [WARNING] Git repository already exists
) else (
    git init >nul
    if errorlevel 1 (
        echo [ERROR] Failed to initialize Git repository
        pause
        exit /b 1
    ) else (
        echo [OK] Git repository initialized
    )
)

REM Configure Git
set /p GIT_NAME="Enter your name for Git commits: "
set /p GIT_EMAIL="Enter your email for Git commits: "

if not "%GIT_NAME%"=="" (
    git config user.name "%GIT_NAME%"
    echo [OK] Git user name set
)

if not "%GIT_EMAIL%"=="" (
    git config user.email "%GIT_EMAIL%"
    echo [OK] Git user email set
)

REM Initial commit
git add . >nul 2>nul
git commit -m "Initial PKM setup" >nul 2>nul
if errorlevel 1 (
    echo [WARNING] Nothing to commit
) else (
    echo [OK] Initial commit created
)

echo.

REM Step 6: GitHub Setup (Optional)
echo Step 6: GitHub Integration - Optional
echo ======================================

set /p SETUP_GITHUB="Do you want to set up GitHub integration? (y/n): "
if /i "%SETUP_GITHUB%"=="y" (
    set /p GITHUB_URL="Enter your GitHub repository URL (or press Enter to skip): "
    
    if not "!GITHUB_URL!"=="" (
        git remote add origin "!GITHUB_URL!" 2>nul || git remote set-url origin "!GITHUB_URL!"
        echo [OK] GitHub remote configured
        
        set "PUSH_SUCCESS=0"
        set /p PUSH_NOW="Push to GitHub now? (y/n): "
        if /i "!PUSH_NOW!"=="y" (
            set "CURRENT_BRANCH="
            for /f "delims=" %%I in ('git branch --show-current 2^>nul') do set "CURRENT_BRANCH=%%I"
            if not defined CURRENT_BRANCH (
                for /f "delims=" %%I in ('git symbolic-ref --short HEAD 2^>nul') do set "CURRENT_BRANCH=%%I"
            )
            if not defined CURRENT_BRANCH set "CURRENT_BRANCH=main"

            git push -u origin "!CURRENT_BRANCH!" >nul 2>nul
            if errorlevel 1 (
                echo [WARNING] Push failed - the remote repository may already have content
                echo.
                echo How would you like to proceed?
                echo   1^) Force push ^(overwrites remote content - use for fresh vault repos^)
                echo   2^) Skip ^(push manually later^)
                set /p PUSH_CHOICE="Choose [1/2]: "
                echo.

                if "!PUSH_CHOICE!"=="1" (
                    echo [WARNING] Force pushing will overwrite any existing content in the remote repository
                    set /p CONFIRM_FORCE="Are you sure? (y/n): "
                    if /i "!CONFIRM_FORCE!"=="y" (
                        git push -u origin "!CURRENT_BRANCH!" --force >nul 2>nul
                        if errorlevel 1 (
                            echo [ERROR] Force push failed
                        ) else (
                            echo [OK] Force pushed to GitHub
                            set "PUSH_SUCCESS=1"
                        )
                    ) else (
                        echo [NOTE] Skipping push
                    )
                ) else (
                    echo [NOTE] Skipping push. You can push manually later with:
                    echo   cd "%VAULT_PATH%" ^&^& git push -u origin !CURRENT_BRANCH!
                )
            ) else (
                echo [OK] Pushed to GitHub
                set "PUSH_SUCCESS=1"
            )
        )
        
        REM Set up GitHub Action only if push succeeded
        if "!PUSH_SUCCESS!"=="1" (
            mkdir "%VAULT_PATH%\.github\workflows" 2>nul
            copy "%SCRIPT_DIR%..\github-actions\claude.yml" "%VAULT_PATH%\.github\workflows\" >nul
            echo [OK] GitHub Action workflow copied
            echo.
            echo [WARNING] GitHub Actions requires a Claude Code OAuth token to work
            echo.
            echo To set up the token:
            echo   1. Get your token from: https://code.claude.com/docs/en/github-actions
            echo   2. Go to your repo: !GITHUB_URL!/settings/secrets/actions
            echo   3. Click 'New repository secret'
            echo   4. Name: CLAUDE_CODE_OAUTH_TOKEN
            echo   5. Value: [paste your token]
            echo.
            set /p OPEN_TOKEN_PAGE="Open token setup page in browser? (y/n): "
            if /i "!OPEN_TOKEN_PAGE!"=="y" (
                start "" "https://code.claude.com/docs/en/github-actions" >nul 2>nul
            )
        )
    )
)

echo.

REM Step 7: Personalization
echo Step 7: Initial Personalization
echo ================================

echo.
echo What's your personal mission or life purpose?
echo Example: Build meaningful technology while maintaining balance
set /p MISSION="Your mission: "

if defined MISSION (
    set "MISSION_VALUE=!MISSION!"
    set "TARGET_CLAUDE=%VAULT_PATH%\CLAUDE.md"
    set "TARGET_AGENTS=%VAULT_PATH%\AGENTS.md"
    powershell -NoProfile -Command ^
        "$mission = [Environment]::GetEnvironmentVariable('MISSION_VALUE');" ^
        "$targets = @([Environment]::GetEnvironmentVariable('TARGET_CLAUDE'), [Environment]::GetEnvironmentVariable('TARGET_AGENTS'));" ^
        "$patterns = @('\[CUSTOMIZE: Add your personal mission statement here\]', '\[CUSTOMIZE THIS: Add your personal mission statement or life purpose here\]');" ^
        "foreach ($path in $targets) { if (Test-Path -LiteralPath $path) { $content = Get-Content -LiteralPath $path -Raw; foreach ($pattern in $patterns) { $content = [regex]::Replace($content, $pattern, [System.Text.RegularExpressions.MatchEvaluator]{ param($m) $mission }, 1) }; Set-Content -LiteralPath $path -Encoding UTF8 -Value $content } }"
    if errorlevel 1 (
        echo [WARNING] Could not write personal mission automatically. Please update CLAUDE.md and AGENTS.md manually.
    ) else (
        echo [OK] Personal mission added
    )
)

echo.
echo What's your main focus right now?
set /p FOCUS="Current focus: "

REM Create first daily note (locale-agnostic date via PowerShell)
for /f %%I in ('powershell -NoProfile -Command "Get-Date -Format yyyy-MM-dd"') do set TODAY=%%I
set DAILY_NOTE=%VAULT_PATH%\Daily Notes\%TODAY%.md
set "CREATED_DAILY_NOTE=0"

if not exist "%DAILY_NOTE%" (
    echo Creating your first daily note...
    copy "%VAULT_PATH%\Templates\Daily Template.md" "%DAILY_NOTE%" >nul
    echo [OK] First daily note created: %TODAY%.md
    set "CREATED_DAILY_NOTE=1"
)

REM Inject focus into Today's Priority if provided
if "!CREATED_DAILY_NOTE!"=="1" if defined FOCUS (
    set "FOCUS_VALUE=!FOCUS!"
    set "TARGET_DAILY_NOTE=%DAILY_NOTE%"
    powershell -NoProfile -Command ^
        "$focus = [Environment]::GetEnvironmentVariable('FOCUS_VALUE');" ^
        "$dailyNote = [Environment]::GetEnvironmentVariable('TARGET_DAILY_NOTE');" ^
        "$content = Get-Content -LiteralPath $dailyNote -Raw;" ^
        "$content = [regex]::Replace($content, '\*\*Today''s Priority:\*\*', [System.Text.RegularExpressions.MatchEvaluator]{ param($m) '**Today''s Priority:** ' + $focus }, 1);" ^
        "Set-Content -LiteralPath $dailyNote -Encoding UTF8 -Value $content"
)

echo.

REM Step 8: Final Setup
echo Step 8: Finalizing Setup
echo ========================

REM Create a setup completion marker
echo Setup completed on %date% %time% > "%VAULT_PATH%\.setup_complete"

REM Commit personalization
cd /d "%VAULT_PATH%"
git add . >nul 2>nul
git commit -m "Personalized PKM setup" >nul 2>nul

echo.
echo =============================================
echo          Setup Complete!
echo =============================================
echo.
echo Your PKM system is ready at: %VAULT_PATH%
echo.
echo Next steps:
echo 1. Open Obsidian and select your vault folder
echo 2. Explore the Goals folder to set your objectives
echo 3. If using Claude, start with: claude code /daily
echo 4. If using Codex, open the vault, read AGENTS.md, and run the daily workflow from .agents\skills
echo 5. Codex defaults live in .codex\config.toml; Windows Codex sessions currently skip hooks
echo.
echo Quick Commands:
echo   cd "%VAULT_PATH%"      - Navigate to your vault
echo   claude code /onboard   - Claude onboarding
echo   claude code /daily     - Claude daily workflow
echo   codex                  - Start Codex, then point it at AGENTS.md
echo.
echo Read the documentation in docs\ for detailed guidance
echo.

REM Offer to open Obsidian
set /p OPEN_OBSIDIAN="Open Obsidian now? (y/n): "
if /i "!OPEN_OBSIDIAN!"=="y" (
    REM Try common install locations, then PATH
    if exist "%LOCALAPPDATA%\Programs\Obsidian\Obsidian.exe" (
        start "" "%LOCALAPPDATA%\Programs\Obsidian\Obsidian.exe"
    ) else if exist "%LOCALAPPDATA%\Obsidian\Obsidian.exe" (
        start "" "%LOCALAPPDATA%\Obsidian\Obsidian.exe"
    ) else (
        where obsidian >nul 2>nul && start "" obsidian
    )
    echo [OK] Obsidian launched
)

echo.
echo Happy note-taking!
echo.
pause
