@echo off
setlocal EnableExtensions
call "%~dp0..\env_cfg.bat"
if errorlevel 1 exit /b %errorlevel%

set "I18N_DIR=%IPPONBOARD_ROOT_DIR%\i18n"
"%QTDIR%\bin\lupdate" -no-obsolete -locations none -no-recursive -sort-messages "%IPPONBOARD_ROOT_DIR%\base" "%IPPONBOARD_ROOT_DIR%\core" "%IPPONBOARD_ROOT_DIR%\widgets" -ts "%I18N_DIR%\de.ts" "%I18N_DIR%\nl.ts"
if errorlevel 1 exit /b %errorlevel%

pause

"%QTDIR%\bin\linguist" "%I18N_DIR%\de.ts" "%I18N_DIR%\nl.ts"
if errorlevel 1 exit /b %errorlevel%
if "%~1"=="--edit-only" exit /b 0

"%QTDIR%\bin\lrelease" -compress "%I18N_DIR%\de.ts" -qm "%I18N_DIR%\de.qm"
if errorlevel 1 exit /b %errorlevel%
"%QTDIR%\bin\lrelease" -compress "%I18N_DIR%\nl.ts" -qm "%I18N_DIR%\nl.qm"
