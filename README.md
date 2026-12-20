<div align="center">

<img src="assets/fable.png" alt="Fable: Return to Albion iOS Icon" width="128" height="128" />

# Fable: Return to Albion — iOS & iPadOS Port

**A modern, native iOS & iPadOS ARM64 port of Fable: Return to Albion (`V.0.5.0` — Early Testing Build)**

[![Discord](https://img.shields.io/discord/1375490057905111151?color=7289da&label=Upstream%20Discord&logo=discord&logoColor=white)](https://discord.gg/8UFM6p7UdR)
[![Platform](https://img.shields.io/badge/Platform-iOS%20%7C%20iPadOS%20ARM64-blue.svg)](#device-requirements)
[![Release](https://img.shields.io/badge/Release-V.0.5.0%20Testing-orange.svg)](https://github.com/Wahadinho/Fable-Return-to-Albion-iOS/releases)
[![Engine](https://img.shields.io/badge/Engine-Godot%204.7.1%20.NET-478cbf?logo=godotengine&logoColor=white)](https://godotengine.org)
[![Graphics](https://img.shields.io/badge/Graphics-Metal%20%2B%20ASTC%204x4-lightgrey?logo=apple&logoColor=white)](PORT_FIXES.md)
[![C++](https://img.shields.io/badge/C%2B%2B-23-00599C?logo=cplusplus&logoColor=white)](BUILD.md)
[![.NET](https://img.shields.io/badge/.NET-8.0%20NativeAOT-512BD4?logo=dotnet&logoColor=white)](BUILD.md)
[![Rust](https://img.shields.io/badge/RexNet-Rust%201.88%2B-dea584?logo=rust&logoColor=white)](BUILD.md)
[![Recompiler](https://img.shields.io/badge/Recompiler-ReXGlue%20SDK-ff69b4)](https://github.com/rexglue/rexglue-sdk)
[![Status](https://img.shields.io/badge/Tested-Fable%20II%20Only%20(60%20FPS)-brightgreen.svg)](#multi-title-support--testing-scope)
[![License](https://img.shields.io/badge/License-GPL--2.0%20%2F%20MIT-green.svg)](LICENSE)
[![Ko-fi](https://img.shields.io/badge/Ko--fi-Support%20Wahadinho-FF5E5B?logo=ko-fi&logoColor=white)](https://www.ko-fi.com/wahadinho)

<p align="center">
  <a href="#about-the-project">About</a> •
  <a href="#key-features">Key Features</a> •
  <a href="#ios--ipados-specific-features">iOS Features</a> •
  <a href="#multi-title-support--testing-scope">Supported Titles</a> •
  <a href="#device-requirements">Requirements</a> •
  <a href="#quick-start-players">Quick Start</a> •
  <a href="#building-from-source-macos">Build From Source</a> •
  <a href="#credits--massive-thank-you">Credits</a>
</p>

</div>

---

## About the Project

This repository is the standalone **iOS & iPadOS ARM64** port kit (source patches, automated build & packaging scripts, custom assets, and engineering documentation) for **[Fable: Return to Albion](https://github.com/Fable2Recomp/Fable-Return-to-Albion)** — an ambitious, native source-level remake and static recompilation project bringing Lionhead Studios' beloved Albion chronicles (**Fable II** and **Fable III**) to modern hardware.

This is **not an emulator** and requires **zero JIT**. The original Xbox 360 PowerPC game code is decompiled and statically recompiled ahead-of-time into native Apple Silicon ARM64 machine instructions via the [ReXGlue](https://github.com/rexglue/rexglue-sdk) recompiler SDK. The underlying simulation—quests, character progression, AI behaviour trees, physics, and world state—executes natively at hardware speed with cycle-accurate logic.

Everything surrounding the simulation is rebuilt inside **Godot 4.7.1 (.NET)**:
- High-fidelity scene-referred HDR rendering pipeline with custom shaders.
- Decoupled framerate supporting smooth 60 FPS+ gameplay.
- Modernized user interface, menus, accessibility settings, and touch/gamepad support.
- Low-latency local and online co-op powered by the Rust-based **RexNet** netplay engine.
- A fully integrated modding architecture (`.f2mod`, `.gdb.tu`, `.babel.csv`).

```mermaid
flowchart LR
    subgraph Input ["Player's Pre-Compiled Payload"]
        Assets["Fable II Game Assets (ISO + TU)"]
        GenLib["librefii_generated.dylib (ARM64)"]
    end

    subgraph Runtime ["iOS / iPadOS Native Runtime (Zero JIT)"]
        AOT[".NET 8 NativeAOT (refii-launcher)"]
        Core["ReXGlue C++23 & RexNet (Rust)"]
        Godot["Godot 4.7.1 .NET (iOS ARM64)"]
    end

    subgraph Optimizations ["Apple Silicon & Jetsam Layer"]
        ASTC["ASTC 4x4 + EAC Compression"]
        LRU["256 MB LRU + Flash Disk Offload"]
        Audio["CoreAudio GDExtension Bridge"]
    end

    subgraph Output ["iOS / iPadOS Experience"]
        Metal["Metal Renderer + iOS Game Mode (60 FPS)"]
        Glass["iOS Liquid Glass UI & Bluetooth Controllers"]
    end

    Assets --> AOT
    GenLib --> Core
    AOT <--> Core
    Core <--> Godot
    Godot --> ASTC
    ASTC --> LRU
    Core --> Audio
    LRU --> Metal
    Audio --> Glass
    Metal --> Glass
```

> [!IMPORTANT]
> **Legal Disclaimer & Asset Boundary**:
> **This repository and its `.ipa` releases contain and distribute zero game assets or proprietary code.** Players must provide their own legitimately acquired copies of Fable II (and its corresponding Title Update) and pre-compiled game payload.

> [!WARNING]
> **Early Testing Build (`V.0.5.0`) — Fable II Only For Now**:
> Currently **only Fable II has been tested and verified on iOS & iPadOS** (tested on iPad with Apple A16 Bionic at locked **60 FPS**). Fable III is present in the upstream multi-title codebase, but has **not** been tested on iOS or iPadOS yet. Expect ongoing refinements as this port continues tracking upstream development.

---

## Key Features

### Core Upstream Engine Features (`Fable: Return to Albion`)
- ⚡ **Native Hardware Performance**: Decoupled framerates, zero emulation overhead, and crisp high-DPI native resolution rendering without blur or temporal artifacts.
- 🎨 **Modernized Lighting & Visuals**: Scene-referred HDR rendering, physically based materials (PBR), dynamic daytime/weather lighting sets, volumetric fog, dynamic sky, and advanced water simulation.
- 🗡️ **Complete Fable II Experience**: Full game simulation, **Photo Mode**, **Murgo's Mirror**, **Pub Games**, local 2-player co-op, and **RexNet** online multiplayer *(Fable III multi-title architecture is also present upstream, currently untested on iOS)*.
- 🎮 **Co-op Multiplayer**:
  - **Local Co-op**: Simultaneous two-controller split/shared-screen gameplay.
  - **Online Co-op**: Peer-to-peer online sessions orchestrated by the custom Rust **RexNet** networking library.
- 🛠️ **Next-Gen Modding SDK**:
  - Native `.f2mod` packaging format with automatic conflict detection and archetype inheritance.
  - GDB Title Update patch compositors (`.gdb.tu`) and Babel localization overlays (`.babel.csv`).
  - Runtime hot-reloading for code hooks, assets, and shaders.

### iOS & iPadOS Specific Features
- 🔒 **Zero-JIT W^X Compliance**: Statically recompiled ARM64 game payload (`librefii_generated.dylib`), `.NET 8 NativeAOT` launcher (`refii-launcher.framework`), and pure C++ Lua interpreter mode — runs on stock iOS/iPadOS without jailbreak or JIT enablers.
- 🍎 **Apple Metal + iOS Game Mode**: Native Metal (`Forward Mobile`) renderer with `GCSupportsGameMode = true` for prioritized GPU/CPU scheduling and reduced Bluetooth controller latency.
- 🧠 **Hardware ASTC 4x4 & Jetsam Memory Offload**: Explicit Apple GPU **ASTC 4x4** color transcoding + **EAC RG11** normal maps with top-mip reduction and a **256 MB LRU texture cache** backed by flash disk storage (`runtime/cache`), keeping total app RAM stable around **2.34–2.50 GB** in dense hubs like Bowerstone Slums.
- 🔊 **Native CoreAudio Spatial Sound**: `librefii_hostbridge.dylib` loaded as an `ios.arm64` Godot `GDExtension` (`RefiiGuestAudioEffect`), routing the guest's 48 kHz mixer directly to iOS audio output.
- ✨ **iOS Liquid Glass Touch Controls & Enhanced Editor**: Custom smoked-glass buttons and pills with warm Fable II gold accents, crisp Fable II typography on `A / B / X / Y`, automatic iPad/iPhone aspect scaling, movable & resizable **D-Pad**, resizable floating **Left Analog Stick**, and full Xbox, DualSense, and MFi Bluetooth controller support.

---

## Multi-Title Support & Testing Scope

| Title | Supported Version / Media ID | Title Update Requirement | Upstream Status | iOS / iPadOS Status |
| :--- | :--- | :--- | :--- | :--- |
| **Fable II (GOTY / Standard)** | `716F0A0D` (USA / Europe)<br>`05FBECEA` (Russia)<br>`1358B1A4` (France)<br>`772E8EE8` (Spain)<br>`51F48E54` (Italy)<br>`1D1F480C` (Germany, untested) | `TU_16L61VH_0000038000000.000000000008Q`<br>`TU_16L61VH_0000044000000.0000000000091`<br>`TU_16L61VH_000003C000000.000000000008R` (untested)<br>`TU_16L61VH_000003K000000.000000000008T`<br>`TU_16L61VH_000003O000000.000000000008U`<br>`TU_16L61VH_000003G000000.000000000008S` (untested)<br>*(or standalone `default.xexp`)* | **Fully Playable** | **Tested & Playable (60 FPS)** |
| **Fable III** | `4D5308D6` / `0299632C` | Title Update 1 / 2 | In Active Development | **Untested on iOS** |

---

## Device Requirements

| Component | Requirement |
| :--- | :--- |
| **Operating System** | iOS 16.0+ or iPadOS 16.0+ (with iOS Game Mode support) |
| **Chipset** | Apple A14 Bionic / M1 or newer recommended *(tested on Apple A16 Bionic at locked 60 FPS)* |
| **Memory (RAM)** | 4 GB minimum; **6 GB+ recommended** for dense areas |
| **Free Storage** | At least **12–15 GB** free space (extracted Fable II files, ASTC flash cache, and iOS virtual memory) |

---

## Documentation & Repository Contents

| File / Folder | Description |
| :--- | :--- |
| [`BUILD.md`](BUILD.md) | Step-by-step macOS build guide (`cmake` + `.NET 8 NativeAOT` + `Godot 4.7.1` → `Fable_Return_To_Albion_V.0.5.0.ipa`) |
| [`PORT_FIXES.md`](PORT_FIXES.md) | Complete engineering log of all iOS/iPadOS fixes (Zero-JIT, Metal ASTC 4x4, 256 MB LRU offload, CoreAudio, Liquid Glass UI) |
| [`TROUBLESHOOTING.md`](TROUBLESHOOTING.md) | Solutions for Jetsam memory limits, iOS Game Mode, sideloading, audio bridge, and Xcode signing messages |
| [`UPSTREAM_SYNC.md`](UPSTREAM_SYNC.md) | Workflow for tracking and merging updates from `Fable2Recomp/Fable-Return-to-Albion` |
| [`LICENSE`](LICENSE) | Licensing terms (GPL-2.0 / MIT) |
| `scripts/setup-and-build.sh` | One-command script that clones upstream, applies all iOS patches, and builds the `.ipa` |
| `scripts/build-ios-ipa.sh` | Packaging script for rebuilding `Fable_Return_To_Albion_V.0.5.0.ipa` inside an existing workspace |
| `patches/` | Reproducible `git diff` patches for the main repository and `rexglue-net` |
| `assets/fable.png` | Custom iOS / iPadOS app icon (`1024x1024`) |

---

## Quick Start (Players)

1. Download `Fable_Return_To_Albion_V.0.5.0.ipa` from [Releases](https://github.com/Wahadinho/Fable-Return-to-Albion-iOS/releases) (or build it locally via `./scripts/setup-and-build.sh`).
2. Sign and sideload the `.ipa` onto your iPhone or iPad using **AltStore**, **SideStore**, **Sideloadly**, **Feather**, **TrollStore**, or **Xcode**.
3. Launch **Fable: Return to Albion** once so it creates its sandbox container, then close it.
4. Copy your extracted **Fable II** files (with Title Update applied) into `On My iPad / On My iPhone → Fable: Return to Albion` via the **Files** app or Finder File Sharing:
   - `Fable2/game/...` (extracted game assets)
   - `Fable2/generated/librefii_generated.dylib` (pre-compiled ARM64 game code payload)
5. Launch **Fable: Return to Albion**, select **Fable II**, and play using the **iOS Liquid Glass** touch controls or a paired Bluetooth controller.

---

## Building From Source (macOS)

On an Apple Silicon Mac with Xcode (iOS SDK), CMake, Ninja, `.NET 8` (`ios` workload), Rust `1.88+`, and Godot 4.7.1 (.NET) installed:

```bash
git clone https://github.com/Wahadinho/Fable-Return-to-Albion-iOS.git
cd Fable-Return-to-Albion-iOS
./scripts/setup-and-build.sh
```

The script automatically clones upstream `Fable2Recomp/Fable-Return-to-Albion`, applies `patches/ios-main-repo.patch` and `patches/ios-rexglue-net.patch`, copies `assets/fable.png`, compiles all native ARM64 libraries, and outputs `Fable_Return_To_Albion_V.0.5.0.ipa`.

For manual steps and prerequisites, see [`BUILD.md`](BUILD.md). For keeping up with upstream development, see [`UPSTREAM_SYNC.md`](UPSTREAM_SYNC.md).

---

## Credits & Massive Thank You

> [!TIP]
> **This iOS & iPadOS port would not exist without the extraordinary work of the original [Fable: Return to Albion (`Fable2Recomp`)](https://github.com/Fable2Recomp/Fable-Return-to-Albion) team!**

A **huge, heartfelt thank you** goes out to every single developer and contributor behind **Fable: Return to Albion**, **ReXGlue**, and **RexNet (Rust)**.

What they achieved is nothing short of remarkable — reverse-engineering the original Xbox 360 PowerPC binaries, building a native static recompilation pipeline, writing the Rust-based **RexNet** networking engine, and recreating Albion's rendering, lighting, audio, physics, modding SDK, and UI from scratch in **Godot 4.7.1 (.NET)**. All the heavy lifting, architecture, and vision belong to them. This repository simply brings their phenomenal work to iPhone and iPad.

Please go star, follow, and support the original upstream projects:

- **Original Upstream Repository**: [https://github.com/Fable2Recomp/Fable-Return-to-Albion](https://github.com/Fable2Recomp/Fable-Return-to-Albion)
- **ReXGlue Recompiler SDK**: [https://github.com/rexglue/rexglue-sdk](https://github.com/rexglue/rexglue-sdk)

---

## Support the iOS Port

If you enjoy playing **Fable: Return to Albion** on iPhone or iPad and want to support ongoing updates, testing, and future iOS ports:

[![Support Wahadinho on Ko-fi](https://img.shields.io/badge/Support%20Wahadinho%20on-Ko--fi-FF5E5B?style=for-the-badge&logo=ko-fi&logoColor=white)](https://www.ko-fi.com/wahadinho)
