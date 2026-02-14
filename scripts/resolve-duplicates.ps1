param(
    [string]$RepoPath = (Get-Location).Path
)

Set-Location $RepoPath

Write-Output "Repo: $RepoPath"

try {
    git fetch origin main --quiet 2>$null
} catch {
    Write-Output 'Warning: git fetch failed or origin/main not available.'
}

$timestamp = Get-Date -Format yyyyMMddHHmmss
$dupDir = Join-Path $RepoPath ".duplicates_$timestamp"
New-Item -ItemType Directory -Force -Path $dupDir | Out-Null

function Get-NormalizedFileName($name) {
    $base = [System.IO.Path]::GetFileNameWithoutExtension($name)
    $ext = [System.IO.Path]::GetExtension($name)
    $normBase = $base -replace ' \(\d+\)$',''
    return "$normBase$ext"
}

$files = Get-ChildItem -Recurse -File -ErrorAction SilentlyContinue |
    Where-Object { $_.FullName -notmatch '\\.git\\' -and $_.FullName -notmatch '\.duplicates_' }

$groups = @{}
foreach ($f in $files) {
    $dir = $f.DirectoryName
    $norm = Get-NormalizedFileName($f.Name)
    $key = Join-Path $dir $norm
    if (-not $groups.ContainsKey($key)) { $groups[$key] = @() }
    $groups[$key] += $f
}

$changed = $false

foreach ($key in $groups.Keys) {
    $group = $groups[$key]
    if ($group.Count -le 1) { continue }

    $newest = $group | Sort-Object LastWriteTime -Descending | Select-Object -First 1

    $targetPath = $key
    if ($newest.FullName -ne $targetPath) {
        Write-Output "Replacing target $targetPath with newest: $($newest.FullName)"
        Copy-Item -Path $newest.FullName -Destination $targetPath -Force
        $changed = $true
    }

    foreach ($dup in $group) {
        if ($dup.FullName -eq $targetPath) { continue }
        $rel = $dup.FullName.Substring($RepoPath.Length).TrimStart('\\')
        $dest = Join-Path $dupDir $rel
        New-Item -ItemType Directory -Force -Path (Split-Path $dest -Parent) | Out-Null
        Write-Output "Moving duplicate $($dup.FullName) -> $dest"
        Move-Item -Path $dup.FullName -Destination $dest -Force
        $changed = $true
    }

    $relPath = $targetPath.Substring($RepoPath.Length + 1) -replace '\\','/'
    try {
        $remoteTsStr = git log -1 --format=%ct origin/main -- "$relPath" 2>$null
    } catch {
        $remoteTsStr = $null
    }

    if ($remoteTsStr -and $remoteTsStr -ne '') {
        $remoteEpoch = [int64]$remoteTsStr
        $remoteDate = [DateTimeOffset]::FromUnixTimeSeconds($remoteEpoch).DateTime
        $localDate = (Get-Item $targetPath).LastWriteTime

        if ($remoteDate -gt $localDate) {
            Write-Output "Remote version is newer for $relPath (remote: $remoteDate, local: $localDate). Overwriting local."
            try {
                git show "origin/main:$relPath" | Out-File -Encoding utf8 -FilePath $targetPath -Force
                $changed = $true
            } catch {
                Write-Output "Failed to write remote content for ${relPath}: $_"
            }
        } else {
            Write-Output "Local version is newer for $relPath (local: $localDate, remote: $remoteDate). Keeping local."
        }
    }

    git add -- "$targetPath" 2>$null
}

if ($changed) {
    $status = git status --porcelain
    if ($status) {
        git commit -m "chore: resolve duplicates  keep newest copies"
        if ($LASTEXITCODE -ne 0) {
            Write-Output 'Commit failed or nothing to commit.'
        }
    }
    Write-Output "Duplicates resolved. Moved extras to: $dupDir"
} else {
    Write-Output 'No duplicates found; nothing changed.'
}

Write-Output 'Done.'
