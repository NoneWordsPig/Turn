# Run from any directory. Paths in a bundle retain their Godot res:// locations.
param(
    [Parameter(Mandatory)][string]$Level,
    [Parameter(Mandatory)][string]$OutZip
)
$ErrorActionPreference = 'Stop'
$project = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$sceneFile = Join-Path $project $Level
if (!(Test-Path -LiteralPath $sceneFile)) { $sceneFile = Join-Path (Join-Path $project 'levels') $Level }
$entry = (Get-Item -LiteralPath $sceneFile).FullName
if (-not $entry.StartsWith($project + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase) -or
    [IO.Path]::GetExtension($entry) -ne '.tscn') { throw 'Choose a project .tscn file.' }
$entryPath = 'res://' + $entry.Substring($project.Length + 1).Replace('\', '/')
$destination = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutZip)
if ([IO.Path]::GetExtension($destination) -ne '.zip') { throw 'Choose a new .zip file.' }
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
# Export the whole editable project so inspector file paths and future imported art work too.
$files = @(Get-ChildItem -LiteralPath $project -Recurse -File -Force | Where-Object {
    $_.FullName.Substring($project.Length + 1) -notmatch '(^|[\\/])(\.godot|\.git)([\\/]|$)' -and $_.Extension -ne '.zip'
})
$stream = [IO.File]::Open($destination, 'CreateNew', 'Write', 'None')
try {
    $zip = [IO.Compression.ZipArchive]::new($stream, 'Create')
    try {
        foreach ($file in $files) {
            $relative = $file.FullName.Substring($project.Length + 1).Replace('\', '/')
            if ($relative -eq 'project.godot') {
                $config = [IO.File]::ReadAllText($file.FullName)
                $config = [regex]::Replace($config, '(?m)^run/main_scene=.*$', { 'run/main_scene="' + $entryPath + '"' })
                $writer = [IO.StreamWriter]::new($zip.CreateEntry($relative).Open(), [Text.UTF8Encoding]::new($false))
                try { $writer.Write($config) } finally { $writer.Dispose() }
            } else {
                [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $file.FullName, $relative)
            }
        }
    } finally { $zip.Dispose() }
} catch {
    $stream.Dispose()
    [IO.File]::Delete($destination)
    throw
} finally { $stream.Dispose() }
Write-Output $destination
