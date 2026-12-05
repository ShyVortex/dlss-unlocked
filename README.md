# DLSS-Unlocked

[![Build Installer](https://github.com/ShyVortex/dlss-unlocked/actions/workflows/build-installer.yml/badge.svg)](https://github.com/ShyVortex/dlss-unlocked/actions/workflows/build-installer.yml)

Unlock **DLSS 3 Frame Generation (DLSS-G)**, **Multi-Frame Generation (MFG: 2X, 3X, 4X)**, **Intel Xe Frame Generation (XeFG)**, and **Neural Rendering (DLSS-NR)** features across NVIDIA GeForce RTX 20xx / 30xx / 40xx and Intel Arc GPUs in DirectX 12 games. Fully compatible with **Windows** and **Linux (Proton)** out of the box.

<p align="center">
  <img width="960" src="thumbnail.jpeg" alt="DLSS Unlocked Thumbnail">
</p>

---

> [!NOTE]
> ### Acknowledgments
> This project is only made possible thanks to the extraordinary dedication of talented open-source developers.
>
> Sincere gratitude and respect go to **[Artur Graniszewski](https://github.com/artur-graniszewski/DLSS-Enabler)** for creating the revolutionary **DLSS Enabler**, **[OptiScaler](https://github.com/optiscaler/OptiScaler)**, **[wilsjo2](https://github.com/wilsjo2/OptiScaler-DLSSNR-PreSR-Multipass)** for the pre-SR multipass enhancements, **[sdli1995](https://github.com/sdli1995/dlssg_for_sm86)** for the native Turing/Ampere MFG unlocker, **[SilyNoMeta](https://github.com/SilyNoMeta/dlssg_for_sm86)** for Dynamic MFG advancements, **[ItsAdeline](https://github.com/ItsAdeline/NVSmooth30)** for the Smooth Motion unlocker for RTX 30 series GPUs, and **[Dagherbou](https://github.com/Dagherbou/OptiScaler_DLSSNR)** for DLSS-NR forwarder research.
>
> If you enjoy this project, please consider visiting their repositories, starring their work, and supporting their donation channels directly!

---

## ⚠️ Requirements
- Game that natively supports DLSS Upscaling and DLSS Frame Generation
- For Multi-Frame Generation to be enabled in the game's graphics settings, it must natively support the feature

## ✨ Features

- **Multi-Frame Generation (MFG) & XeFG:** Out of the box, the DLSS MFG unlocker is on and picks itself from your GPU: the native `dlssg_sm86` unlocker on GeForce RTX 20 and 30 series (Turing & Ampere), the RTX 40 MFG unlock on RTX 40 series (Ada Lovelace). Everything is in the **DLSS Multi-Frame Generation (MFG)** section of the OptiScaler in-game overlay, or under `[DLSSG]` (`MfgUnlock`, `MfgUnlocker`) in `OptiScaler.ini`. Intel Xe Frame Generation (XeFG) is also supported via the bundled native XeMFG unlocker. DLSS Enabler headless is also bundled as an alternative companion option.
- **DLSS-G Frame Generation Bridge:** Seamlessly translates NVIDIA Streamline DLSS-G calls to native DLSS Frame Generation, Xe Frame Generation, or AMD FidelityFX FSR 3.1 Frame Generation via OptiScaler.
- **Neural Rendering (DLSS-NR & Pre-SR Multipass):** Full support for my OptiScaler-NR-PreSR-MFG backend (based on wilsjo2), preserving native SM75/SM86 MFG unlocking, pre-SR multipass neural rendering, improved DLSS 5 compatibility, and forwarder.
- **Linux / Proton Support:** Clean modular layout without recursive driver deadlocks.
- **Release Formats:** All-in-one automated Setup installer (`.exe`), clean standalone manual archive (`.zip`), and a core archive (`dlss-unlocked-core-*.zip`) with only `dxgi.dll` and `OptiScaler.ini` for quick updates.

---

## 📦 Download & Installation

Get the latest release from the **[Releases](../../releases)** page.

### Option A: Automated Installer (`.exe`) — Recommended for Windows
1. Download `dlss-unlocked-setup-*.exe`.
2. Run the installer and browse to your game's executable directory (e.g. `C:\Games\YourGame\bin\x64`).
3. Complete the installation wizard.

### Option B: Standalone Package (`.zip`) — Recommended for Linux / Manual Installs
1. Download `dlss-unlocked-standalone-*.zip`. Step-by-step instructions for Windows and Linux, plus guidance on choosing the DLL name (`dxgi.dll`, `version.dll`, `winmm.dll`), are in `HOW-TO-INSTALL.txt` inside the archive.
2. **(Linux)** Extract the zip anywhere and run the bundled script with the folder containing the game `.exe`:
   ```bash
   bash install.sh install /path/to/game/bin/x64      # first install
   bash install.sh upgrade /path/to/game/bin/x64      # after downloading a newer zip (keeps your OptiScaler.ini)
   bash install.sh uninstall /path/to/game/bin/x64    # removes everything and restores backed-up files
   ```
   Options: `--proxy dxgi|version|winmm|dbghelp|d3d12|wininet|winhttp` (default `dxgi`), `--repatch` (installs the patched REFramework as `dinput8.dll`), `--sr-rr` (also installs the RTX 20/30 DLSS SR / RR acceleration files, ~186 MB, untested on Linux), `--reset-config` (overwrite `OptiScaler.ini`). The script prints the matching Steam launch options when done.

   **Manual alternative (any OS):** extract the contents directly into your game's executable folder alongside the main game `.exe`:
   - **Root folder:** `dxgi.dll` *(rename to `version.dll` if using ReShade)*, `OptiScaler.ini`, `nvngx.dll_dlssnr.dll`, `nvngx_dlssnr.dll` (patched DLSS-NR)
   - **`OptiScaler/` folder:** Companion modules (`dlss-enabler-headless.dll`, `nvsmooth30.dll`, `dlssg_to_fsr3_amd_is_better.dll`, `nvngx.ini`, FidelityFX, XeSS, registry bypasses)
   - **`OptiScaler/dlssg_sm86/` folder:** Native Turing/Ampere MFG unlocker (`dlssg_sm86.dll`, `dlssg_sm86.ini`, `THIRD_PARTY_NOTICES.txt`, and modular runtime)
   - **`OptiScaler/dlssg_sm86/dlssg_sm86/sr/` and `rr/` folders:** RTX 20/30 DLSS Super Resolution / Ray Reconstruction acceleration files (~186 MB, NVIDIA DLSS snippets + INT8 kernels). They do nothing until you pick a mode under **DLSS SR / RR Acceleration** in the overlay; leave them out on other GPUs. In the Windows installer they are the optional *RTX 20/30 DLSS SR / RR acceleration* component.
   - **`OptiScaler/streamline/` folder:** NVIDIA Streamline 2.14.16 runtime files
   - **`REPatch/` folder:** Patched REFramework (`dinput8.dll`) designed to address XeFG issues and stutters in Capcom / RE Engine titles
   - **`Licenses/` folder:** Official licenses for NVIDIA Streamline, AMD FidelityFX, Intel XeSS, REFramework (MIT), third-party libraries, and legal disclaimers
3. **(Linux / Proton)** Launch the game with the following launch options (required for native DLSS MFG via `dlssg_sm86` in addition to the DLL override):
   ```bash
   WINEDLLOVERRIDES="dxgi=n,b" PROTON_ENABLE_NVAPI=1 PROTON_NVIDIA_NVCUDA=1 %command%
   ```

### Option C: Core Package (`.zip`) — Main Files Only
1. Download `dlss-unlocked-core-*.zip`. It contains only the main DLL (`dxgi.dll`) and the configuration file (`OptiScaler.ini`).
2. Extract and replace those files into your game's executable folder alongside the main game `.exe`.
> [!WARNING]
> From time to time, other files are changed as well, like Streamline DLLs, Neural Rendering components, MFG Unlockers etc.  
> In that case, updating via Option A or B is more optimal and recommended as you can avoid running into issues.
---

## 🎮 Supported GPUs

- **NVIDIA GeForce RTX 20xx / 30xx (Turing & Ampere):** Enabled out of the box with the bundled `dlssg_sm86` native MFG unlocker. Optional: faster DLSS Super Resolution / Ray Reconstruction through the unlocker's INT8 kernels (the SR / RR acceleration files above).
- **NVIDIA GeForce RTX 40xx (Ada Lovelace):** Enabled out of the box with the RTX 40 MFG unlock (up to 6X); the multiplier ceiling and FG preset are in the DLSS Multi-Frame Generation (MFG) overlay section.
- **AMD Radeon RX / Intel ARC (any gen):** Supported via the Intel XeMFG Unlocker (up to 6X) and DLSS Enabler headless (also up to 6x); multiplier ceiling can be controlled by the user.

---

## 🚀 Automated CI Builds

This repository automatically tracks and synchronizes with upstream [OptiScaler-NR-PreSR-MFG](https://github.com/ShyVortex/OptiScaler-NR-PreSR-MFG):
1. Checks for new releases every 3 hours.
2. Packages the latest upscaler binaries, neural rendering forwarders, and companion libraries.
3. Automatically builds and publishes the `.exe` installer, the `.zip` standalone manual package and the `.zip` core package (`dxgi.dll` + `OptiScaler.ini`) on new releases.

---

## 🛠️ Building Locally

To build the standalone package or installer locally:

```powershell
# 1. Download latest OptiScaler-NR-PreSR-MFG and package standalone zip
.\build-optiscaler.ps1 -DownloadLatest -CreateStandaloneZip

# 2. Compile Inno Setup installer (requires Inno Setup 6.2+)
# Open "DLSS unlocked.iss" in Inno Setup Compiler and click Build
```

---

## Known Issues & Troubleshooting

### Resident Evil Requiem & Capcom RE Engine Games
Capcom's RE Engine enforces strict memory and swapchain integrity checks:
- **Crash on Boot (`re9.exe!0x140000000...`):**
  - Use `dxgi.dll` as the proxy name and install **[REFramework](https://github.com/praydog/REFramework)** (`dinput8.dll`) into the game root directory alongside `dxgi.dll`. REFramework safely hooks into the engine early and bypasses Capcom's VTable integrity checks.
- **Intel Xe Frame Generation (XeFG) Issues & Stutters:**
  - Install the patched REFramework build (`dinput8.dll`) by selecting the "Patch REFramework (fixes XeFG issues)" option in the installer or copying `dinput8.dll` from the `REPatch` folder in the standalone ZIP archive into your game root directory alongside `dxgi.dll`.

## 📜 Credits

- **[OptiScaler-NR-PreSR-MFG](https://github.com/ShyVortex/OptiScaler-NR-PreSR-MFG)** by ShyVortex (preserving SM75/SM86 MFG unlocker, based on wilsjo2)
- **[OptiScaler-DLSSNR-PreSR-Multipass](https://github.com/wilsjo2/OptiScaler-DLSSNR-PreSR-Multipass)** by wilsjo2
- **[dlssg_for_sm86](https://github.com/sdli1995/dlssg_for_sm86)** by sdli1995
- **[dlssg_for_sm86 (Dynamic MFG)](https://github.com/SilyNoMeta/dlssg_for_sm86)** by SilyNoMeta
- **[NVSmooth30](https://github.com/ItsAdeline/NVSmooth30)** by ItsAdeline — Smooth Motion unlocker for RTX 30 series GPUs (SM86)
- **[DLSS Enabler](https://github.com/artur-graniszewski/DLSS-Enabler)** by Artur Graniszewski
- **[OptiScaler_DLSSNR](https://github.com/Dagherbou/OptiScaler_DLSSNR)** by Dagherbou
- **[OptiScaler](https://github.com/optiscaler/OptiScaler)**
- **[DLSSG to FSR3](https://github.com/Nukem9/dlssg-to-fsr3)** by Nukem9
- **[DLSSSpoofer](https://github.com/nitrog0d/DLSSSpoofer)** by NitroG0d
- **[nvapi-dummy](https://github.com/FakeMichau/nvapi-dummy)** by FakeMichau
- **[d3d12-proxy](https://github.com/cdozdil/d3d12-proxy)** by Nitec
- **[REFramework (XeFG fork)](https://github.com/onehoon/REFramework)** by onehoon (forked from praydog's REFramework)

## ⚖️ Legal Disclaimer

- **Trademarks:** **NVIDIA**, **GeForce**, **RTX**, **DLSS**, **Streamline**, and related marks are trademarks or registered trademarks of **NVIDIA Corporation**. All other trademarks, brand names, and technologies (including **AMD FidelityFX**, **Intel XeSS**, etc.) are the property of their respective owners.
- **Non-Affiliation:** This project is an independent, open-source community modification and interoperability tool. The author and contributors are not affiliated with, authorized, sponsored, or endorsed by NVIDIA Corporation, AMD, Intel, or any game developers or publishers.
- **Third-Party Binaries:** Proprietary binaries (including NVIDIA Streamline runtime components) are not hosted or distributed directly within this Git repository. Automated CI release workflows bundle publicly accessible runtime files solely for interoperability and convenience to provide users with a seamless, out-of-the-box modding experience.
- **Intended Use:** This software is intended solely for single-player games to enhance hardware performance and feature accessibility. **Do not use in multiplayer games or titles protected by anti-cheat systems.**
- **Disclaimer of Warranty:** This project is provided "as is", without warranty of any kind, express or implied. Use at your own risk.

For the full legal statement, license disclosures, and terms, please review [DISCLAIMER](Licenses/DISCLAIMER.txt).
