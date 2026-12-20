<div align="center">

<img src="assets/fable.png" alt="Fable: Return to Albion iOS Icon" width="128" height="128" />

# Fable: Return to Albion — iOS & iPadOS Port

**Native iOS & iPadOS ARM64 port of Fable: Return to Albion (`V.0.5.0`)**

[![Platform](https://shields.io)](#device-requirements)
[![Release](https://shields.io)](BUILD.md)
[![Engine](https://shields.io)](https://godotengine.org)
[![Graphics](https://shields.io)](PORT_FIXES.md)
[![Status](https://shields.io)](#testing-scope)
[![Ko-fi](https://shields.io)](https://www.ko-fi.com/wahadinho)

<p align="center">
  <a href="#architecture-overview">Architecture</a> •
  <a href="#documentation--files">Documentation</a> •
  <a href="#quick-start">Quick Start</a> •
  <a href="BUILD.md">Build From Source</a> •
  <a href="PORT_FIXES.md">iOS Fixes</a> •
  <a href="TROUBLESHOOTING.md">Troubleshooting</a> •
  <a href="UPSTREAM_SYNC.md">Upstream Sync</a>
</p>

</div>

---

> **Testing Scope (`V.0.5.0`)**:
> Currently **only Fable II** has been tested and verified on iOS / iPadOS (tested on iPadOS 27.2 / Apple A16 Bionic at locked **60 FPS**). Fable III is included in the upstream multi-title codebase, but has not yet been tested on iOS or iPadOS.

---

## Architecture Overview

```mermaid
flowchart LR
    subgraph Input ["Pre-Compiled Game Payload"]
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
        Glass["iOS Liquid Glass Controls & Controller"]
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

## Documentation & Files

| File / Folder | Description |
| :--- | :--- |
| [`BUILD.md`](BUILD.md) | Complete macOS build guide (`cmake` + `.NET 8 NativeAOT` + `Godot 4.7.1` -> `Fable_Return_To_Albion_V.0.5.0.ipa`) |
| [`PORT_FIXES.md`](PORT_FIXES.md) | Detailed breakdown of all iOS/iPadOS fixes (W^X Zero-JIT, Metal ASTC 4x4, 256 MB LRU flash offload, audio, Liquid Glass UI) |
| [`TROUBLESHOOTING.md`](TROUBLESHOOTING.md) | Solutions for Jetsam RAM limits, iOS Game Mode, sideloading, audio bridge, and Xcode signing messages |
| [`UPSTREAM_SYNC.md`](UPSTREAM_SYNC.md) | Git workflow for tracking and merging updates from `Fable2Recomp/Fable-Return-to-Albion` |
| [`LICENSE`](LICENSE) | Licensing terms (MIT / GPL-2.0-or-later) |
| `scripts/build-ios-ipa.sh` | Automated script that builds and packages `Fable_Return_To_Albion_V.0.5.0.ipa` |
| `patches/` | Reproducible `git diff` patches for the main repository and `rexglue-net` |
| `assets/fable.png` | Custom iOS/iPadOS app icon (`1024x1024`) |

---

## Device Requirements

- **OS**: iOS 16.0+ or iPadOS 16.0+ (with iOS Game Mode support).
- **Chipset**: Apple A14 Bionic / M1 or newer recommended (at least 4 GB RAM; 6 GB+ recommended).
- **Free Storage**: At least **12–15 GB** free space (extracted Fable II files, ASTC flash cache, and iOS virtual memory).

---

## Quick Start

1. Build `Fable_Return_To_Albion_V.0.5.0.ipa` using `./scripts/build-ios-ipa.sh` (see [`BUILD.md`](BUILD.md)) or download it from Releases.
2. Sideload the `.ipa` onto your iPhone or iPad with **AltStore**, **SideStore**, **Sideloadly**, or **Xcode**.
3. Launch **Fable: Return to Albion** once to create its `Documents/` folder, then close it.
4. Copy your extracted **Fable II** assets (`Fable2/game/...`) and pre-compiled ARM64 payload (`Fable2/generated/librefii_generated.dylib`) into `On My iPad / On My iPhone -> Fable: Return to Albion`.
5. Launch **Fable: Return to Albion**, select **Fable II**, and play with the **iOS Liquid Glass** touch controls or a Bluetooth controller.

---

## Credits & Acknowledgments

A massive thank you to the entire **Fable: Return to Albion (`Fable2Recomp`)** team and the **ReXGlue** developers for their phenomenal engineering work on this project.

From reverse-engineering the original Xbox 360 PowerPC binaries and building the static recompilation pipeline, to recreating Albion's lighting, audio, physics, and UI from the ground up inside Godot 4.7.1 — **they have done a truly fantastic job, and this iOS & iPadOS port would simply not exist without their dedication and foundation**.

- **Original Upstream Repository**: [https://github.comFable2Recomp/Fable-Return-to-Albion](https://github.comFable2Recomp/Fable-Return-to-Albion)
- **ReXGlue Recompiler SDK**: [https://github.comrexglue/rexglue-sdk](https://github.comrexglue/rexglue-sdk)

---

## Support the iOS Port

If you enjoy playing **Fable: Return to Albion** on iPhone or iPad and want to support faster recompiling, testing, and future iOS ports:

[![Support Wahad on Ko-fi](https://shields.io)](https://www.ko-fi.com/wahadinho)
