# DLSS-Unlocked OptiScaler-NR-PreSR-MFG Build Script
# This script downloads or extracts OptiScaler-NR-PreSR-MFG releases and copies files to the build structure

param(
    [string]$OptiScalerPath = "",
    [string]$OptiScalerVersion = "v0.10.10",
    [string]$TagName = "",
    [string]$StreamlinePath = "",
    [string]$StreamlineUrl = "https://github.com/NVIDIA-RTX/Streamline/releases/download/v2.14.16/streamline-sdk-v2.14.16.zip",
    [string]$PatchedDlssnrUrl = "https://www.dropbox.com/scl/fi/7seq4ci14u8laj3v7h21q/nvngx_dlssnr.dll?rlkey=lxjwf7zdl26g66t10isnogism&st=9omklihc&dl=1",
    [string]$OriginalDlssnrUrl = "https://www.dropbox.com/scl/fi/77w2lo8dm7inwboafznos/nvngx_dlssnr_original.dll?rlkey=kuvg1yt7qi89kri3o4wyjhwgd&st=uwov3buy&dl=1",
    [string]$StreamlineDlssNrUrl = "https://files.catbox.moe/sckb7i.dll",
    [string]$DlssgSm86Source = "https://github.com/sdli1995/dlssg_for_sm86",
    [string]$DlssgSm86ReleaseZipUrl = "https://github.com/sdli1995/dlssg_for_sm86/releases/download/0.4.3-bugfix2/dlssg-release-0.4.3-bugfix2-x64.zip",
    [switch]$DownloadLatest = $false,
    [switch]$CreateStandaloneZip = $false
)

$ErrorActionPreference = "Stop"

Write-Host "DLSS-Unlocked OptiScaler-NR-PreSR-MFG Build Script" -ForegroundColor Green
Write-Host "==========================================================" -ForegroundColor Green

$Repo = "ShyVortex/OptiScaler-NR-PreSR-MFG"
$TempDir = "temp_optiscaler"

# Determine OptiScaler archive path or download
if ($OptiScalerPath -eq "" -or $DownloadLatest) {
    Write-Host "Fetching release information from $Repo..." -ForegroundColor Yellow
    $headers = @{
        'Accept' = 'application/vnd.github.v3+json'
        'User-Agent' = 'DLSS-Unlocked'
    }

    try {
        if ($OptiScalerVersion -and $OptiScalerVersion -ne "latest" -and -not $DownloadLatest) {
            $url = "https://api.github.com/repos/$Repo/releases/tags/$OptiScalerVersion"
            $release = Invoke-RestMethod -Uri $url -Headers $headers
        } else {
            try {
                $url = "https://api.github.com/repos/$Repo/releases/latest"
                $release = Invoke-RestMethod -Uri $url -Headers $headers
            } catch {
                # Fallback to the latest available release (including pre-releases if latest tag is not set)
                $url = "https://api.github.com/repos/$Repo/releases"
                $releases = Invoke-RestMethod -Uri $url -Headers $headers
                $release = $releases | Where-Object { $_.prerelease -eq $false } | Sort-Object -Property { [datetime]$_.published_at } -Descending | Select-Object -First 1
                if (-not $release) {
                    $release = $releases | Sort-Object -Property { [datetime]$_.published_at } -Descending | Select-Object -First 1
                }
                if (-not $release) {
                    try {
                        $tags = Invoke-RestMethod -Uri "https://api.github.com/repos/$Repo/tags" -Headers $headers
                        if ($tags -and $tags.Count -gt 0) {
                            $firstTag = $tags[0].name
                            $release = Invoke-RestMethod -Uri "https://api.github.com/repos/$Repo/releases/tags/$firstTag" -Headers $headers
                        }
                    } catch {}
                }
            }
        }

        $asset = $release.assets | Where-Object {
            ($_.name -match "OptiScaler.*\.zip$" -or $_.name -match "OptiScaler.*\.7z$") -and $_.name -notmatch "addon"
        } | Select-Object -First 1

        if (-not $asset) {
            Write-Host "Error: Could not find OptiScaler asset in release" -ForegroundColor Red
            exit 1
        }

        if (!(Test-Path $TempDir)) {
            New-Item -ItemType Directory -Path $TempDir | Out-Null
        }

        # Determine asset hash (SHA-256 digest or updated_at_id fallback)
        $remoteAssetHash = ""
        if ($asset.PSObject.Properties['digest'] -and $asset.digest) {
            $remoteAssetHash = ($asset.digest -replace '^sha256:', '').Substring(0, [math]::Min(16, ($asset.digest -replace '^sha256:', '').Length))
        } elseif ($asset.PSObject.Properties['updated_at'] -and $asset.updated_at) {
            $remoteAssetHash = "$($asset.updated_at)_$($asset.id)"
        }

        $OptiScalerPath = Join-Path $TempDir $asset.name
        $hashFile = Join-Path $TempDir ".optiscaler_hash"
        $localHash = if (Test-Path $hashFile) { (Get-Content $hashFile -Raw).Trim() } else { "" }

        $needsOptiDownload = (-not (Test-Path $OptiScalerPath)) -or ($remoteAssetHash -and ($localHash -ne $remoteAssetHash)) -or $DownloadLatest

        if ($needsOptiDownload) {
            if ($remoteAssetHash -and $localHash -and ($localHash -ne $remoteAssetHash)) {
                Write-Host "New OptiScaler asset version detected ($remoteAssetHash vs local $localHash). Updating archive..." -ForegroundColor Yellow
            } else {
                Write-Host "Downloading $($asset.name) from $($asset.browser_download_url)..." -ForegroundColor Yellow
            }
            Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $OptiScalerPath -UseBasicParsing
            Write-Host "Download complete: $OptiScalerPath" -ForegroundColor Green
            if ($remoteAssetHash) {
                Set-Content -Path $hashFile -Value $remoteAssetHash -Encoding ASCII
            }
        } else {
            Write-Host "OptiScaler archive is up to date ($localHash). Using cached $OptiScalerPath." -ForegroundColor Green
        }
    } catch {
        Write-Host "Failed to download from GitHub API: $($_.Exception.Message)" -ForegroundColor Yellow
        if ($OptiScalerPath -eq "" -or !(Test-Path $OptiScalerPath)) {
            Write-Host "Error: Please specify a valid -OptiScalerPath" -ForegroundColor Red
            exit 1
        }
    }
}

