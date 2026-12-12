@echo off
setlocal

set "HTTP_PROXY="
set "HTTPS_PROXY="
set "ALL_PROXY="

call %*

set "EXIT_CODE=%ERRORLEVEL%"
endlocal & exit /b %EXIT_CODE%