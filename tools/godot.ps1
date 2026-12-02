# Findet die Godot-4.7.2-Konsolenversion. Reihenfolge:
#   1. Umgebungsvariable GODOT
#   2. build\godot\Godot_v4.7.2-stable_win64_console.exe im Projekt (liegt schon dort, nicht im Git)
#   3. "godot" im PATH
function Get-Godot {
    if ($env:GODOT -and (Test-Path $env:GODOT)) { return $env:GODOT }
    $local = Join-Path (Split-Path $PSScriptRoot -Parent) "build\godot\Godot_v4.7.2-stable_win64_console.exe"
    if (Test-Path $local) { return $local }
    $cmd = Get-Command godot -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    throw "Godot 4.7.2 nicht gefunden. Lege die *_console.exe nach build\godot\ oder setze die Umgebungsvariable GODOT."
}
