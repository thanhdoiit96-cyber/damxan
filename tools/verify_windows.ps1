param([switch]$Render)
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot -Parent
Push-Location $projectRoot
try {
    $savePath = ($projectRoot + '/.godot/export-progress.json').Replace('\', '/')
    foreach ($mode in @('write', 'read')) {
        $logPath = ($projectRoot + "/.godot/export-qa-$mode.log").Replace('\', '/')
        $runtimeArgs = @('--headless', '--fixed-fps', '60', '--quit-after', '1000', '--log-file', $logPath, '--', "--qa-save=$savePath")
        if ($mode -eq 'write') { $runtimeArgs += '--qa-write' }
        $ErrorActionPreference = 'Continue'
        $output = & './builds/qa/DamXanQA.console.exe' @runtimeArgs 2>&1
        $code = $LASTEXITCODE
        $ErrorActionPreference = 'Stop'
        if ($code -ne 0 -or !($output | Select-String 'Export QA failures: 0') -or ($output | Select-String '^FAIL |SCRIPT ERROR|Parse Error')) {
            throw "Windows QA failed: $logPath"
        }
        $output | Select-String '^PASS|Export QA failures:' | ForEach-Object { $_.Line }
    }
    $startupLog = "$projectRoot/.godot/export-release-startup.log"
    $ErrorActionPreference = 'Continue'
    & './builds/windows/DamXanPrototype.console.exe' --headless --quit-after 120 --log-file $startupLog 2>&1 | Out-Null
    $code = $LASTEXITCODE
    $ErrorActionPreference = 'Stop'
    if ($code -ne 0 -or (Select-String -Path $startupLog -Pattern 'SCRIPT ERROR|Parse Error|Failed loading resource|Cannot open file')) {
        throw 'Release startup failed'
    }
    Write-Output 'PASS release executable startup'
    if ($Render) {
        $renderLog = "$projectRoot/.godot/export-qa-render.log"
        $imagePath = "$projectRoot/docs/evidence/windows-export.png"
        $runtimeArgs = @('--fixed-fps','60','--quit-after','1000','--log-file',$renderLog,'--',"--qa-save=$savePath", "--qa-screenshot=$imagePath")
        $process = Start-Process -FilePath "$projectRoot/builds/qa/DamXanQA.exe" -ArgumentList $runtimeArgs -WindowStyle Hidden -PassThru
        if (!$process.WaitForExit(30000)) { throw 'Render QA timeout' }
        if (!(Select-String -Path $renderLog -Pattern 'PASS export renders screenshot') -or (Select-String -Path $renderLog -Pattern '^FAIL |SCRIPT ERROR|Parse Error')) {
            throw 'Render QA failed'
        }
        Write-Output 'PASS Windows OpenGL render and screenshot'
    }
} finally { Pop-Location }