# Verify OptiScaler archive exists
if (!(Test-Path $OptiScalerPath)) {
    Write-Host "Error: OptiScaler archive not found at: $OptiScalerPath" -ForegroundColor Red
    exit 1
}

Write-Host "Using OptiScaler archive: $OptiScalerPath" -ForegroundColor Cyan

# Extraction directory
$ExtractDir = Join-Path $TempDir "extracted"
if (Test-Path $ExtractDir) {
    Remove-Item -Path $ExtractDir -Recurse -Force
}
New-Item -ItemType Directory -Path $ExtractDir | Out-Null

Write-Host "Extracting OptiScaler archive..." -ForegroundColor Yellow
if ($OptiScalerPath -match "\.7z$") {
    & 7z x $OptiScalerPath -o"$ExtractDir" -y | Out-Null
} else {
    Expand-Archive -Path $OptiScalerPath -DestinationPath $ExtractDir -Force
}

# Ensure Dll version directory exists
$DllVersionDir = "Dll version"
if (!(Test-Path $DllVersionDir)) {
    New-Item -ItemType Directory -Path $DllVersionDir | Out-Null
}

Write-Host "Copying OptiScaler-NR-PreSR-MFG files to build structure..." -ForegroundColor Yellow

# Helper to find and copy file recursively
function Copy-ExtractedFile {
    param(
        [string]$Pattern,
        [string]$DestinationName
    )
    $found = Get-ChildItem -Path $ExtractDir -Filter $Pattern -Recurse -File | Select-Object -First 1
    if ($found) {
        $destPath = Join-Path $DllVersionDir $DestinationName
        Copy-Item -Path $found.FullName -Destination $destPath -Force
        Write-Host "  $($found.Name) -> $destPath" -ForegroundColor Gray
    } else {
        Write-Host "  Warning: Not found: $Pattern" -ForegroundColor Yellow
    }
}

# Copy OptiScaler main binaries
Copy-ExtractedFile -Pattern "OptiScaler.dll" -DestinationName "dlss-unlocked-upscaler.dll"
Copy-ExtractedFile -Pattern "OptiScaler.dll" -DestinationName "OptiScaler.dll"
Copy-ExtractedFile -Pattern "nvngx.dll_dlssnr.dll" -DestinationName "nvngx.dll_dlssnr.dll"
Copy-ExtractedFile -Pattern "OptiScaler.ini" -DestinationName "OptiScaler.ini.template"
Copy-Item -Path "$DllVersionDir\OptiScaler.ini.template" -Destination "$DllVersionDir\OptiScaler.ini" -Force

# Copy XeSS and XeLL
Copy-ExtractedFile -Pattern "libxess.dll" -DestinationName "libxess.dll"
Copy-ExtractedFile -Pattern "libxess_dx11.dll" -DestinationName "libxess_dx11.dll"
Copy-ExtractedFile -Pattern "libxess_fg.dll" -DestinationName "libxess_fg.dll"
Copy-ExtractedFile -Pattern "libxell.dll" -DestinationName "libxell.dll"

# Copy FidelityFX
Copy-ExtractedFile -Pattern "amd_fidelityfx_dx12.dll" -DestinationName "amd_fidelityfx_dx12.dll"
Copy-ExtractedFile -Pattern "amd_fidelityfx_framegeneration_dx12.dll" -DestinationName "amd_fidelityfx_framegeneration_dx12.dll"
Copy-ExtractedFile -Pattern "amd_fidelityfx_loader_dx12.dll" -DestinationName "amd_fidelityfx_loader_dx12.dll"
Copy-ExtractedFile -Pattern "amd_fidelityfx_upscaler_dx12.dll" -DestinationName "amd_fidelityfx_upscaler_dx12.dll"
Copy-ExtractedFile -Pattern "amd_fidelityfx_vk.dll" -DestinationName "amd_fidelityfx_vk.dll"

# Copy D3D12Core (ensure it is placed directly in root, not duplicated in D3D12_OptiScaler)
Copy-ExtractedFile -Pattern "D3D12Core.dll" -DestinationName "D3D12Core.dll"
if (Test-Path "$DllVersionDir\D3D12_OptiScaler") {
    Remove-Item -Path "$DllVersionDir\D3D12_OptiScaler" -Recurse -Force
}

