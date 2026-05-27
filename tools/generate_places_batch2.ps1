# generate_places_batch2.ps1
# Generates 1,000 new post-future decline places (IDs 1001-2000)
# and appends them to the existing JSON and markdown files.

$projectRoot = Split-Path $PSScriptRoot -Parent

# ---- 10 new post-future decline categories (100 places each) ----
$categories = @(
    @{
        name        = "Submerged Transit Catacombs"
        noun        = "catacomb"
        description = "Flooded subway tunnels, waterlogged rail yards, and drowned transit hubs repurposed by the dispossessed."
        prefixes    = @("Silt-Rail","Drown-Shaft","Flood-Spur","Murk-Conduit","Brine-Line","Rust-Tunnel","Seep-Terminal","Slick-Depot","Tide-Vault","Echo-Passage")
        suffixes    = @("Watergate","Murk-Arch","Brine-Dock","Tide-Bunker","Deep-Halt","Flood-Bay","Seep-Hollow","Slick-Crypt","Silt-End","Submerge-Siding")
        threat_base = 2.0
        threat_end  = 2.5
    },
    @{
        name        = "Collapsed Arcology Shells"
        noun        = "arcology"
        description = "Crumbling mega-residential towers whose internal biospheres have died and been colonized by scavengers and wild flora."
        prefixes    = @("Crumble-Dome","Shatter-Ark","Broken-Biome","Decay-Shell","Ruin-Stratum","Void-Canopy","Hollow-Core","Split-Atrium","Fracture-Sphere","Collapse-Hub")
        suffixes    = @("Green-Tomb","Dead-Garden","Spore-Vault","Rusted-Canopy","Hollow-Tier","Broken-Strata","Rot-Atrium","Shard-Sphere","Wilt-Dome","Fissure-Core")
        threat_base = 2.05
        threat_end  = 2.55
    },
    @{
        name        = "Irradiated Exclusion Zones"
        noun        = "zone"
        description = "Hot zones ringed by crumbling warning pylons where only the desperate and mutated dare scavenge."
        prefixes    = @("Rad-Scar","Hot-Fringe","Glow-Perimeter","Isotope-Rim","Fallout-Belt","Toxic-Buffer","Fission-Edge","Plume-Boundary","Gamma-Line","Cesium-Ring")
        suffixes    = @("Dead-Acre","Glow-Patch","Rad-Flat","Toxic-Basin","Hot-Scar","Isotope-Field","Fission-Plain","Plume-Expanse","Gamma-Tract","Cesium-Flat")
        threat_base = 2.1
        threat_end  = 2.6
    },
    @{
        name        = "Derelict Orbital Drop-Zones"
        noun        = "drop-zone"
        description = "Impact craters and ruined landing pads where orbital supply drops have long since ceased, now contested by warlords."
        prefixes    = @("Impact-Scar","Drop-Pit","Crater-Pad","Orbit-Wreck","Descent-Zone","Burn-Strip","Reentry-Flat","Scorch-Basin","Terminal-Pad","Payload-Ruin")
        suffixes    = @("Zero-Approach","Dead-Apogee","Burn-Scar","Drop-Sump","Crash-Flat","Orbit-Hollow","Descent-Pit","Scorch-Plain","Landing-Ruin","Reentry-Scar")
        threat_base = 2.15
        threat_end  = 2.65
    },
    @{
        name        = "Haunted Datacenter Graveyards"
        noun        = "datacenter"
        description = "Vast server farms gone dark, their halls haunted by corrupted AI ghosts broadcasting on dead frequencies."
        prefixes    = @("Dead-Core","Ghost-Array","Null-Rack","Corrupt-Node","Phantom-Server","Dark-Cluster","Void-Frame","Relic-Stack","Abandoned-Cache","Echo-Bus")
        suffixes    = @("Zero-Uptime","Bit-Decay","Signal-Ghost","Frame-Void","Null-Reply","Dead-Query","Relic-Ping","Corrupt-Bit","Phantom-Sync","Cache-Tomb")
        threat_base = 2.2
        threat_end  = 2.7
    },
    @{
        name        = "Flooded Megamall Ruins"
        noun        = "mall ruin"
        description = "Drowned consumer palaces whose concourses are now waterways navigated by raft gangs and feral traders."
        prefixes    = @("Sunk-Atrium","Flooded-Concourse","Brine-Gallery","Tide-Mall","Rot-Arcade","Murk-Court","Seep-Plaza","Drowned-Promenade","Slick-Rotunda","Silt-Hub")
        suffixes    = @("Food-Court-Wreck","Anchor-Ruin","Dead-Storefront","Submerged-Kiosk","Rotted-Level","Murk-Annex","Tide-Wing","Brine-Court","Sunk-Hub","Flood-Atrium")
        threat_base = 2.25
        threat_end  = 2.75
    },
    @{
        name        = "Abandoned Military Exclusion Corridors"
        noun        = "corridor"
        description = "Former military restricted zones bristling with unexploded ordinance, automated sentries, and fortified squatter camps."
        prefixes    = @("Wire-Corridor","Bunker-Passage","Fortified-Scar","Ordinance-Belt","Sentry-Lane","Minefield-Strip","Barricade-Run","Foxhole-Trace","Pillbox-Alley","Blast-Corridor")
        suffixes    = @("Dead-Perimeter","Fortified-Ruin","Wire-Relic","Bunker-Remnant","Sentry-Husk","Minefield-Plain","Barricade-Scar","Foxhole-Flat","Pillbox-Ghost","Blast-Ruin")
        threat_base = 2.3
        threat_end  = 2.8
    },
    @{
        name        = "Petrified Forest Techno-Shrines"
        noun        = "shrine"
        description = "Ancient forests turned to silicon and resin by nanite swarms, now worshipped as holy sites by technomancer cults."
        prefixes    = @("Silicon-Grove","Resin-Wood","Nanite-Thicket","Calcite-Glade","Crystal-Stand","Fossilized-Hollow","Hardened-Canopy","Petrified-Bough","Glassy-Copse","Stone-Bower")
        suffixes    = @("Tech-Altar","Nano-Shrine","Silicon-Reliquary","Resin-Sanctum","Crystal-Temple","Fossilized-Idol","Hardened-Icon","Petrified-Totem","Glassy-Effigy","Stone-Worship")
        threat_base = 2.35
        threat_end  = 2.85
    },
    @{
        name        = "Sky-Crane Wreckage Fields"
        noun        = "wreckage field"
        description = "Titanic construction machines fallen from the sky, their rusted hulks forming labyrinthine canyons of twisted metal."
        prefixes    = @("Fallen-Boom","Crashed-Gantry","Wreck-Jib","Toppled-Crane","Down-Girder","Shattered-Arm","Grounded-Rig","Downed-Mast","Rusted-Cable","Broken-Hoist")
        suffixes    = @("Sky-Graveyard","Metal-Canyon","Jib-Ruin","Cable-Maze","Gantry-Tomb","Boom-Hollow","Rig-Scar","Mast-Wreck","Hoist-Crypt","Crane-Hollow")
        threat_base = 2.4
        threat_end  = 2.9
    },
    @{
        name        = "Void-Cult Sanctum Depths"
        noun        = "sanctum"
        description = "Underground temple complexes carved by apocalyptic cults preparing for transcendence, now occupied by their successors."
        prefixes    = @("Void-Chamber","Abyss-Hall","Dark-Nave","Null-Crypt","Sanctum-Deep","Cult-Warren","Descent-Apse","Shadow-Nave","Hollow-Temple","Relic-Apse")
        suffixes    = @("Transcendence-Pit","Void-Altar","Abyss-Sanctum","Null-Reliquary","Dark-Font","Cult-Hollow","Descent-Shrine","Shadow-Crypt","Hollow-Idol","Relic-Depth")
        threat_base = 2.45
        threat_end  = 2.95
    }
)

