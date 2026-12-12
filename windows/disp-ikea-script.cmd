@echo off
rem Lanzador Windows para disp ikea script (delega en el .ps1 de esta carpeta)
setlocal
powershell -ExecutionPolicy Bypass -File "%~dp0disp-ikea-script.ps1" %*
exit /b %ERRORLEVEL%
