@echo off
setlocal
rem Startet Kiro-Codex fuer genau eine Agentbus-Aufgabe. Aufruf: tools\agentbus\kiro_task.cmd <Nummer>
rem Sandbox workspace-write (nur Projektordner, kein Netz), Befehle ohne Rueckfrage nur darin. Nie mehr als ein Lauf.
set "ID=%~1"
if "%ID%"=="" (echo FEHLER: Aufgabennummer fehlt & exit /b 2)
for /f "delims=0123456789" %%x in ("%ID%") do (echo FEHLER: Aufgabennummer muss eine Zahl sein & exit /b 2)
rem Optional 2. Argument "godot": nur fuer diesen Lauf zusaetzlich %APPDATA%\Godot beschreibbar (Godot-Tests, user://).
set "EXTRA="
if /i "%~2"=="godot" set "EXTRA=--add-dir "%APPDATA%\Godot""
if not "%~2"=="" if not defined EXTRA (echo FEHLER: 2. Argument darf nur godot sein & exit /b 2)
for %%I in ("%~dp0..\..") do set "ROOT=%%~fI"
if not exist "%ROOT%\.agentbus" mkdir "%ROOT%\.agentbus"
mkdir "%ROOT%\.agentbus\kiro.lock" 2>nul || (echo FEHLER: Es laeuft schon ein Kiro-Lauf ^(.agentbus\kiro.lock^) & exit /b 3)
call "%USERPROFILE%\.local\bin\kirocodex.cmd" exec -C "%ROOT%" -s workspace-write -c approval_policy="never" -c project_doc_max_bytes=0 %EXTRA% -o "%ROOT%\.agentbus\kiro_%ID%.txt" "Agentbus-Aufgabe %ID%. 1) claim_task(%ID%) aufrufen, die Antwort ist die Aufgabe; lies sonst nichts dazu. 2) Nur die dort erlaubten Dateien aendern; keine Dateien suchen, kein Projekt analysieren. 3) Pruefbefehle genau einmal ausfuehren. Fehlt ein Programm oder Werkzeug: sofort update_task(%ID%, blocked, Grund) und beenden, keine Alternativen suchen. 4) Sonst complete_task(%ID%, Dateien: ... / Aenderungen: ... / Tests: Befehl - letzte Zeile / Offen: ...). Keine weiteren Nachrichten, keine Commits." < NUL
set "RC=%errorlevel%"
rmdir "%ROOT%\.agentbus\kiro.lock"
exit /b %RC%
