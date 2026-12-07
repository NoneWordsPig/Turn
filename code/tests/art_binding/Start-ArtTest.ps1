param([switch]$Verify)

$ErrorActionPreference = 'Stop'
$project = (Get-Item -LiteralPath (Join-Path $PSScriptRoot '../..')).FullName
$cache = Join-Path $project '.godot/launcher-path.txt'
$engine = if (Test-Path -LiteralPath $cache -PathType Leaf) { [IO.File]::ReadAllText($cache).Trim() }
if (!$engine -or !(Test-Path -LiteralPath $engine -PathType Leaf)) {
    $engine = (Get-Command godot.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1).Source
}
if (!$engine) {
    throw 'Godot was not found. Run Play TURN.cmd once to choose the Godot executable.'
}

$projectCache = Join-Path $project '.godot/global_script_class_cache.cfg'
if (!(Test-Path -LiteralPath $projectCache -PathType Leaf)) {
    Write-Output 'Preparing TURN project...'
    $import = Start-Process -FilePath $engine -WorkingDirectory $project -ArgumentList '--headless --editor --import' -WindowStyle Hidden -Wait -PassThru
    if ($import.ExitCode -ne 0) { exit $import.ExitCode }
}

$scene = 'res://tests/art_binding/ArtBindingDemo.tscn'
if ($Verify) {
    $test = Start-Process -FilePath $engine -WorkingDirectory $project -ArgumentList "--headless --quit-after 90 $scene" -WindowStyle Hidden -Wait -PassThru
    exit $test.ExitCode
}
Start-Process -FilePath $engine -WorkingDirectory $project -ArgumentList $scene
