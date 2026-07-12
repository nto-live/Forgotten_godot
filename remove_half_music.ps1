# ============================================================
# Remove a Random Half of .ogg Files from audio/music
# ============================================================
# Randomly selects 50% of .ogg files and deletes them along
# with their .ogg.import sidecar files and .godot cache entries.
#
# Usage:
#   powershell -ExecutionPolicy Bypass -File "remove_half_music.ps1"
#   powershell -ExecutionPolicy Bypass -File "remove_half_music.ps1" -WhatIf
#
# ============================================================

param(
    [switch]$WhatIf  # Preview mode - show what would be deleted without deleting
)

# ============================================================
# CONFIGURATION
# ============================================================
$musicDir      = Join-Path $PSScriptRoot "audio\music"
$godotImported = Join-Path $PSScriptRoot ".godot\imported"
$godotEditor   = Join-Path $PSScriptRoot ".godot\editor"

# ============================================================
# PROTECTED FILES - never deleted regardless of random selection
# ============================================================
$protected = @(
    "Victory.ogg"
    "Victory.wav"
)

# ============================================================
# SCRIPT START
# ============================================================
Write-Host ("=" * 60)
Write-Host "Random Half Music Removal"
Write-Host ("=" * 60)
Write-Host ""
Write-Host "Music directory: $musicDir"
Write-Host ""

if ($WhatIf) {
    Write-Host "[WHATIF MODE] No files will actually be deleted." -ForegroundColor Yellow
    Write-Host ""
}

if (!(Test-Path $musicDir)) {
    Write-Host "ERROR: Music directory not found at $musicDir" -ForegroundColor Red
    exit 1
}

# Get all .ogg files, excluding .ogg.import sidecars and protected files
$allOgg = Get-ChildItem -Path $musicDir -Filter "*.ogg" |
    Where-Object { $_.Name -notlike "*.ogg.import" -and $protected -notcontains $_.Name }

$totalCount = $allOgg.Count
$deleteCount = [math]::Floor($totalCount / 2)

Write-Host "Total .ogg files found: $totalCount  (protected: $($protected.Count))"
Write-Host "Files to delete:        $deleteCount  (~50%)"
Write-Host "Files to keep:          $($totalCount - $deleteCount)"
Write-Host ""

# Randomly shuffle and take the first half
$toDelete = $allOgg | Get-Random -Count $deleteCount

$deletedMusic  = 0
$deletedImport = 0
$deletedCache  = 0

foreach ($file in $toDelete) {
    $oggPath    = $file.FullName
    $importPath = "$oggPath.import"

    if ($WhatIf) {
        Write-Host "  [WOULD DELETE] $($file.Name)" -ForegroundColor Red
        if (Test-Path $importPath) {
            Write-Host "  [WOULD DELETE] $($file.Name).import" -ForegroundColor DarkRed
        }
    } else {
        Remove-Item $oggPath -Force -ErrorAction SilentlyContinue
        Write-Host "  [DELETED] $($file.Name)" -ForegroundColor Red
        $deletedMusic++

        if (Test-Path $importPath) {
            Remove-Item $importPath -Force -ErrorAction SilentlyContinue
            $deletedImport++
        }
    }
}

Write-Host ""
Write-Host ("-" * 60)

# ============================================================
# Clean .godot cache for deleted files
# ============================================================
Write-Host "Cleaning .godot caches..."

foreach ($file in $toDelete) {
    $escaped = $file.Name.Replace("[", "``[").Replace("]", "``]")

    if (Test-Path $godotImported) {
        $cacheFiles = Get-ChildItem -Path $godotImported -Filter "*$escaped*" -ErrorAction SilentlyContinue
        foreach ($cf in $cacheFiles) {
            if ($WhatIf) {
                Write-Host "  [WOULD DELETE CACHE] $($cf.Name)" -ForegroundColor DarkYellow
            } else {
                Remove-Item $cf.FullName -Force -ErrorAction SilentlyContinue
                $deletedCache++
            }
        }
    }

    if (Test-Path $godotEditor) {
        $editorFiles = Get-ChildItem -Path $godotEditor -Filter "*$escaped*" -ErrorAction SilentlyContinue
        foreach ($ef in $editorFiles) {
            if ($WhatIf) {
                Write-Host "  [WOULD DELETE CACHE] $($ef.Name)" -ForegroundColor DarkYellow
            } else {
                Remove-Item $ef.FullName -Force -ErrorAction SilentlyContinue
                $deletedCache++
            }
        }
    }
}

# ============================================================
# FINAL SUMMARY
# ============================================================
Write-Host ""
Write-Host ("=" * 60)
if ($WhatIf) {
    Write-Host "PREVIEW COMPLETE" -ForegroundColor Yellow
    Write-Host "  Would delete: $deleteCount .ogg files (+ their .import sidecars + cache)"
    Write-Host ""
    Write-Host "Run without -WhatIf to actually delete files." -ForegroundColor Yellow
} else {
    Write-Host "DONE" -ForegroundColor Green
    Write-Host "  Music files removed: $deletedMusic"
    Write-Host "  Import files removed: $deletedImport"
    Write-Host "  Cache files removed:  $deletedCache"
}
Write-Host ("=" * 60)
