@echo off

if /I "%~1"=="--dry-run" set DRY_RUN=1

REM --- Check if loopMIDI is already running ---
tasklist /FI "IMAGENAME eq loopMIDI.exe" | find /I "loopMIDI.exe" >nul

if errorlevel 1 (
    echo loopMIDI not running ^> starting it...
    if not "%DRY_RUN%"=="1" (
        start "" "C:\Program Files (x86)\Tobias Erichsen\loopMIDI\loopMIDI.exe"
    )
) else (
    echo loopMIDI already running.
)

if not "%DRY_RUN%"=="1" (
    timeout /t 3 >nul
) else (
    echo DRY RUN: skipping loopMIDI startup wait.
)

REM --- Check if Rekordbox is running and kill it ---
tasklist /FI "IMAGENAME eq rekordbox.exe" | find /I "rekordbox.exe" >nul

if not errorlevel 1 (
    echo Rekordbox is running ^> closing it...
    if not "%DRY_RUN%"=="1" (
        taskkill /IM rekordbox.exe /F
        timeout /t 3 >nul
    ) else (
        echo DRY RUN: skipping Rekordbox shutdown.
    )
) else (
    echo Rekordbox not running.
)

exit /b 0