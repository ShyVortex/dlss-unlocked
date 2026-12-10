# Stages the RTX 20/30 DLSS SR / RR acceleration files of sdli1995's dlssg_for_sm86 (0.4.3 and newer).
#
# The mod's release zip carries dlssg_sm86\sr\ (NVIDIA's DLSS 310.9.16 snippet + the mod's INT8 SR kernels) and
# dlssg_sm86\rr\ (DLSS-D 310.9.0 + INT8 RR kernels), about 186 MB. They are staged apart from Dll version\dlssg_sm86
# so the installer can offer them as an optional component; the standalone zip adds them under
# OptiScaler\dlssg_sm86\dlssg_sm86\. OptiScaler v0.10.5+ turns SR / RR acceleration on only when these files exist.
#
# Each file is checked against the size and SHA-256 in the release's manifest.json. Bugfix releases (0.4.3-bugfix2)
# ship no manifest.json: their files are checked against the sizes and SHA-256 pinned below instead, taken from the
# release zip whose SHA-256 matches the release notes. A release without sr\ / rr\, or without a manifest and with
# files that match no pinned release, is skipped with a warning; a file that does not match its manifest stops the
# build.
# Runs under Windows PowerShell 5.1 (CI) and PowerShell 7.
#
# Usage: .\tools\Stage-DlssgSm86SrRr.ps1 -ReleaseRoot <extracted release folder> -Destination <Dll version\dlssg_sm86_srrr>

param(
    [Parameter(Mandatory = $true)]
    [string]$ReleaseRoot,
    [Parameter(Mandatory = $true)]
    [string]$Destination
)

$ErrorActionPreference = 'Stop'

$routeFiles = @(
    'dlssg_sm86/sr/nvngx_dlss.dll',
    'dlssg_sm86/sr/sr_kernels.dll',
    'dlssg_sm86/rr/nvngx_dlssd.dll',
    'dlssg_sm86/rr/rr_kernels.dll'
)

# sr\ / rr\ files of releases without manifest.json: version -> path -> size, SHA-256.
$pinnedReleases = [ordered]@{
    '0.4.3-bugfix2' = @{
        'dlssg_sm86/sr/nvngx_dlss.dll'  = @(74187376, '858ccff96360c3098db9264cd6f13d04a027e09b6ce7ad5bbc297570e824b4f2')
        'dlssg_sm86/sr/sr_kernels.dll'  = @(24449824, 'da77fb2ee39137145545511b68a179c85942b32615ddc615dcc4807a9c48801c')
        'dlssg_sm86/rr/nvngx_dlssd.dll' = @(79669360, '8be37e0da7a04852a84e45315f7d231ca59a3c3c71f6b4ea9680e883966b3cbf')
        'dlssg_sm86/rr/rr_kernels.dll'  = @(7882528, '66450c1e516c8341323adb95eb4b872b8165ee6bec0edc0c7919368c94d4cc7a')
    }
}

# Never leave files from an older release behind.
if (Test-Path -LiteralPath $Destination) { Remove-Item -LiteralPath $Destination -Recurse -Force }

$manifestPath = Join-Path $ReleaseRoot 'manifest.json'
$missing = @($routeFiles | Where-Object { -not (Test-Path -LiteralPath (Join-Path $ReleaseRoot $_)) })
if ($missing.Count -gt 0) {
    Write-Host "  dlssg_for_sm86 SR / RR files not in this release (needs sdli1995 0.4.3+); SR / RR add-on skipped" -ForegroundColor Yellow
    return
}

$actual = @{}
foreach ($rel in $routeFiles) {
    $src = Join-Path $ReleaseRoot $rel
    $actual[$rel] = @((Get-Item -LiteralPath $src).Length, (Get-FileHash -LiteralPath $src -Algorithm SHA256).Hash.ToLowerInvariant())
}

$manifest = $null
$version = 'unknown'
$checkedAgainst = 'manifest.json'
if (Test-Path -LiteralPath $manifestPath) {
    $manifest = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
    if ($manifest.bundle -and $manifest.bundle.version) { $version = $manifest.bundle.version }
} else {
    foreach ($pinned in $pinnedReleases.GetEnumerator()) {
        $matchesAll = $true
        foreach ($rel in $routeFiles) {
            if ($actual[$rel][0] -ne $pinned.Value[$rel][0] -or $actual[$rel][1] -ne $pinned.Value[$rel][1]) { $matchesAll = $false; break }
        }
        if ($matchesAll) { $version = $pinned.Key; $checkedAgainst = 'pinned SHA-256'; break }
    }
    if ($checkedAgainst -ne 'pinned SHA-256') {
        Write-Host "  dlssg_for_sm86 release has no manifest.json and its SR / RR files match no pinned release; SR / RR add-on skipped" -ForegroundColor Yellow
        return
    }
}

foreach ($rel in $routeFiles) {
    $src = Join-Path $ReleaseRoot $rel
    $size = $actual[$rel][0]
    $hash = $actual[$rel][1]
    if ($manifest) {
        $entry = $manifest.files | Where-Object { $_.path -eq $rel } | Select-Object -First 1
        if (-not $entry) { throw "dlssg_for_sm86 manifest.json has no entry for $rel" }
        if ($size -ne [int64]$entry.size -or $hash -ne ([string]$entry.sha256).ToLowerInvariant()) {
            throw "dlssg_for_sm86 $rel does not match manifest.json (size $size / $($entry.size), sha256 $hash / $($entry.sha256))"
        }
    }

    # dlssg_sm86/sr/x.dll -> <Destination>\sr\x.dll
    $dest = Join-Path $Destination ($rel.Substring('dlssg_sm86/'.Length) -replace '/', '\')
    New-Item -ItemType Directory -Path (Split-Path -Parent $dest) -Force | Out-Null
    Copy-Item -LiteralPath $src -Destination $dest -Force
}

Write-Host "  Staged dlssg_sm86 SR / RR add-on (sdli1995 $version, checked against $checkedAgainst) -> $Destination" -ForegroundColor Green
