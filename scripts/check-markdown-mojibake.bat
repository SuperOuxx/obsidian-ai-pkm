@echo off
setlocal

set SCRIPT_DIR=%~dp0
set ROOT_DIR=%SCRIPT_DIR%..

python "%SCRIPT_DIR%check-markdown-mojibake.py" --root "%ROOT_DIR%" %*
