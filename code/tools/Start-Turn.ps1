param([switch]$Verify, [switch]$Editor, [switch]$SelectRoom)
$ErrorActionPreference = 'Stop'
$project = (Get-Item -LiteralPath (Join-Path $PSScriptRoot '..')).FullName
Set-Location -LiteralPath $project
$cache = Join-Path $project '.godot/launcher-path.txt'
$engine = if (Test-Path -LiteralPath $cache) { [IO.File]::ReadAllText($cache).Trim() }
if (!$engine -or !(Test-Path -LiteralPath $engine -PathType Leaf)) {
    $command = Get-Command godot.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($command) {
        $engine = $command.Source
    } else {
        Add-Type -AssemblyName System.Windows.Forms
        $picker = New-Object System.Windows.Forms.OpenFileDialog
        $picker.Title = 'I take two - Select your extracted Godot 4.6 executable (first launch)'
        $picker.Filter = 'Godot engine|*godot*.exe|Executables|*.exe'
        try {
            if ($picker.ShowDialog() -ne 'OK') { exit 0 }
            $engine = $picker.FileName
        } finally { $picker.Dispose() }
    }
    [IO.Directory]::CreateDirectory((Split-Path $cache)) | Out-Null
    [IO.File]::WriteAllText($cache, $engine)
}
if ($Verify) {
    foreach ($test in 'validate_level', 'main_menu', 'cutscene_preview', 'handmade_floors', 'player_feel', 'circuit_playthrough', 'room_devices', 'playthrough', 'story_playthrough') {
        $process = Start-Process -FilePath $engine -WorkingDirectory $project -ArgumentList "--headless --fixed-fps 60 --script res://tests/$test.gd" -Wait -PassThru -WindowStyle Hidden
        if ($process.ExitCode -ne 0) { exit $process.ExitCode }
    }
    exit 0
}
$arguments = if ($Editor) { '--editor --path . res://floors/01_living/Living.tscn' } elseif ($SelectRoom) { '--path . -- --select-room' } else { '--path .' }
Start-Process -FilePath $engine -WorkingDirectory $project -ArgumentList $arguments
