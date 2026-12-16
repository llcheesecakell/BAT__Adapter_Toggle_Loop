@echo off
setlocal enabledelayedexpansion
title Adapter Toggle Loop

:: ===== Auto-elevate to Administrator =====
fltmc >nul 2>&1
if %errorlevel% neq 0 (
    if /i "%~1"=="elevated" (
        echo Could not get administrator rights.
        echo Right-click this file and choose "Run as administrator".
        pause
        exit /b
    )
    echo Requesting administrator rights...
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -ArgumentList 'elevated' -Verb RunAs"
    exit /b
)

:: ===== List network adapters =====
:menu
cls
set count=0
echo Available network adapters:
echo.
for /f "tokens=1,2,3*" %%a in ('netsh interface show interface') do (
    if /i "%%a"=="Enabled"  call :add "%%d" "%%a"
    if /i "%%a"=="Disabled" call :add "%%d" "%%a"
)

if %count% equ 0 (
    echo No adapters found.
    pause
    exit /b
)

:: ===== Choose adapter =====
echo.
:choose
set "CHOICE="
set /p "CHOICE=Choose adapter number (1-%count%): "
echo !CHOICE!| findstr /r "^[0-9][0-9]*$" >nul || (echo Please enter a number. & goto choose)
if !CHOICE! lss 1 (echo Number out of range. & goto choose)
if !CHOICE! gtr %count% (echo Number out of range. & goto choose)
set "ADAPTER=!ADAPTER_%CHOICE%!"

:: ===== Time format hint =====
echo.
echo **************************************************
echo *  HOW TO TYPE THE TIME                          *
echo *                                                *
echo *    5m  =  5 minutes                            *
echo *    5h  =  5 hours                              *
echo *                                                *
echo *  Example:                                      *
echo *    How long should the adapter stay OFF? 5m    *
echo *    How long should the adapter stay ON?  2h    *
echo *                                                *
echo *  Maximum: 27h                                  *
echo **************************************************
echo.

:: ===== Ask for wait times =====
call :ask OFF "How long should the adapter stay OFF? "
call :ask ON  "How long should the adapter stay ON?  "

:: ===== Divider and start =====
echo.
echo ------------------------------------------------
echo Adapter : !ADAPTER!
echo OFF time: !OFF_TXT!
echo ON time : !ON_TXT!
echo ------------------------------------------------
echo.

:loop
:: Disable adapter
color b
echo Disabling adapter "!ADAPTER!"...
netsh interface set interface "!ADAPTER!" admin=disabled

:: Wait while adapter is disabled
color c
echo Adapter is OFF. Waiting !OFF_TXT!...
timeout /t !OFF_SEC! /nobreak

:: Re-enable adapter
color b
echo Re-enabling adapter "!ADAPTER!"...
netsh interface set interface "!ADAPTER!" admin=enabled

:: Wait before the next cycle
color a
echo Adapter is ON. Waiting !ON_TXT! before the next cycle...
timeout /t !ON_SEC! /nobreak

:: Repeat
color 07
echo Repeating the cycle...
echo ------------------------------------------------
goto loop

:: ===== Subroutines =====
:add
set /a count+=1
set "ADAPTER_%count%=%~1"
echo   [%count%] %~1  (%~2)
goto :eof

:ask
set "INPUT="
set /p "INPUT=%~2"
echo !INPUT!| findstr /r /i "^[1-9][0-9]*[mh]$" >nul || (echo Invalid. Type a number followed by m or h, like 5m or 2h. & goto ask)
set "UNIT=!INPUT:~-1!"
set "NUM=!INPUT:~0,-1!"
if "!NUM:~4!" neq "" (echo That number is too big. Maximum is 27h. & goto ask)
if /i "!UNIT!"=="h" (
    set /a SECS=NUM*3600
    set "TXT=!NUM! hour(s)"
) else (
    set /a SECS=NUM*60
    set "TXT=!NUM! minute(s)"
)
if !SECS! gtr 99999 (echo Too long. Maximum is 27h. & goto ask)
set "%~1_SEC=!SECS!"
set "%~1_TXT=!TXT!"
goto :eof
