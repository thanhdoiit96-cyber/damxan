param(
    [string]$Godot = 'C:\Users\ntdoi\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe'
)
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot -Parent
Push-Location $projectRoot
try {
    if (!(Test-Path '.godot/windows-templates/windows_release_x86_64.exe')) {
        throw 'Missing templates. Run: py tools/fetch_windows_templates.py'
    }
    New-Item -ItemType Directory -Force builds/windows, builds/qa | Out-Null
    foreach ($preset in @('Windows Prototype', 'Windows QA')) {
        $logName = if ($preset -eq 'Windows QA') { 'export-qa' } else { 'export-windows' }
        # Native stderr contains known environment diagnostics; inspect the log below.
        $ErrorActionPreference = 'Continue'
        $output = & $Godot --headless --path . --export-release $preset --log-file ".godot/$logName.log" 2>&1
        $code = $LASTEXITCODE
        $ErrorActionPreference = 'Stop'
        if ($code -ne 0 -or ($output | Select-String 'SCRIPT ERROR|Parse Error|Failed to export|Export failed')) {
            throw "Export failed: inspect .godot/$logName.log"
        }
    }
    Copy-Item '.godot/windows-templates/windows_release_x86_64_console.exe' 'builds/windows/DamXanPrototype.console.exe'
    Copy-Item '.godot/windows-templates/windows_release_x86_64_console.exe' 'builds/qa/DamXanQA.console.exe'
    Copy-Item 'tools/WINDOWS_README.txt' 'builds/windows/README.txt'
    Copy-Item 'docs/licenses/GODOT_LICENSE.txt' 'builds/windows/GODOT_LICENSE.txt'
    Copy-Item 'docs/licenses/GODOT_COPYRIGHT.txt' 'builds/windows/GODOT_COPYRIGHT.txt'
    Write-Output 'Built builds/windows/DamXanPrototype.exe and builds/qa/DamXanQA.exe'
} finally {
    Pop-Location
}
