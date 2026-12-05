# Stages the RTX 20/30 DLSS SR / RR acceleration files of sdli1995's dlssg_for_sm86 (0.4.3 and newer).
#
# The mod's release zip carries dlssg_sm86\sr\ (NVIDIA's DLSS 310.9.16 snippet + the mod's INT8 SR kernels) and
# dlssg_sm86\rr\ (DLSS-D 310.9.0 + INT8 RR kernels), about 186 MB. They are staged apart from Dll version\dlssg_sm86
# so the installer can offer them as an optional component; the standalone zip adds them under
# OptiScaler\dlssg_sm86\dlssg_sm86\. OptiScaler v0.10.5+ turns SR / RR acceleration on only when these files exist.
#
# Each file is checked against the size and SHA-256 in the release's manifest.json. A release without sr\ / rr\ (an
# older build or another fork) is skipped with a warning; a file that does not match its manifest stops the build.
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

# Never leave files from an older release behind.
if (Test-Path -LiteralPath $Destination) { Remove-Item -LiteralPath $Destination -Recurse -Force }

$manifestPath = Join-Path $ReleaseRoot 'manifest.json'
$missing = @($routeFiles | Where-Object { -not (Test-Path -LiteralPath (Join-Path $ReleaseRoot $_)) })
if ($missing.Count -gt 0 -or -not (Test-Path -LiteralPath $manifestPath)) {
    Write-Host "  dlssg_for_sm86 SR / RR files not in this release (needs sdli1995 0.4.3+); SR / RR add-on skipped" -ForegroundColor Yellow
    return
}

$manifest = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
foreach ($rel in $routeFiles) {
    $entry = $manifest.files | Where-Object { $_.path -eq $rel } | Select-Object -First 1
    if (-not $entry) { throw "dlssg_for_sm86 manifest.json has no entry for $rel" }

    $src = Join-Path $ReleaseRoot $rel
    $size = (Get-Item -LiteralPath $src).Length
    $hash = (Get-FileHash -LiteralPath $src -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($size -ne [int64]$entry.size -or $hash -ne ([string]$entry.sha256).ToLowerInvariant()) {
        throw "dlssg_for_sm86 $rel does not match manifest.json (size $size / $($entry.size), sha256 $hash / $($entry.sha256))"
    }

    # dlssg_sm86/sr/x.dll -> <Destination>\sr\x.dll
    $dest = Join-Path $Destination ($rel.Substring('dlssg_sm86/'.Length) -replace '/', '\')
    New-Item -ItemType Directory -Path (Split-Path -Parent $dest) -Force | Out-Null
    Copy-Item -LiteralPath $src -Destination $dest -Force
}

$version = if ($manifest.bundle -and $manifest.bundle.version) { $manifest.bundle.version } else { 'unknown' }
Write-Host "  Staged dlssg_sm86 SR / RR add-on (sdli1995 $version, checked against manifest.json) -> $Destination" -ForegroundColor Green