# Copy Licenses
Copy-ExtractedFile -Pattern "XeSS_LICENSE.txt" -DestinationName "XeSS_LICENSE.txt"
Copy-ExtractedFile -Pattern "FidelityFX_LICENSE.md" -DestinationName "FidelityFX_LICENSE.md"
Copy-ExtractedFile -Pattern "FidelityFX_v2_LICENSE.md" -DestinationName "FidelityFX_v2_LICENSE.md"
Copy-ExtractedFile -Pattern "DirectX_LICENSE.txt" -DestinationName "DirectX_LICENSE.txt"
Copy-ExtractedFile -Pattern "RenoDX_ATTRIBUTION.txt" -DestinationName "RenoDX_ATTRIBUTION.txt"
if (Test-Path "Licenses\REFramework_LICENSE.txt") {
    Copy-Item -Path "Licenses\REFramework_LICENSE.txt" -Destination (Join-Path $DllVersionDir "REFramework_LICENSE.txt") -Force
}

# Copy nvfp4 folder if present
$foundNvfp4 = Get-ChildItem -Path $ExtractDir -Filter "nvfp4" -Recurse -Directory | Select-Object -First 1
if ($foundNvfp4) {
    $destNvfp4 = Join-Path $DllVersionDir "nvfp4"
    if (Test-Path $destNvfp4) { Remove-Item -Path $destNvfp4 -Recurse -Force }
    Copy-Item -Path $foundNvfp4.FullName -Destination $DllVersionDir -Recurse -Force
    Write-Host "  nvfp4 -> $destNvfp4" -ForegroundColor Gray
}

# Save OptiScaler hash file in build directory
$optiHashToSave = if ($remoteAssetHash) { $remoteAssetHash } else { $localHash }
if ($optiHashToSave) {
    Set-Content -Path (Join-Path $DllVersionDir ".optiscaler_hash") -Value $optiHashToSave -Encoding ASCII
}

# nvsmooth30.dll: the newer NVSmooth30 of the OptiScaler package copy and SM86/smooth-motion.asi ships
$foundNvSmooth = Get-ChildItem -Path $ExtractDir -Filter "nvsmooth30.dll" -Recurse -File | Select-Object -First 1
$packageNvSmooth = if ($foundNvSmooth) { $foundNvSmooth.FullName } else { "" }
& (Join-Path $PSScriptRoot "tools\Select-NvSmooth30.ps1") -PackageDll $packageNvSmooth -AsiPath "SM86\smooth-motion.asi" -Destination (Join-Path $DllVersionDir "nvsmooth30.dll")

# Handle NVIDIA Streamline download & extraction
$StreamlineDir = Join-Path $DllVersionDir "streamline"
if (!(Test-Path $StreamlineDir)) {
    New-Item -ItemType Directory -Path $StreamlineDir | Out-Null
}

$tempStreamlineExtractDir = Join-Path $TempDir "streamline_extracted"
if (Test-Path $tempStreamlineExtractDir) { Remove-Item -Path $tempStreamlineExtractDir -Recurse -Force }
New-Item -ItemType Directory -Path $tempStreamlineExtractDir | Out-Null

if ($StreamlinePath -and (Test-Path $StreamlinePath)) {
    Write-Host "Extracting local NVIDIA Streamline package ($StreamlinePath)..." -ForegroundColor Yellow
    Expand-Archive -Path $StreamlinePath -DestinationPath $tempStreamlineExtractDir -Force
} elseif ($StreamlineUrl) {
    $tempStreamlineZip = Join-Path $TempDir "streamline.zip"
    Write-Host "Downloading NVIDIA Streamline package from $StreamlineUrl..." -ForegroundColor Yellow
    try {
        Invoke-WebRequest -Uri $StreamlineUrl -OutFile $tempStreamlineZip -UseBasicParsing -TimeoutSec 300
        Expand-Archive -Path $tempStreamlineZip -DestinationPath $tempStreamlineExtractDir -Force
        Remove-Item -Path $tempStreamlineZip -Force
        Write-Host "NVIDIA Streamline archive downloaded and extracted." -ForegroundColor Green
    } catch {
        Write-Host "Warning: Could not download Streamline files: $($_.Exception.Message)" -ForegroundColor Yellow
    }
}

if (Test-Path $tempStreamlineExtractDir) {
    # Locate bin/x64 directory in extracted archive
    $binX64Dir = Join-Path $tempStreamlineExtractDir "bin\x64"
    if (-not (Test-Path $binX64Dir)) {
        $foundX64 = Get-ChildItem -Path $tempStreamlineExtractDir -Recurse -Directory -Filter "x64" | Where-Object { $_.FullName -like "*bin*x64*" } | Select-Object -First 1
        if ($foundX64) { $binX64Dir = $foundX64.FullName } else { $binX64Dir = $tempStreamlineExtractDir }
    }

    # Copy all files directly from bin/x64 into $StreamlineDir without exclusions
    Get-ChildItem -Path $binX64Dir -File | ForEach-Object {
        Copy-Item -Path $_.FullName -Destination $StreamlineDir -Force
        Write-Host "  Streamline file: $($_.Name)" -ForegroundColor Gray
    }

    Remove-Item -Path $tempStreamlineExtractDir -Recurse -Force
}

# Download missing original nvngx_dlssnr.dll for OptiScaler/streamline
if ($OriginalDlssnrUrl) {
    $targetOrigDlssnr = Join-Path $StreamlineDir "nvngx_dlssnr.dll"
    if (-not (Test-Path $targetOrigDlssnr)) {
        Write-Host "Downloading original nvngx_dlssnr.dll for Streamline from $OriginalDlssnrUrl..." -ForegroundColor Yellow
        try {
            Invoke-WebRequest -Uri $OriginalDlssnrUrl -OutFile $targetOrigDlssnr -UseBasicParsing -TimeoutSec 300
            Write-Host "Original nvngx_dlssnr.dll downloaded to $targetOrigDlssnr" -ForegroundColor Green
        } catch {
            Write-Host "Warning: Could not download original nvngx_dlssnr.dll: $($_.Exception.Message)" -ForegroundColor Yellow
        }
    } else {
        Write-Host "Original nvngx_dlssnr.dll already present in Streamline folder." -ForegroundColor Gray
    }
}

