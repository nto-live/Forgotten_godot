# ============================================================
# Remove Religious/Hymn/Copyrighted Music by Keyword
# ============================================================
# Scans audio/music for .ogg files whose filenames match any
# keyword below (case-insensitive). Deletes the .ogg, its
# .ogg.import, and any matching .godot/imported cache files.
#
# Usage:
#   powershell -ExecutionPolicy Bypass -File "remove_religious_copyrighted.ps1"
#   powershell -ExecutionPolicy Bypass -File "remove_religious_copyrighted.ps1" -WhatIf
#
# ============================================================

param(
    [switch]$WhatIf  # Preview mode - show what would be deleted without deleting
)

# ============================================================
# KEYWORDS - Add more here as needed (case-insensitive match)
# ============================================================
$keywords = @(
    # Religious / Hymn keywords
    "hymn"
    "god"
    "redeemer"
    "lord"
    "sacred"
    "gospel"
    "psalm"
    "savior"
    "saviour"
    "jesus"
    "jesu"
    "christ"
    "holy"
    "prayer"
    "pray"
    "church"
    "worship"
    "hallelujah"
    "alleluia"
    "amen"
    "messiah"
    "resurrection"
    "redemption"
    "zion"
    "heaven"
    "divine"
    "blessed"
    "glory"
    "praise"
    "faith"
    "baptism"
    "communion"
    "sabbath"
    "prophet"
    "apostle"
    "scripture"
    "bible"
    "testament"
    "calvary"
    "crucify"
    "crucifixion"
    "bethlehem"
    "nazareth"
    "jerusalem"
    "pilgrim"
    "sanctuary"
    "cathedral"
    "chapel"
    "monastery"
    "convent"
    "nun"
    "monk"
    "bishop"
    "cardinal"
    "pope"
    "vatican"
    "ave maria"
    "amazing grace"
    "onward christian"
    "abide with me"
    "nearer my god"
    "rock of ages"
    "old rugged cross"
    "how great thou art"

    # Copyrighted / Zelda / Nintendo keywords
    "zelda"
    "hyrule"
    "ganon"
    "triforce"
    "ocarina of time"
    "majora"
    "nintendo"
    "mario"
    "luigi"
    "donkey kong"
    "kirby"
    "metroid"
    "samus"
    "pokemon"
    "pikachu"
    "starfox"
    "star fox"
    "f-zero"
    "smash bros"
    "animal crossing"
    "fire emblem"
    "earthbound"
    "mother 3"
    "banjokazooie"
    "banjo kazooie"
    "banjo-kazooie"

    # Castlevania
    "castlevania"
    "sotn"
    "symphony of the night"
    "alucard"
    "belmont"
    "dracula"

    # Other gaming franchises (copyrighted)
    "final fantasy"
    "kingdom hearts"
    "mega man"
    "megaman"
    "sonic"
    "street fighter"
    "resident evil"
    "metal gear"
    "halo"
    "doom"
    "quake"
    "half-life"
    "halflife"
    "portal"
    "bioshock"
    "mass effect"
    "elder scrolls"
    "skyrim"
    "oblivion"
    "fallout"
    "dark souls"
    "bloodborne"
    "sekiro"
    "elden ring"
    "god of war"
    "uncharted"
    "last of us"
    "ghost recon"
    "assassin"
    "call of duty"
    "battlefield"
    "overwatch"
    "fortnite"
    "minecraft"
    "roblox"
    "world of warcraft"
    "warcraft"
    "diablo"
    "starcraft"
    "league of legends"
    "dota"
    "counter-strike"
    "counterstrike"
    "team fortress"
    "left 4 dead"
    "portal"
    "undertale"
    "deltarune"
    "hollow knight"
    "cuphead"
    "celeste"
    "shovel knight"
    "chrono trigger"
    "chrono cross"
    "xenoblade"
    "persona"
    "shin megami"
    "dragon quest"
    "tales of"
    "nier"
    "bayonetta"
    "devil may cry"
    "ace attorney"
    "phoenix wright"
    "professor layton"
    "inuyasha"
    "ragnarok"
    "katamari"
    "okami"
    "pikmin"
    "splatoon"
    "arms"
    "wii"
    "game boy"
    "gameboy"
    "playstation"
    "xbox"
    "sega"
    "atari"
    "konami"
    "capcom"
    "square enix"
    "squaresoft"
    "enix"
    "namco"
    "bandai"
    "ubisoft"
    "activision"
    "blizzard"
    "bethesda"
    "bioware"
    "rockstar"
    "valve"
    "epic games"
    "naughty dog"
    "bungie"
    "fromsoft"
    "fromsoftware"
    "nintendo"
    "harvest moon"
    "stardew"
    "putt-putt"
    "putt putt"
    "neverwinter"
    "baldur"
    "bravely default"
    "child of light"
    "long live the queen"
    "paper mario"
    "keroro"
    "gundam"
    "cowboy bebop"
    "inuyasha"
    "clannad"
    "toradora"
    "astro boy"

    # Christmas / Holiday keywords
    "christmas"
    "xmas"
    "x-mas"
    "jingle bell"
    "jingle bells"
    "silent night"
    "deck the hall"
    "deck the halls"
    "frosty the snowman"
    "frosty snowman"
    "rudolph"
    "red-nosed reindeer"
    "santa claus"
    "santa"
    "winter wonderland"
    "white christmas"
    "feliz navidad"
    "navidad"
    "noel"
    "noël"
    "o holy night"
    "o come all ye faithful"
    "away in a manger"
    "little drummer boy"
    "twelve days of christmas"
    "12 days of christmas"
    "we wish you a merry"
    "joy to the world"
    "hark the herald"
    "first noel"
    "o tannenbaum"
    "tannenbaum"
    "good king wenceslas"
    "wenceslas"
    "carol of the bells"
    "sleigh ride"
    "let it snow"
    "holly jolly"
    "rockin around the christmas"
    "have yourself a merry"
    "chestnuts roasting"
    "baby its cold outside"
    "mistletoe"
    "nutcracker"
    "adeste fideles"
    "stille nacht"
    "weihnacht"
    "il est ne"
    "petit papa noel"

    # Add more keywords below as needed:
    # "keyword"

    # Star Wars
    "star wars"
    "star_wars"
    "imperial march"
    "imperial_march"
    "darth vader"
    "darth_vader"
    "luke skywalker"
    "yoda"
    "jedi"
    "sith"
    "lightsaber"
    "cantina"
    "force theme"

    # Final Fantasy (abbreviations and variants)
    "ff2"
    "ff3"
    "ff4"
    "ff5"
    "ff6"
    "ff7"
    "ff8"
    "ff9"
    "ff10"
    "ffi"
    "ffii"
    "ffiii"
    "ffiv"
    "ffv"
    "ffvi"
    "ffvii"
    "ffviii"
    "ffix"
    "ffx"
    "fft"

    # Batman / DC Comics
    "batman"
    "gotham"
    "joker"
    "dark knight"
    "superman"
    "wonder woman"
    "justice league"
    "dc comics"

    # Disney
    "disney"
    "mickey mouse"
    "mickey_mouse"
    "mickeymo"
    "donald duck"
    "goofy"
    "frozen"
    "lion king"
    "little mermaid"
    "aladdin"
    "beauty and the beast"
    "cinderella"
    "pinocchio"
    "fantasia"
    "bambi"
    "dumbo"
    "bugs bunny"
    "looney tunes"
    "warner bros"
)