# ---- Build JSON entries and markdown rows ----
$jsonEntries   = [System.Collections.Generic.List[string]]::new()
$mdSections    = [System.Collections.Generic.List[string]]::new()

$globalId = 1001

foreach ($cat in $categories) {
    $placeCount  = 100
    $threatStep  = ($cat.threat_end - $cat.threat_base) / ($placeCount - 1)

    $mdSection  = [System.Text.StringBuilder]::new()
    $null = $mdSection.AppendLine("")
    $null = $mdSection.AppendLine("---")
    $null = $mdSection.AppendLine("")
    $null = $mdSection.AppendLine("## $($cat.name)")
    $null = $mdSection.AppendLine("")
    $null = $mdSection.AppendLine("*$($cat.description)*")
    $null = $mdSection.AppendLine("")
    $null = $mdSection.AppendLine("| ID | Place Name | Threat Mod | Description |")
    $null = $mdSection.AppendLine("|---|---|---|---|")

    $pCount = $cat.prefixes.Count
    $sCount = $cat.suffixes.Count

    for ($i = 0; $i -lt $placeCount; $i++) {
        $prefix     = $cat.prefixes[$i % $pCount]
        $suffix     = $cat.suffixes[$i % $sCount]
        $localNum   = $i + 1
        $placeName  = "$prefix $suffix $localNum"
        $threat     = [math]::Round($cat.threat_base + $threatStep * $i, 2)
        $catName    = $cat.name
        $noun       = $cat.noun
        $desc       = "A prominent $noun located in the $catName. $($cat.description) It maintains a localized threat modifier of $threat due to ongoing faction wars."

        # JSON entry
        $jsonEntry = @"
    {
      "id": $globalId,
      "name": "$placeName",
      "category": "$catName",
      "description": "$desc",
      "threat_modifier": $threat
    }
"@
        $jsonEntries.Add($jsonEntry)

        # Markdown row
        $null = $mdSection.AppendLine("| $globalId | **$placeName** | ``$threat`` | $desc |")

        $globalId++
    }

    $mdSections.Add($mdSection.ToString())
}