# Download missing sl.dlss_nr.dll for OptiScaler/streamline
if ($StreamlineDlssNrUrl) {
    $targetSlDlssNr = Join-Path $StreamlineDir "sl.dlss_nr.dll"
    if (-not (Test-Path $targetSlDlssNr)) {
        Write-Host "Downloading sl.dlss_nr.dll for Streamline from $StreamlineDlssNrUrl..." -ForegroundColor Yellow
        try {
            Invoke-WebRequest -Uri $StreamlineDlssNrUrl -OutFile $targetSlDlssNr -UseBasicParsing -TimeoutSec 300
            Write-Host "sl.dlss_nr.dll downloaded to $targetSlDlssNr" -ForegroundColor Green
        } catch {
            Write-Host "Warning: Could not download sl.dlss_nr.dll: $($_.Exception.Message)" -ForegroundColor Yellow
        }
    } else {
        Write-Host "sl.dlss_nr.dll already present in Streamline folder." -ForegroundColor Gray
    }
}

# Validate that all required Streamline files exist
$requiredStreamlineFiles = @("sl.interposer.dll", "sl.common.dll", "sl.dlss.dll", "sl.dlss_g.dll", "sl.deepdvc.dll", "nvngx_dlssnr.dll", "sl.dlss_nr.dll")
$missingStreamlineFiles = @()
foreach ($rf in $requiredStreamlineFiles) {
    $rfPath = Join-Path $StreamlineDir $rf
    if (-not (Test-Path $rfPath)) {
        $missingStreamlineFiles += $rf
    }
}
if ($missingStreamlineFiles.Count -gt 0) {
    Write-Warning "Streamline validation warning: Missing files in ${StreamlineDir}: $($missingStreamlineFiles -join ', ')"
} else {
    Write-Host "Streamline files verified (including sl.interposer.dll, sl.deepdvc.dll, and sl.dlss_nr.dll)" -ForegroundColor Green
}

# Download patched nvngx_dlssnr.dll to root build directory
if ($PatchedDlssnrUrl) {
    Write-Host "Downloading patched nvngx_dlssnr.dll from $PatchedDlssnrUrl..." -ForegroundColor Yellow
    $targetDlssnrPath = Join-Path $DllVersionDir "nvngx_dlssnr.dll"
    try {
        Invoke-WebRequest -Uri $PatchedDlssnrUrl -OutFile $targetDlssnrPath -UseBasicParsing -TimeoutSec 300
        Write-Host "Patched nvngx_dlssnr.dll downloaded to $targetDlssnrPath" -ForegroundColor Green
    } catch {
        Write-Host "Warning: Could not download patched nvngx_dlssnr.dll: $($_.Exception.Message)" -ForegroundColor Yellow
    }
}

# Download and bundle dlssg_for_sm86 (Turing/Ampere MFG unlocker)
$DlssgSm86Dir = Join-Path $DllVersionDir "dlssg_sm86"
if (!(Test-Path $DlssgSm86Dir)) {
    New-Item -ItemType Directory -Path $DlssgSm86Dir -Force | Out-Null
}

$targetDlssgDll = Join-Path $DlssgSm86Dir "dlssg_sm86.dll"
$targetDlssgIni = Join-Path $DlssgSm86Dir "dlssg_sm86.ini"
$targetNotices = Join-Path $DlssgSm86Dir "THIRD_PARTY_NOTICES.txt"
$targetModularDir = Join-Path $DlssgSm86Dir "dlssg_sm86"
$targetBackend = Join-Path $targetModularDir "backend\sm86_backend.dll"
$targetKernels = Join-Path $targetModularDir "kernels\fg_kernels.dll"
$targetRuntime = Join-Path $targetModularDir "runtime\nvngx_dlssg.dll"
# RTX 20/30 DLSS SR / RR acceleration files (sdli1995 0.4.3+), staged apart for the optional installer component
$DlssgSm86SrRrDir = Join-Path $DllVersionDir "dlssg_sm86_srrr"
# Written once the SR / RR add-on was looked for in this release (found or not)
$srrrMarker = Join-Path $DlssgSm86Dir ".srrr_staged"

$hashFile = Join-Path $DlssgSm86Dir ".commit_sha"
$sourceRepoFile = Join-Path $DlssgSm86Dir ".source_repo"
$localHash = if (Test-Path $hashFile) { (Get-Content $hashFile -Raw).Trim() } else { "" }
$localRepo = if (Test-Path $sourceRepoFile) { (Get-Content $sourceRepoFile -Raw).Trim() } else { "" }

$isLocalSource = (Test-Path $DlssgSm86Source) -and (Test-Path (Join-Path $DlssgSm86Source "version.dll"))
$dlssgRepo = if (-not $isLocalSource) { ($DlssgSm86Source -replace 'https://github.com/', '').TrimEnd('/') } else { "local" }