# ============================================================
# CONFIGURATION
# ============================================================
$musicDir = Join-Path $PSScriptRoot "audio\music"
$godotImported = Join-Path $PSScriptRoot ".godot\imported"
$godotEditor = Join-Path $PSScriptRoot ".godot\editor"

# ============================================================
# SCRIPT START
# ============================================================
Write-Host "=" * 60
Write-Host "Religious/Hymn/Copyrighted Music Removal (by Keyword)"
Write-Host "=" * 60
Write-Host ""
Write-Host "Music directory: $musicDir"
Write-Host "Keywords loaded: $($keywords.Count)"
Write-Host ""

if ($WhatIf) {
    Write-Host "[WHATIF MODE] No files will actually be deleted." -ForegroundColor Yellow
    Write-Host ""
}

if (!(Test-Path $musicDir)) {
    Write-Host "ERROR: Music directory not found at $musicDir" -ForegroundColor Red
    exit 1
}

# Get all .ogg files (not .ogg.import - we handle those as pairs)
$oggFiles = Get-ChildItem -Path $musicDir -Filter "*.ogg" | Where-Object { $_.Name -notlike "*.ogg.import" }

Write-Host "Total .ogg files found: $($oggFiles.Count)"
Write-Host ""

$deletedCount = 0
$keptCount = 0
$deletedFiles = @()

