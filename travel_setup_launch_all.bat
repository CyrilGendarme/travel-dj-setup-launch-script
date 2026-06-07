@echo off
set PYTHON=C:\Users\User\AppData\Local\Programs\Python\Python313\python.exe

echo Starting everything...

REM --- Check if loopMIDI is already running ---
tasklist /FI "IMAGENAME eq loopMIDI.exe" | find /I "loopMIDI.exe" >nul

if errorlevel 1 (
    echo loopMIDI not running → starting it...
    start "" "C:\Program Files (x86)\Tobias Erichsen\loopMIDI\loopMIDI.exe"
) else (
    echo loopMIDI already running.
)

timeout /t 3

REM --- Check if Rekordbox is running and kill it ---
tasklist /FI "IMAGENAME eq rekordbox.exe" | find /I "rekordbox.exe" >nul

if not errorlevel 1 (
    echo Rekordbox is running → closing it...
    taskkill /IM rekordbox.exe /F
    timeout /t 3
) else (
    echo Rekordbox not running.
)

REM --- List MIDI devices using mido ---
echo Listing MIDI devices...
%PYTHON% -c "import mido; print('--- INPUTS ---'); print('\n'.join(mido.get_input_names())); print('--- OUTPUTS ---'); print('\n'.join(mido.get_output_names()))"

echo ----------------------------------------

REM --- Ensure virtual MIDI ports exist in loopMIDI registry ---
echo Checking virtual MIDI port configuration...
set RESTART_LOOPMIDI=0

reg query "HKCU\Software\Tobias Erichsen\loopMIDI\Ports" /v "PIONEER DDJ-SX" >nul 2>&1
if errorlevel 1 (
    echo Creating virtual port: PIONEER DDJ-SX...
    reg add "HKCU\Software\Tobias Erichsen\loopMIDI\Ports" /v "PIONEER DDJ-SX" /t REG_DWORD /d 1 /f
    set RESTART_LOOPMIDI=1
) else (
    echo Virtual port PIONEER DDJ-SX already configured.
)

reg query "HKCU\Software\Tobias Erichsen\loopMIDI\Ports" /v "Virtual Minilab3" >nul 2>&1
if errorlevel 1 (
    echo Creating virtual port: Virtual Minilab3...
    reg add "HKCU\Software\Tobias Erichsen\loopMIDI\Ports" /v "Virtual Minilab3" /t REG_DWORD /d 1 /f
    set RESTART_LOOPMIDI=1
) else (
    echo Virtual port Virtual Minilab3 already configured.
)

if "%RESTART_LOOPMIDI%"=="1" (
    echo Restarting loopMIDI to activate new virtual ports...
    taskkill /IM loopMIDI.exe /F >nul 2>&1
    timeout /t 1 >nul
    start "" "C:\Program Files (x86)\Tobias Erichsen\loopMIDI\loopMIDI.exe"
    timeout /t 4
)

REM --- Check REQUIRED MIDI devices ---
echo Checking required MIDI devices...

%PYTHON% -c "import mido,sys;inputs=mido.get_input_names();outputs=mido.get_output_names();ok_in=any(i.startswith('DJControl Inpulse 200 Mk2') for i in inputs);ok_out=any(o.startswith('PIONEER DDJ-SX') for o in outputs);sys.exit(0 if (ok_in and ok_out) else 1)"

if errorlevel 1 (
    echo ERROR: Missing required MIDI devices:
    echo  - Input: DJControl Inpulse 200 Mk2
    echo  - Output: PIONEER DDJ-SX
    echo Aborting execution.
    pause
    exit /b
)

echo Required MIDI devices OK.

REM --- Check OPTIONAL Minilab devices ---
%PYTHON% -c "import mido,sys;inputs=mido.get_input_names();outputs=mido.get_output_names();ok_in=any(i.startswith('Minilab3 MIDI') for i in inputs);ok_out=any(o.startswith('Virtual Minilab3') for o in outputs);sys.exit(0 if (ok_in and ok_out) else 1)"

if errorlevel 1 (
    echo WARNING: Minilab devices not found → skipping Minilab script.
    set RUN_MINILAB=0
) else (
    echo Minilab devices OK.
    set RUN_MINILAB=1
)

REM --- Run Python scripts ---
start "" "%PYTHON%" "C:\Users\User\Desktop\ProjetsIT\RekordJog_DJControl\RekordJog_DJControl.py"

if "%RUN_MINILAB%"=="1" (
    start "" "%PYTHON%" "C:\Users\User\Desktop\ProjetsIT\RekordJog_Minilab\Arturia_Minilab3.py"
)

@REM For startup sequences purposes, launch of Rekordbox is now done by RekordJog_Minilab

@REM timeout /t 3

@REM REM --- Launch Rekordbox ---
@REM start "" "C:\Program Files\rekordbox\rekordbox 7.2.11\rekordbox.exe"

echo All programs launched.
pause
exit