# 从团队原始 PNG 无损拼出 Godot 画板。行列也是已有地图的瓦片地址，追加新行即可扩充。
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$source = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../../art'))
$target = [IO.Directory]::CreateDirectory((Join-Path $PSScriptRoot '../assets/art')).FullName
function Write-Sheet($name, $files, $columns, $size) {
    $rows = [int][Math]::Ceiling($files.Count / $columns)
    $sheet = [Drawing.Bitmap]::new($columns * $size, $rows * $size)
    $graphics = [Drawing.Graphics]::FromImage($sheet)
    try {
        for ($i = 0; $i -lt $files.Count; $i++) {
            $frame = [Drawing.Bitmap]::new((Join-Path $source $files[$i]))
            try {
                if ($frame.Width -ne $size -or $frame.Height -ne $size) { throw "素材尺寸不符 $($files[$i])" }
                $graphics.DrawImageUnscaled($frame, ($i % $columns) * $size, [int][Math]::Floor($i / $columns) * $size)
            } finally { $frame.Dispose() }
        }
        $sheet.Save((Join-Path $target "$name.png"), [Drawing.Imaging.ImageFormat]::Png)
    } finally { $graphics.Dispose(); $sheet.Dispose() }
}
$tiles = @(
    'terrain/floor/center_00','terrain/floor/left_00','terrain/floor/right_00','terrain/floor/center_01','terrain/floor/fill_00','terrain/wall/face_00',
    'terrain/one_way_platform/left_00','terrain/one_way_platform/center_00','terrain/one_way_platform/right_00','terrain/one_way_platform/solo_00','terrain/ceiling/center_00','terrain/solid_platform/center_00',
    'architecture/windows/glass_00','architecture/windows/frame_solo_00','architecture/vents/vent_grille_00','architecture/support_beams/vertical_00','architecture/support_beams/horizontal_00','architecture/support_beams/joint_00',
    'architecture/railings/left_00','architecture/railings/center_00','architecture/railings/right_00','architecture/bulkheads/panel_00','architecture/service_hatches/cover_00','architecture/lift_shafts/rail_00'
)
foreach ($zone in 'lab','live','store','inner') {
    $paths = @($tiles | ForEach-Object { "scenes/scene_$zone/$_.png" })
    Write-Sheet $zone $paths 6 32
}
$frames = @(foreach ($side in 'outer','inner') {
    foreach ($anim in "standing/$side/idle","running/$side/loop") {
        foreach ($index in 0..7) { 'chatactors/{0}/{1:00}.png' -f $anim,$index }
    }
})
Write-Sheet 'traveller' $frames 8 64
foreach ($item in 'record/scene_live/idle_00','crate/scene_live/idle_00','door_lock/scene_live/locked_00','coupled_anchor/scene_inner/idle_00','coupled_anchor/scene_inner/strained_00','coupled_anchor/scene_lab/idle_00','coupled_anchor/scene_lab/strained_00','crate/scene_lab/idle_00','record/scene_lab/idle_00','sliding_door/scene_lab/closed_00','sliding_door/scene_lab/open_00') {
    Copy-Item -LiteralPath (Join-Path $source "items/$item.png") -Destination (Join-Path $target (($item -replace '/', '_') + '.png'))
}
foreach ($piece in 'top_00','middle_00','foot_00') {
    Copy-Item -LiteralPath (Join-Path $source "scenes/scene_live/architecture/ladders/$piece.png") -Destination (Join-Path $target "ladder_scene_live_$piece.png")
}