# Check remote hash from GitHub API or HEAD ETag if not local
$remoteHash = ""
if (-not $isLocalSource) {
    try {
        $headers = @{ "User-Agent" = "DLSS-Unlocked-Build"; "Accept" = "application/vnd.github.v3+json" }
        $release = Invoke-RestMethod -Uri "https://api.github.com/repos/$dlssgRepo/releases/latest" -Headers $headers -TimeoutSec 10
        if ($release -and $release.tag_name) {
            $remoteHash = $release.tag_name
            $asset = $release.assets | Where-Object { $_.name -like "dlssg-release-*.zip" } | Select-Object -First 1
            if ($asset -and $asset.browser_download_url) {
                $DlssgSm86ReleaseZipUrl = $asset.browser_download_url
            }
        }
    } catch {}

    if (-not $remoteHash) {
        try {
            $commit = Invoke-RestMethod -Uri "https://api.github.com/repos/$dlssgRepo/commits/HEAD" -Headers @{ "User-Agent" = "DLSS-Unlocked-Build"; "Accept" = "application/vnd.github.v3+json" } -TimeoutSec 10
            if ($commit -and $commit.sha) {
                $remoteHash = $commit.sha.Substring(0, 12)
            }
        } catch {}
    }
} else {
    $remoteHash = "local-0.4.3-bugfix2"
}

$filesExist = (Test-Path $targetDlssgDll) -and
              (Test-Path $targetDlssgIni) -and
              (Test-Path $targetBackend) -and
              (Test-Path $targetKernels) -and
              (Test-Path $targetRuntime) -and
              (Test-Path $srrrMarker)

$needsDownload = (-not $filesExist) -or
                 ($remoteHash -and ($localHash -ne $remoteHash)) -or
                 ($localRepo -ne $dlssgRepo)

if ($needsDownload) {
    if ($localRepo -and ($localRepo -ne $dlssgRepo)) {
        Write-Host "dlssg_for_sm86 source changed ($localRepo -> $dlssgRepo). Updating files..." -ForegroundColor Yellow
    } elseif ($remoteHash -and $localHash -and ($localHash -ne $remoteHash)) {
        Write-Host "New dlssg_for_sm86 version detected ($remoteHash vs local $localHash). Updating files..." -ForegroundColor Yellow
    } else {
        Write-Host "Staging dlssg_for_sm86 files from $dlssgRepo..." -ForegroundColor Yellow
    }

    $sourceDir = ""
    $tempZip = Join-Path $TempDir "dlssg_release.zip"
    $tempExtract = Join-Path $TempDir "dlssg_extracted"

    if ($isLocalSource) {
        $sourceDir = $DlssgSm86Source
        Write-Host "Using local dlssg_for_sm86 source: $sourceDir" -ForegroundColor Cyan
    } else {
        Write-Host "Downloading dlssg_for_sm86 package from $DlssgSm86ReleaseZipUrl..." -ForegroundColor Yellow
        if (-not (Test-Path $TempDir)) { New-Item -ItemType Directory -Path $TempDir -Force | Out-Null }
        if (Test-Path $tempExtract) { Remove-Item -Path $tempExtract -Recurse -Force }
        New-Item -ItemType Directory -Path $tempExtract -Force | Out-Null

        try {
            Invoke-WebRequest -Uri $DlssgSm86ReleaseZipUrl -OutFile $tempZip -UseBasicParsing -TimeoutSec 300
            Expand-Archive -Path $tempZip -DestinationPath $tempExtract -Force
            Remove-Item -Path $tempZip -Force
            $sourceDir = $tempExtract
            Write-Host "Extracted dlssg_for_sm86 archive." -ForegroundColor Green
        } catch {
            Write-Host "Warning: Could not download/extract dlssg_for_sm86 release archive: $($_.Exception.Message)" -ForegroundColor Yellow
        }
    }

    if ($sourceDir -and (Test-Path $sourceDir)) {
        # Copy version.dll -> dlssg_sm86.dll
        $srcDll = Join-Path $sourceDir "version.dll"
        if (Test-Path $srcDll) {
            Copy-Item -Path $srcDll -Destination $targetDlssgDll -Force
            Write-Host "  version.dll -> $targetDlssgDll" -ForegroundColor Green
        }

        # Copy dlssg_sm86.ini
        $srcIni = Join-Path $sourceDir "dlssg_sm86.ini"
        if (Test-Path $srcIni) {
            Copy-Item -Path $srcIni -Destination $targetDlssgIni -Force
            Write-Host "  dlssg_sm86.ini -> $targetDlssgIni" -ForegroundColor Green
        }

        # Copy THIRD_PARTY_NOTICES.txt
        $srcNotices = Join-Path $sourceDir "THIRD_PARTY_NOTICES.txt"
        $localNotices = "Licenses\dlssg_sm86_THIRD_PARTY_NOTICES.txt"
        if (Test-Path $srcNotices) {
            Copy-Item -Path $srcNotices -Destination $targetNotices -Force
            Write-Host "  THIRD_PARTY_NOTICES.txt -> $targetNotices" -ForegroundColor Green
        } elseif (Test-Path $localNotices) {
            Copy-Item -Path $localNotices -Destination $targetNotices -Force
            Write-Host "  $localNotices -> $targetNotices" -ForegroundColor Green
        }

        # Stage modular subfolder dlssg_sm86\
        if (-not (Test-Path $targetModularDir)) {
            New-Item -ItemType Directory -Path $targetModularDir -Force | Out-Null
        }

        $srcModularDir = Join-Path $sourceDir "dlssg_sm86"
        if (Test-Path $srcModularDir) {
            # Copy backend, kernels, and runtime (required for FG)
            $components = @("backend", "kernels", "runtime")
            foreach ($comp in $components) {
                $srcComp = Join-Path $srcModularDir $comp
                $destComp = Join-Path $targetModularDir $comp
                if (Test-Path $srcComp) {
                    if (Test-Path $destComp) { Remove-Item -Path $destComp -Recurse -Force }
                    Copy-Item -Path $srcComp -Destination $targetModularDir -Recurse -Force
                    Write-Host "  dlssg_sm86\$comp -> $destComp" -ForegroundColor Green
                }
            }
        }

        # RTX 20/30 DLSS SR / RR acceleration files, each checked against the release manifest.json (or the pinned
        # SHA-256 of a release without one)
        & (Join-Path $PSScriptRoot "tools\Stage-DlssgSm86SrRr.ps1") -ReleaseRoot $sourceDir -Destination $DlssgSm86SrRrDir
        Set-Content -Path $srrrMarker -Value "checked" -Encoding ASCII

        # Explicitly ensure excluded modules are not bundled
        $excludedModules = @("sr", "xefg")
        foreach ($ex in $excludedModules) {
            $exDir = Join-Path $targetModularDir $ex
            if (Test-Path $exDir) {
                Remove-Item -Path $exDir -Recurse -Force
                Write-Host "  Excluded dlssg_sm86\$ex from bundling" -ForegroundColor Gray
            }
        }

        if (-not $isLocalSource -and (Test-Path $tempExtract)) {
            Remove-Item -Path $tempExtract -Recurse -Force
        }

        if ($remoteHash) {
            Set-Content -Path $hashFile -Value $remoteHash -Encoding ASCII
            Set-Content -Path $sourceRepoFile -Value $dlssgRepo -Encoding ASCII
            Write-Host "Saved dlssg_sm86 hash ($remoteHash) and source ($dlssgRepo)." -ForegroundColor Gray
        }
    }
} else {
    # Ensure excluded directories are pruned even on cache hits
    $excludedModules = @("sr", "xefg")
    foreach ($ex in $excludedModules) {
        $exDir = Join-Path $targetModularDir $ex
        if (Test-Path $exDir) {
            Remove-Item -Path $exDir -Recurse -Force
        }
    }
    Write-Host "dlssg_sm86 files are up to date ($localHash from $localRepo)." -ForegroundColor Gray
}