# ---- Patch the JSON file ----
$jsonPath = Join-Path $projectRoot "data\places\post_future_decline_places.json"
$jsonContent = Get-Content $jsonPath -Raw -Encoding UTF8

# Remove trailing  }  \n] from the array and append new entries
# The JSON ends with: ...}\n  ]\n}
# We need to change the last ] to add a comma + new entries then close

$newEntriesBlock = ($jsonEntries | ForEach-Object { $_.TrimEnd() }) -join ",`r`n"

# Replace closing of array
$patchedJson = $jsonContent -replace '(\s*\]\s*\}\s*)$', ",`r`n$newEntriesBlock`r`n  ]`r`n}"

Set-Content -Path $jsonPath -Value $patchedJson -Encoding UTF8
Write-Host "JSON patched: $jsonPath"

# ---- Patch the Markdown file ----
$mdPath = Join-Path $projectRoot "docs\design\post_future_decline_places.md"
$mdContent = Get-Content $mdPath -Raw -Encoding UTF8

# Update header count
$mdContent = $mdContent -replace '\*\*1,000 unique places\*\*', '**2,000 unique places**'

# Append new sections before the trailing blank line at end
$appendBlock = ($mdSections | ForEach-Object { $_.TrimEnd() }) -join "`r`n"
$mdContent = $mdContent.TrimEnd() + "`r`n" + $appendBlock + "`r`n"

Set-Content -Path $mdPath -Value $mdContent -Encoding UTF8
Write-Host "Markdown patched: $mdPath"

Write-Host "Done! Added $($globalId - 1001) new places (IDs 1001-$($globalId - 1))."
