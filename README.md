<div align="center">

<img src="assets/fable.png" alt="Fable: Return to Albion iOS Icon" width="128" height="128" />

# Fable: Return to Albion — iOS & iPadOS Port

**A native iOS & iPadOS ARM64 port of Fable: Return to Albion (`V.0.5.0`)**

[![Platform](https://img.shields.io/badge/Platform-iOS%20%7C%20iPadOS%20ARM64-blue.svg)](#device-requirements)
[![Release](https://img.shields.io/badge/Release-V.0.5.0-orange.svg)](https://github.com/Wahadinho/Fable-Return-to-Albion-iOS/releases)
[![Engine](https://img.shields.io/badge/Engine-Godot%204.7.1%20.NET-478cbf?logo=godotengine&logoColor=white)](https://godotengine.org)
[![Graphics](https://img.shields.io/badge/Graphics-Metal%20%2B%20ASTC%204x4-lightgrey?logo=apple&logoColor=white)](PORT_FIXES.md)
[![Recompiler](https://img.shields.io/badge/Recompiler-ReXGlue%20SDK-ff69b4)](https://github.com/rexglue/rexglue-sdk)
[![Status](https://img.shields.io/badge/Tested-Fable%20II%20(60%20FPS)-brightgreen.svg)](#about-the-ios-port)
[![License](https://img.shields.io/badge/License-GPL--2.0%20%2F%20MIT-green.svg)](LICENSE)
[![Ko-fi](https://img.shields.io/badge/Ko--fi-Support%20Wahadinho-FF5E5B?logo=ko-fi&logoColor=white)](https://www.ko-fi.com/wahadinho)

<p align="center">
  <a href="#about-the-ios-port">About</a> •
  <a href="#key-features">Key Features</a> •
  <a href="#architecture-overview">Architecture</a> •
  <a href="#device-requirements">Requirements</a> •
  <a href="#quick-start-players">Quick Start</a> •
  <a href="#building-from-source-macos">Build From Source</a> •
  <a href="#credits--acknowledgments">Credits</a> •
  <a href="#support-the-ios-port">Support</a>
</p>

</div>

---

## About the iOS Port

This repository contains the standalone **iOS & iPadOS ARM64** port kit (source patches, automated build/packaging scripts, custom assets, and engineering documentation) for **[Fable: Return to Albion](https://github.com/Fable2Recomp/Fable-Return-to-Albion)** — a native static recompilation and Godot 4.7.1 (.NET) remake of Lionhead Studios' **Fable II** and **Fable III**.

This is **not an emulator** and requires **zero JIT**. The Xbox 360 PowerPC game code is statically recompiled ahead-of-time into native Apple Silicon ARM64 machine code via [ReXGlue](https://github.com/rexglue/rexglue-sdk), paired with a **.NET 8 NativeAOT** engine and native **Metal** rendering.

> [!IMPORTANT]
> **Legal Disclaimer & Asset Boundary**:
> **This repository and its `.ipa` releases contain and distribute zero game assets or proprietary code.** Players must provide their own legitimately acquired copy of Fable II (with Title Update applied) and pre-compiled game payload.

> [!NOTE]
> **Testing Scope (`V.0.5.0` — Early Testing Build)**:
> **Only Fable II has been tested on iOS & iPadOS so far** (tested on iPad with Apple A16 Bionic at locked **60 FPS**). Fable III is present in the upstream multi-title codebase, but has **not** been tested yet on iOS or iPadOS.

---

## Architecture Overview

```mermaid
flowchart LR
    subgraph Input ["Player's Pre-Compiled Payload"]
        Assets["Fable II Game Assets"]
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

---

## Key Features

- ⚡ **Zero-JIT Native ARM64 Execution**: Ahead-of-time static recompilation (`librefii_generated.dylib`), `.NET 8 NativeAOT` launcher (`refii-launcher.framework`), and pure C++ Lua interpreter mode for full iOS W^X compliance.
- 🎨 **Metal Rendering & iOS Game Mode**: Native Apple Metal (`Forward Mobile`) pipeline with `GCSupportsGameMode = true` for prioritized GPU/CPU scheduling and low-latency Bluetooth input.
- 🧠 **Apple GPU Texture Compression & Jetsam Stability**: Hardware **ASTC 4x4** + **EAC RG11** transcoding with top-mip reduction and a **256 MB LRU texture budget** backed by flash disk caching (`runtime/cache`), keeping total app memory around **2.34–2.50 GB** in dense hubs like Bowerstone Slums.
- 🔊 **Native Spatial Audio**: `librefii_hostbridge.dylib` integrated as an `ios.arm64` Godot `GDExtension` (`RefiiGuestAudioEffect`), routing the guest's 48 kHz mixer directly to CoreAudio.
- ✨ **iOS Liquid Glass Touch Controls & Layout Editor**: Custom smoked-glass controls with warm Fable II gold accents, crisp Fable II typography on `A / B / X / Y`, automatic iPad/iPhone aspect scaling, customizable **D-Pad** positioning/resizing, and resizable floating **Left Analog Stick** — alongside full Xbox, DualSense, and MFi Bluetooth controller support.
- 🔄 **Upstream-Friendly Patch Architecture**: Kept clean and modular so new upstream commits from `Fable2Recomp/Fable-Return-to-Albion` can be tracked and merged smoothly.

---

## Documentation & Repository Contents

| File / Folder | Description |
| :--- | :--- |
| [`BUILD.md`](BUILD.md) | Complete macOS build guide (`cmake` + `.NET 8 NativeAOT` + `Godot 4.7.1` → `Fable_Return_To_Albion_V.0.5.0.ipa`) |
| [`PORT_FIXES.md`](PORT_FIXES.md) | Detailed engineering log of every iOS/iPadOS fix (Zero-JIT, Metal ASTC 4x4, 256 MB LRU offload, CoreAudio, Liquid Glass UI) |
| [`TROUBLESHOOTING.md`](TROUBLESHOOTING.md) | Solutions for Jetsam RAM limits, iOS Game Mode, sideloading, audio bridge, and Xcode signing messages |
| [`UPSTREAM_SYNC.md`](UPSTREAM_SYNC.md) | Workflow for tracking and merging updates from `Fable2Recomp/Fable-Return-to-Albion` |
| [`LICENSE`](LICENSE) | Licensing terms (GPL-2.0 / MIT) |
| `scripts/setup-and-build.sh` | One-command script that clones upstream, applies all iOS patches, and builds the `.ipa` |
| `scripts/build-ios-ipa.sh` | Packaging script for rebuilding `Fable_Return_To_Albion_V.0.5.0.ipa` inside an existing workspace |
| `patches/` | Reproducible `git diff` patches for the main repository and `rexglue-net` |
| `assets/fable.png` | Custom iOS / iPadOS app icon (`1024x1024`) |

---

## Device Requirements

| Component | Requirement |
| :--- | :--- |
| **Operating System** | iOS 16.0+ or iPadOS 16.0+ (iOS Game Mode supported) |
| **Chipset** | Apple A14 Bionic / M1 or newer recommended (tested on Apple A16 Bionic at 60 FPS) |
| **Memory (RAM)** | 4 GB minimum; **6 GB+ recommended** for dense areas |
| **Free Storage** | At least **12–15 GB** free space (extracted Fable II files, ASTC flash cache, and iOS virtual memory) |

---

## Quick Start (Players)

1. Download `Fable_Return_To_Albion_V.0.5.0.ipa` from [Releases](https://github.com/Wahadinho/Fable-Return-to-Albion-iOS/releases) (or build it locally via `./scripts/setup-and-build.sh`).
2. Sign and sideload the `.ipa` onto your iPhone or iPad using **AltStore**, **SideStore**, **Sideloadly**, **Feather**, **TrollStore**, or **Xcode**.
3. Launch **Fable: Return to Albion** once so it creates its sandbox container, then close it.
4. Copy your extracted **Fable II** files (with Title Update applied) into `On My iPad / On My iPhone → Fable: Return to Albion` via the **Files** app or Finder File Sharing:
   - `Fable2/game/...` (extracted game assets)
   - `Fable2/generated/librefii_generated.dylib` (pre-compiled ARM64 game code payload)
5. Launch **Fable: Return to Albion**, select **Fable II**, and play with the **iOS Liquid Glass** touch controls or a paired Bluetooth controller.

---

## Building From Source (macOS)

On an Apple Silicon Mac with Xcode (iOS SDK), CMake, Ninja, `.NET 8` (`ios` workload), Rust, and Godot 4.7.1 (.NET) installed:

```bash
git clone https://github.com/Wahadinho/Fable-Return-to-Albion-iOS.git
cd Fable-Return-to-Albion-iOS
./scripts/setup-and-build.sh
```

The script automatically clones upstream `Fable2Recomp/Fable-Return-to-Albion`, applies `patches/ios-main-repo.patch` and `patches/ios-rexglue-net.patch`, copies `assets/fable.png`, compiles all native ARM64 libraries, and outputs `Fable_Return_To_Albion_V.0.5.0.ipa`.

For manual steps and prerequisites, see [`BUILD.md`](BUILD.md). For keeping up with upstream releases, see [`UPSTREAM_SYNC.md`](UPSTREAM_SYNC.md).

---

## Credits & Massive Thank You

> [!TIP]
> **This iOS & iPadOS port would not exist without the extraordinary work of the original [Fable: Return to Albion (`Fable2Recomp`)](https://github.com/Fable2Recomp/Fable-Return-to-Albion) team!**

A **huge, heartfelt thank you** goes out to every single developer and contributor behind **Fable: Return to Albion**, **ReXGlue**, and **RexNet (Rust)**.

What they achieved is nothing short of remarkable — reverse-engineering the original Xbox 360 PowerPC binaries, building a native static recompilation pipeline, writing the Rust-based **RexNet** networking engine, and recreating Albion's rendering, lighting, audio, physics, and UI from scratch in **Godot 4.7.1 (.NET)**. All the heavy lifting, architecture, and vision belong to them. This repository simply brings their phenomenal work to iPhone and iPad.

Please go star, follow, and support the original upstream projects:

- **Original Upstream Repository**: [https://github.com/Fable2Recomp/Fable-Return-to-Albion](https://github.com/Fable2Recomp/Fable-Return-to-Albion)
- **ReXGlue Recompiler SDK**: [https://github.com/rexglue/rexglue-sdk](https://github.com/rexglue/rexglue-sdk)

---

## Support the iOS Port

If you enjoy playing **Fable: Return to Albion** on iPhone or iPad and want to support ongoing updates, testing, and future iOS ports:

[![Support Wahadinho on Ko-fi](https://img.shields.io/badge/Support%20Wahadinho%20on-Ko--fi-FF5E5B?style=for-the-badge&logo=ko-fi&logoColor=white)](https://www.ko-fi.com/wahadinho)