# Copy ReShade.ini for dlssg_sm86 from local SM86 folder
if (Test-Path "SM86\ReShade.ini") {
    Copy-Item -Path "SM86\ReShade.ini" -Destination (Join-Path $DlssgSm86Dir "ReShade.ini") -Force
    Write-Host "  SM86\ReShade.ini -> $DlssgSm86Dir\ReShade.ini" -ForegroundColor Gray
}

Write-Host ""
Write-Host "OptiScaler-NR-PreSR-MFG and Streamline files copied successfully!" -ForegroundColor Green
Write-Host ""
Write-Host "Build directory contents ($DllVersionDir):" -ForegroundColor Cyan
Get-ChildItem $DllVersionDir | Format-Table Name, Length, LastWriteTime -AutoSize

# Configure OptiScaler.ini (safe regex substitution matching commit e71ba60)
$templatePath = "$DllVersionDir\OptiScaler.ini.template"
$targetPath = "$DllVersionDir\OptiScaler.ini"
if (Test-Path $templatePath) {
    Copy-Item -Path $templatePath -Destination $targetPath -Force
}
if (Test-Path $targetPath) {
    $optiIniContent = Get-Content $targetPath -Raw
    # Strip UTF-8 BOM if present
    $optiIniContent = $optiIniContent.TrimStart([char]0xFEFF)
    # Turn on the DLSS MFG unlocker. MfgUnlocker stays auto: OptiScaler picks the RTX 40 unlock or the
    # RTX 20/30 unlocker from the GPU, and switches to External FG mode by itself for RTX 20/30.
    # Never force External=true here: it stops the RTX 40 unlock (it never runs in External FG mode)
    # and puts AMD/Intel GPUs in External FG mode.
    if ($optiIniContent -match '(?m)^MfgUnlock\s*=') {
        $optiIniContent = $optiIniContent -replace '(?m)^MfgUnlock\s*=.*', 'MfgUnlock=true'
    } else {
        $optiIniContent = $optiIniContent -replace '\[DLSSG\]', "[DLSSG]`r`nMfgUnlock=true"
    }
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText((Resolve-Path $targetPath).Path, $optiIniContent, $utf8NoBom)
    Write-Host "Configured OptiScaler.ini (MfgUnlock=true, UTF8 without BOM)" -ForegroundColor Gray
}

