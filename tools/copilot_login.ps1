$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot -Parent
$cli = Join-Path $projectRoot '.godot/agent-tools/copilot-1.0.117/copilot.exe'
if (!(Test-Path -LiteralPath $cli)) { throw 'Run py tools/setup_copilot.py first.' }
$previous = @{}
$overrides = @{
    COPILOT_HOME = "$projectRoot/.godot/agent-home"
    COPILOT_CACHE_HOME = "$projectRoot/.godot/agent-cache"
    LOCALAPPDATA = "$projectRoot/.godot/agent-local"
    COPILOT_AUTO_UPDATE = 'false'
}
try {
    foreach ($name in $overrides.Keys) {
        $previous[$name] = [Environment]::GetEnvironmentVariable($name, 'Process')
        [Environment]::SetEnvironmentVariable($name, $overrides[$name], 'Process')
    }
    & $cli login --device-code
} finally {
    foreach ($name in $overrides.Keys) {
        [Environment]::SetEnvironmentVariable($name, $previous[$name], 'Process')
    }
}
