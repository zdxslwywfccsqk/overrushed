# Downloads curated CC0 3D GLB/GLTF models from official GitHub repos (KayKit & Kenney)
# License: CC0 1.0 Universal (Public Domain — Commercial Safe)
param(
    [string]$OutRoot = "C:\Users\27889\.gemini\antigravity\scratch\overrushed_godot\assets\models"
)

$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$wc = New-Object System.Net.WebClient
$wc.Headers.Add("User-Agent", "OverRushed-Asset-Fetcher")

function Download-File([string]$Url, [string]$Dest) {
    $dir = Split-Path -Parent $Dest
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    if ((Test-Path $Dest) -and ((Get-Item $Dest).Length -gt 0)) { return }
    Write-Host "  GET $(Split-Path -Leaf $Dest)"
    $wc.DownloadFile($Url, $Dest)
}

# === 1. KayKit Medieval Hexagon Pack 1.0 (CC0) ===
$kkMedBase = "https://raw.githubusercontent.com/KayKit-Game-Assets/KayKit-Medieval-Hexagon-Pack-1.0/main/addons/kaykit_medieval_hexagon_pack/Assets/gltf"
$kkMedOut = Join-Path $OutRoot "kaykit\medieval"
Write-Host "[1/3] Downloading KayKit Medieval Hexagon Pack (CC0)..."
Download-File "$kkMedBase/buildings/green/hexagons_medieval.png" (Join-Path $kkMedOut "hexagons_medieval.png")

$kkMedList = @(
    "buildings/green/building_tower_A_green",
    "buildings/green/building_tower_B_green",
    "buildings/green/building_archeryrange_green",
    "buildings/green/building_barracks_green",
    "buildings/green/building_castle_green",
    "buildings/green/building_home_A_green",
    "buildings/green/building_home_B_green",
    "buildings/blue/building_windmill_blue",
    "buildings/blue/building_watermill_blue",
    "buildings/blue/building_tower_B_blue",
    "buildings/blue/building_well_blue",
    "buildings/blue/building_church_blue",
    "buildings/blue/building_lumbermill_blue",
    "buildings/blue/building_home_A_blue",
    "buildings/red/building_tower_catapult_red",
    "buildings/red/building_blacksmith_red",
    "buildings/red/building_barracks_red",
    "buildings/red/building_home_A_red",
    "buildings/red/building_home_B_red",
    "buildings/yellow/building_tower_B_yellow",
    "buildings/yellow/building_tower_base_yellow",
    "buildings/yellow/building_tower_catapult_yellow",
    "buildings/yellow/building_mine_yellow",
    "buildings/yellow/building_market_yellow",
    "buildings/yellow/building_tavern_yellow",
    "buildings/yellow/building_home_A_yellow",
    "buildings/neutral/building_bridge_A",
    "buildings/neutral/fence_wood_straight",
    "buildings/neutral/wall_straight_gate",
    "buildings/neutral/wall_corner_A_gate",
    "decoration/nature/tree_single_A",
    "decoration/nature/tree_single_B",
    "decoration/nature/trees_A_large",
    "decoration/nature/trees_B_large",
    "decoration/nature/rock_single_A",
    "decoration/nature/rock_single_B",
    "decoration/nature/rock_single_C",
    "decoration/nature/rock_single_D",
    "decoration/nature/rock_single_E",
    "decoration/nature/hills_A_trees",
    "decoration/nature/mountain_A_grass_trees",
    "decoration/nature/cloud_big",
    "decoration/props/barrel",
    "decoration/props/wheelbarrow",
    "decoration/props/crate_A_big",
    "decoration/props/flag_yellow",
    "decoration/props/flag_red",
    "decoration/props/flag_blue"
)

foreach ($rel in $kkMedList) {
    $leaf = Split-Path -Leaf $rel
    Download-File "$kkMedBase/$rel.gltf" (Join-Path $kkMedOut "$leaf.gltf")
    Download-File "$kkMedBase/$rel.bin"  (Join-Path $kkMedOut "$leaf.bin")
}

# === 2. KayKit Restaurant Bits 1.0 (CC0) ===
$kkRestBase = "https://raw.githubusercontent.com/KayKit-Game-Assets/KayKit-Restaurant-Bits-1.0/main/addons/kaykit_restaurant_bits/Assets/gltf"
$kkRestOut = Join-Path $OutRoot "kaykit\restaurant"
Write-Host "[2/3] Downloading KayKit Restaurant Bits (CC0)..."
Download-File "$kkRestBase/restaurantbits_texture.png" (Join-Path $kkRestOut "restaurantbits_texture.png")

$kkRestList = @(
    "stove_single",
    "pan_A",
    "pot_A_stew",
    "crate_tomatoes",
    "crate_carrots",
    "crate"
)
foreach ($name in $kkRestList) {
    Download-File "$kkRestBase/$name.gltf" (Join-Path $kkRestOut "$name.gltf")
    Download-File "$kkRestBase/$name.bin"  (Join-Path $kkRestOut "$name.bin")
}

# === 3. Kenney CC0 3D Kits (.glb self-contained) ===
$kenBase = "https://raw.githubusercontent.com/ichthys2k/brett-und-blatt-kenney/main/kits"
$kenOut = Join-Path $OutRoot "kenney"
Write-Host "[3/3] Downloading Kenney CC0 3D Kits (GLB)..."

$kenMap = @{
    "tower-defense-kit" = @(
        "weapon-ballista.glb",
        "weapon-cannon.glb",
        "weapon-catapult.glb",
        "weapon-turret.glb",
        "tower-round-crystals.glb",
        "detail-crystal-large.glb",
        "snow-detail-crystal-large.glb",
        "detail-rocks-large.glb",
        "snow-detail-rocks-large.glb",
        "detail-tree-large.glb",
        "snow-detail-tree-large.glb",
        "enemy-ufo-a.glb",
        "enemy-ufo-b.glb",
        "enemy-ufo-c.glb",
        "weapon-ammo-boulder.glb"
    )
    "mini-arcade" = @(
        "gambling-machine.glb",
        "prize-wheel.glb",
        "arcade-machine.glb"
    )
    "cube-pets" = @(
        "animal-koala.glb",
        "animal-bunny.glb",
        "animal-beaver.glb",
        "animal-bee.glb",
        "animal-fox.glb"
    )
    "graveyard-kit" = @(
        "coffin.glb",
        "altar-stone.glb",
        "fire-basket.glb",
        "gravestone-bevel.glb",
        "column-large.glb"
    )
    "nature-kit" = @(
        "flower_redA.glb",
        "flower_yellowA.glb",
        "flower_purpleA.glb",
        "mushroom_redGroup.glb",
        "rock_largeA.glb",
        "rock_largeC.glb",
        "rock_tallA.glb",
        "rock_tallC.glb",
        "campfire_stones.glb",
        "bridge_woodRound.glb"
    )
}

foreach ($kit in $kenMap.Keys) {
    $kitDir = Join-Path $kenOut $kit
    foreach ($f in $kenMap[$kit]) {
        Download-File "$kenBase/$kit/$f" (Join-Path $kitDir $f)
    }
}

Write-Host "[DONE] All CC0 3D models downloaded to $OutRoot!"
