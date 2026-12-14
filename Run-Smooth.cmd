@echo off
setlocal
rem GTX 1080 Ti / Ryzen 5 5600 performance-first profile.
rem Performance-first target: 30 real frames/s, MVFG 2x; prioritize stable pacing over sharpness.
rem Keep the game folder remembered by game-path.txt, as Run-Pascal.cmd does.

set "GAME=%~1"
set "LARP_RESOLUTION=%~2"

if defined GAME (
    if exist "%GAME%\." (
        set "GAMEDIR=%GAME%"
    ) else (
        set "GAMEDIR=%~dp1"
    )
) else (
    if exist "%~dp0game-path.txt" (
        for /f "usebackq delims=" %%p in (`powershell -NoProfile -Command "(Get-Content '%~dp0game-path.txt' -Raw | ConvertFrom-Json).folder"`) do set "GAMEDIR=%%p"
    )
)

if not defined GAMEDIR (
    echo Usage: Run-Smooth.cmd "F:\Games\YourGameFolder"
    echo Or import the game folder once with scripts\import-game.ps1.
    pause
    exit /b 1
)

set "GAME_EXE=%GAMEDIR%\game_scarlett_master.exe"
if not exist "%GAME_EXE%" (
    echo No game_scarlett_master.exe in "%GAMEDIR%"
    pause
    exit /b 1
)

if "%LARP_RESOLUTION%"=="" set "LARP_RESOLUTION=1600x900"

if exist "%~dp0fsr\amd_fidelityfx_loader_dx12.dll" set "LARP_FSR_PATH=%~dp0fsr"

rem --- performance-first image workload: lower render resolution and softer output ---
set "LARP_UPSCALER=fsr"
set "LARP_UPSCALER_SCALE=0.7"
set "LARP_SHARPENING=0.0"
set "LARP_TEXTURE_DETAIL=0"

rem 30 real fps + 2x MVFG = up to 60 presented frames/s.
rem Prefer the lower generation ratio for steadier motion and fewer artifacts.
set "LARP_FRAME_RATE=30"
set "LARP_FRAME_GENERATOR=mvfg"
set "LARP_FRAME_GENERATION=2x"
set "LARP_FG_HUDLESS=1"
rem Keep camera-turn reset off: it was visually worse in this setup.
rem set "LARP_FG_TURN_RESET=8"

rem Pascal-specific distant shadow reduction.
set "GTX10_OMBRES=far"
set "LARP_REFLEX=boost"
set "LARP_DISPLAY_MODE=windowed"
set "LARP_PROMPTS=xbox"
set "LARP_FIRST_PERSON=0"

rem Keep the known-working Pascal ambient-light setup.
set "LARP_AMBIENT=0.8"
set "LARP_AMBIENT_ASIDE=1"
if exist "%~dp0ambient-live.txt" set "LARP_AMBIENT_LIVE=%~dp0ambient-live.txt"

set "LARP_SKIP_PIPELINES=f22a76fcb967ee59,b58eb3ca6ee46427,f607780aa8e502d0"
set "LARP_SKIP_INTRO=1"

rem Move queue submission preparation off the title thread to reduce CPU-side submission stalls.
rem The layer drains at present/fence boundaries to preserve queue and fence ordering.
set "LARP_SUBMIT_AHEAD=1"

rem Log only real long gaps; do not add per-frame diagnostic overhead.
set "LARP_HITCH_MS=70"

"%~dp0vodka.exe" run "%GAME_EXE%" --execute --console series-s
exit /b %ERRORLEVEL%
