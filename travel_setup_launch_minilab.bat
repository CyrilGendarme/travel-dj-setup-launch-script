@echo off
set PYTHON=C:\Users\User\AppData\Local\Programs\Python\Python313\python.exe

echo Starting Minilab setup...

REM --- Check if loopMIDI is already running ---
tasklist /FI "IMAGENAME eq loopMIDI.exe" | find /I "loopMIDI.exe" >nul

if errorlevel 1 (
    echo loopMIDI not running → starting it...
    start "" "C:\Program Files (x86)\Tobias Erichsen\loopMIDI\loopMIDI.exe"
    timeout /t 3
)

REM --- Configure virtual MIDI ports for Minilab-only setup ---
echo Checking virtual MIDI port configuration...
set RESTART_LOOPMIDI=0

REM Ensure Virtual Minilab3 exists
reg query "HKCU\Software\Tobias Erichsen\loopMIDI\Ports" /v "Virtual Minilab3" >nul 2>&1
if errorlevel 1 (
    echo Creating virtual port: Virtual Minilab3...
    reg add "HKCU\Software\Tobias Erichsen\loopMIDI\Ports" /v "Virtual Minilab3" /t REG_DWORD /d 1 /f
    set RESTART_LOOPMIDI=1
) else (
    echo Virtual port Virtual Minilab3 already configured.
)

REM Remove PIONEER DDJ-SX if it exists
reg query "HKCU\Software\Tobias Erichsen\loopMIDI\Ports" /v "PIONEER DDJ-SX" >nul 2>&1
if not errorlevel 1 (
    echo Removing virtual port: PIONEER DDJ-SX...
    reg delete "HKCU\Software\Tobias Erichsen\loopMIDI\Ports" /v "PIONEER DDJ-SX" /f
    set RESTART_LOOPMIDI=1
) else (
    echo Virtual port PIONEER DDJ-SX not present, nothing to remove.
)

if "%RESTART_LOOPMIDI%"=="1" (
    echo Restarting loopMIDI to apply port changes...
    taskkill /IM loopMIDI.exe /F >nul 2>&1
    timeout /t 1 >nul
    start "" "C:\Program Files (x86)\Tobias Erichsen\loopMIDI\loopMIDI.exe"
    timeout /t 4
)

REM --- List MIDI devices ---
echo Listing MIDI devices...
%PYTHON% -c "import mido; print('--- INPUTS ---'); print('\n'.join(mido.get_input_names())); print('--- OUTPUTS ---'); print('\n'.join(mido.get_output_names()))"

echo ----------------------------------------

REM --- Check REQUIRED Minilab MIDI devices ---
echo Checking required Minilab MIDI devices...

%PYTHON% -c "import mido,sys;inputs=mido.get_input_names();outputs=mido.get_output_names();ok_in=any(i.startswith('Minilab3 MIDI') for i in inputs);ok_out=any(o.startswith('Virtual Minilab3') for o in outputs);sys.exit(0 if (ok_in and ok_out) else 1)"

if errorlevel 1 (
    echo ERROR: Missing required Minilab MIDI devices:
    echo  - Input:  Minilab3 MIDI
    echo  - Output: Virtual Minilab3
    echo Aborting execution.
    pause
    exit /b
)

echo Minilab devices OK.

REM --- Launch Minilab script ---
start "" "%PYTHON%" "C:\Users\User\Desktop\ProjetsIT\RekordJog_Minilab\Arturia_Minilab3.py"

echo Minilab script launched.
pause
exit