if ($CreateStandaloneZip) {
    Write-Host "Creating standalone manual package (dxgi.dll zip)..." -ForegroundColor Yellow
    $manualZipDir = Join-Path $TempDir "manual_package"
    if (Test-Path $manualZipDir) { Remove-Item -Path $manualZipDir -Recurse -Force }
    New-Item -ItemType Directory -Path $manualZipDir | Out-Null

    $optiScalerSubDir = Join-Path $manualZipDir "OptiScaler"
    New-Item -ItemType Directory -Path $optiScalerSubDir | Out-Null

    # 1. Root files: dxgi.dll, OptiScaler.ini, nvngx.dll_dlssnr.dll
    $sourceDll = if (Test-Path "$DllVersionDir\OptiScaler.dll") {
        "$DllVersionDir\OptiScaler.dll"
    } elseif (Test-Path "$DllVersionDir\dlss-unlocked-upscaler.dll") {
        "$DllVersionDir\dlss-unlocked-upscaler.dll"
    } elseif (Test-Path "$DllVersionDir\version.dll") {
        "$DllVersionDir\version.dll"
    } else {
        "$DllVersionDir\dlss-enabler.asi"
    }
    Copy-Item -Path $sourceDll -Destination "$manualZipDir\dxgi.dll" -Force

    if (Test-Path "$DllVersionDir\OptiScaler.ini") {
        Copy-Item -Path "$DllVersionDir\OptiScaler.ini" -Destination "$manualZipDir\OptiScaler.ini" -Force
    }
    if (Test-Path "$DllVersionDir\nvngx.dll_dlssnr.dll") {
        Copy-Item -Path "$DllVersionDir\nvngx.dll_dlssnr.dll" -Destination $manualZipDir -Force
    }
    if (Test-Path "$DllVersionDir\nvngx_dlssnr.dll") {
        Copy-Item -Path "$DllVersionDir\nvngx_dlssnr.dll" -Destination $manualZipDir -Force
    }

    # 2. OptiScaler subfolder files: DLSS Enabler headless, DLSSG mod, upscalers & companion DLLs
    if (Test-Path "$DllVersionDir\dlss-enabler.asi") {
        Copy-Item -Path "$DllVersionDir\dlss-enabler.asi" -Destination "$optiScalerSubDir\dlss-enabler-headless.dll" -Force
    }
    if (Test-Path "$DllVersionDir\nvsmooth30.dll") {
        Copy-Item -Path "$DllVersionDir\nvsmooth30.dll" -Destination "$optiScalerSubDir\nvsmooth30.dll" -Force
        Write-Host "  nvsmooth30.dll -> $optiScalerSubDir\nvsmooth30.dll" -ForegroundColor Gray
    }
    if (Test-Path "$DllVersionDir\nvngx.ini") {
        Copy-Item -Path "$DllVersionDir\nvngx.ini" -Destination $optiScalerSubDir -Force
    }

    # Copy DLSSG mod components (excluding _nvngx.dll to prevent Proton/Linux loader deadlocks)
    if (Test-Path "DLLSG mod\dlssg_to_fsr3_amd_is_better.dll") {
        Copy-Item -Path "DLLSG mod\dlssg_to_fsr3_amd_is_better.dll" -Destination $optiScalerSubDir -Force
    }
    if (Test-Path "DLLSG mod\DisableNvidiaSignatureChecks.reg") {
        Copy-Item -Path "DLLSG mod\DisableNvidiaSignatureChecks.reg" -Destination $optiScalerSubDir -Force
    }
    if (Test-Path "DLLSG mod\RestoreNvidiaSignatureChecks.reg") {
        Copy-Item -Path "DLLSG mod\RestoreNvidiaSignatureChecks.reg" -Destination $optiScalerSubDir -Force
    }

    # Copy upscaler and FidelityFX / XeSS companion DLLs
    $companionDlls = @(
        "amd_fidelityfx_dx12.dll",
        "amd_fidelityfx_framegeneration_dx12.dll",
        "amd_fidelityfx_loader_dx12.dll",
        "amd_fidelityfx_upscaler_dx12.dll",
        "amd_fidelityfx_vk.dll",
        "libxess.dll",
        "libxess_dx11.dll",
        "libxess_fg.dll",
        "libxell.dll",
        "D3D12Core.dll"
    )
    foreach ($cDll in $companionDlls) {
        if (Test-Path "$DllVersionDir\$cDll") {
            Copy-Item -Path "$DllVersionDir\$cDll" -Destination $optiScalerSubDir -Force
        }
    }

    # Ensure D3D12Core.dll is not duplicated in D3D12_OptiScaler subfolder
    if (Test-Path "$optiScalerSubDir\D3D12_OptiScaler") {
        Remove-Item -Path "$optiScalerSubDir\D3D12_OptiScaler" -Recurse -Force
    }

    # Copy nvfp4 folder if present
    if (Test-Path "$DllVersionDir\nvfp4") {
        $destNvfp4 = Join-Path $optiScalerSubDir "nvfp4"
        if (Test-Path $destNvfp4) { Remove-Item -Path $destNvfp4 -Recurse -Force }
        Copy-Item -Path "$DllVersionDir\nvfp4" -Destination $optiScalerSubDir -Recurse -Force
        Write-Host "  nvfp4 -> $destNvfp4" -ForegroundColor Gray
    }

    # Copy NVIDIA Streamline files
    $streamlineSubDir = Join-Path $optiScalerSubDir "streamline"
    New-Item -ItemType Directory -Path $streamlineSubDir | Out-Null
    if (Test-Path "$DllVersionDir\streamline") {
        Get-ChildItem -Path "$DllVersionDir\streamline" | ForEach-Object {
            Copy-Item -Path $_.FullName -Destination $streamlineSubDir -Recurse -Force
        }
        Write-Host "  NVIDIA Streamline -> $streamlineSubDir" -ForegroundColor Gray
    }

    # Copy dlssg_sm86 folder if present
    if (Test-Path "$DllVersionDir\dlssg_sm86") {
        $destDlssgSm86 = Join-Path $optiScalerSubDir "dlssg_sm86"
        if (Test-Path $destDlssgSm86) { Remove-Item -Path $destDlssgSm86 -Recurse -Force }
        Copy-Item -Path "$DllVersionDir\dlssg_sm86" -Destination $optiScalerSubDir -Recurse -Force
        Write-Host "  dlssg_sm86 -> $destDlssgSm86" -ForegroundColor Gray
    }

    # RTX 20/30 DLSS SR / RR acceleration files (sdli1995 0.4.3+), when the release had them
    if (Test-Path "$DllVersionDir\dlssg_sm86_srrr") {
        $destSrRr = Join-Path $optiScalerSubDir "dlssg_sm86\dlssg_sm86"
        New-Item -ItemType Directory -Path $destSrRr -Force | Out-Null
        Copy-Item -Path "$DllVersionDir\dlssg_sm86_srrr\*" -Destination $destSrRr -Recurse -Force
        Write-Host "  dlssg_sm86 SR / RR add-on -> $destSrRr" -ForegroundColor Gray
    }

    # 3. Licenses folder
    $licensesSubDir = Join-Path $manualZipDir "Licenses"
    New-Item -ItemType Directory -Path $licensesSubDir | Out-Null
    if (Test-Path "Licenses") {
        Copy-Item -Path "Licenses\*" -Destination $licensesSubDir -Recurse -Force
    }
    $optiLicenses = @(
        "DirectX_LICENSE.txt",
        "RenoDX_ATTRIBUTION.txt",
        "FidelityFX_v2_LICENSE.md",
        "FidelityFX_LICENSE.md",
        "XeSS_LICENSE.txt",
        "REFramework_LICENSE.txt"
    )
    foreach ($lic in $optiLicenses) {
        if (Test-Path "$DllVersionDir\$lic") {
            Copy-Item -Path "$DllVersionDir\$lic" -Destination $licensesSubDir -Force
        }
    }
    if (Test-Path "$DllVersionDir\dlssg_sm86\THIRD_PARTY_NOTICES.txt") {
        Copy-Item -Path "$DllVersionDir\dlssg_sm86\THIRD_PARTY_NOTICES.txt" -Destination "$licensesSubDir\dlssg_sm86_THIRD_PARTY_NOTICES.txt" -Force
    }
    Write-Host "  Licenses -> $licensesSubDir" -ForegroundColor Gray

    # 4. REPatch (patched REFramework for Capcom titles XeFG issues)
    $repatchSubDir = Join-Path $manualZipDir "REPatch"
    New-Item -ItemType Directory -Path $repatchSubDir -Force | Out-Null
    if (Test-Path "REPatch") {
        Copy-Item -Path "REPatch\*" -Destination $repatchSubDir -Recurse -Force
        Write-Host "  REPatch -> $repatchSubDir" -ForegroundColor Gray
    }

    # 5. Linux install/upgrade/uninstall helper and install instructions
    Copy-Item -Path "install.sh" -Destination $manualZipDir -Force
    Copy-Item -Path "HOW-TO-INSTALL.txt" -Destination $manualZipDir -Force

    if (!(Test-Path "Output")) { New-Item -ItemType Directory -Path "Output" | Out-Null }
    $effectiveTag = if ($TagName -and $TagName.Trim() -ne "") { $TagName.Trim() } elseif ($OptiScalerVersion) { $OptiScalerVersion } else { "latest" }
    $zipOutputPath = "Output\dlss-unlocked-standalone-$effectiveTag.zip"
    $workspacePath = (Get-Location).Path
    $fullZipOutputPath = Join-Path $workspacePath $zipOutputPath
    if (Test-Path $fullZipOutputPath) { Remove-Item $fullZipOutputPath -Force }

    $7zCmd = Get-Command 7z -ErrorAction SilentlyContinue
    if ($7zCmd) {
        Push-Location $manualZipDir
        try {
            & 7z a -tzip "$fullZipOutputPath" *
        } finally {
            Pop-Location
        }
    } else {
        Compress-Archive -Path "$manualZipDir\*" -DestinationPath $fullZipOutputPath -Force
    }
    Write-Host "Standalone zip created at: $zipOutputPath" -ForegroundColor Green

    # Core package: only the main files (dxgi.dll + OptiScaler.ini), for users who
    # already have the companion modules installed and just want to update OptiScaler
    $coreZipDir = Join-Path $TempDir "core_package"
    if (Test-Path $coreZipDir) { Remove-Item -Path $coreZipDir -Recurse -Force }
    New-Item -ItemType Directory -Path $coreZipDir | Out-Null
    foreach ($coreFile in @("dxgi.dll", "OptiScaler.ini")) {
        $coreSource = Join-Path $manualZipDir $coreFile
        if (!(Test-Path $coreSource)) { throw "Core package: $coreFile missing from the standalone package" }
        Copy-Item -Path $coreSource -Destination $coreZipDir -Force
    }

    $coreZipOutputPath = "Output\dlss-unlocked-core-$effectiveTag.zip"
    $fullCoreZipOutputPath = Join-Path $workspacePath $coreZipOutputPath
    if (Test-Path $fullCoreZipOutputPath) { Remove-Item $fullCoreZipOutputPath -Force }

    if ($7zCmd) {
        Push-Location $coreZipDir
        try {
            & 7z a -tzip "$fullCoreZipOutputPath" *
        } finally {
            Pop-Location
        }
    } else {
        Compress-Archive -Path "$coreZipDir\*" -DestinationPath $fullCoreZipOutputPath -Force
    }
    Write-Host "Core zip created at: $coreZipOutputPath" -ForegroundColor Green
}

Write-Host ""
Write-Host "You can now compile the installer with Inno Setup using 'DLSS unlocked.iss'." -ForegroundColor Green