foreach ($file in $oggFiles) {
    $nameLower = $file.Name.ToLower()
    $matched = $false
    $matchedKeyword = ""

    foreach ($kw in $keywords) {
        if ($nameLower -match [regex]::Escape($kw.ToLower())) {
            $matched = $true
            $matchedKeyword = $kw
            break
        }
    }

    if ($matched) {
        $oggPath = $file.FullName
        $importPath = "$oggPath.import"

        if ($WhatIf) {
            Write-Host "  [WOULD DELETE] $($file.Name)  (keyword: '$matchedKeyword')" -ForegroundColor Red
            if (Test-Path $importPath) {
                Write-Host "  [WOULD DELETE] $($file.Name).import" -ForegroundColor DarkRed
            }
        } else {
            Remove-Item $oggPath -Force -ErrorAction SilentlyContinue
            Write-Host "  [DELETED] $($file.Name)  (keyword: '$matchedKeyword')" -ForegroundColor Red
            if (Test-Path $importPath) {
                Remove-Item $importPath -Force -ErrorAction SilentlyContinue
                Write-Host "  [DELETED] $($file.Name).import" -ForegroundColor DarkRed
            }
        }

        $deletedFiles += $file.BaseName
        $deletedCount++
    } else {
        $keptCount++
    }
}

Write-Host ""
Write-Host "-" * 60
Write-Host "Music files matched: $deletedCount"
Write-Host "Music files kept:    $keptCount"
Write-Host ""

# ============================================================
# Clean .godot/imported cache for deleted files
# ============================================================
Write-Host "Cleaning .godot caches for deleted files..."
$cacheDeleted = 0

foreach ($baseName in $deletedFiles) {
    # Escape for wildcard use - replace special chars
    $escaped = $baseName.Replace("[", "``[").Replace("]", "``]")

    # Clean imported cache (files like "filename.ogg-hashhere.md5" etc)
    if (Test-Path $godotImported) {
        $cacheFiles = Get-ChildItem -Path $godotImported -Filter "*$escaped*" -ErrorAction SilentlyContinue
        foreach ($cf in $cacheFiles) {
            if ($WhatIf) {
                Write-Host "  [WOULD DELETE CACHE] $($cf.Name)" -ForegroundColor DarkYellow
            } else {
                Remove-Item $cf.FullName -Force -ErrorAction SilentlyContinue
            }
            $cacheDeleted++
        }
    }

    # Clean editor cache
    if (Test-Path $godotEditor) {
        $editorFiles = Get-ChildItem -Path $godotEditor -Filter "*$escaped*" -ErrorAction SilentlyContinue
        foreach ($ef in $editorFiles) {
            if ($WhatIf) {
                Write-Host "  [WOULD DELETE CACHE] $($ef.Name)" -ForegroundColor DarkYellow
            } else {
                Remove-Item $ef.FullName -Force -ErrorAction SilentlyContinue
            }
            $cacheDeleted++
        }
    }
}

Write-Host ""
Write-Host "Cache files cleaned: $cacheDeleted"

# ============================================================
# FINAL SUMMARY
# ============================================================
Write-Host ""
Write-Host "=" * 60
$totalDeleted = ($deletedCount * 2) + $cacheDeleted  # ogg + import + cache
if ($WhatIf) {
    Write-Host "PREVIEW COMPLETE" -ForegroundColor Yellow
    Write-Host "  Music files to remove: $deletedCount (+ their .import files)"
    Write-Host "  Cache files to remove: $cacheDeleted"
    Write-Host ""
    Write-Host "Run without -WhatIf to actually delete files." -ForegroundColor Yellow
} else {
    Write-Host "DONE" -ForegroundColor Green
    Write-Host "  Music files removed: $deletedCount (+ their .import files)"
    Write-Host "  Cache files removed: $cacheDeleted"
}
Write-Host "=" * 60
