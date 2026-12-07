@echo off
call "%~dp0Play TURN.cmd" -SelectRoom %*
exit /b %errorlevel%
