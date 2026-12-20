# Building Fable: Return to Albion for iOS & iPadOS (`V.0.5.0`)

## 1. Prerequisites (macOS Apple Silicon)

| Tool | Requirement | Purpose |
| :--- | :--- | :--- |
| **macOS & Xcode** | macOS 14+ with Xcode (iOS 16.0+ SDK) | Cross-compiling C++ ARM64 libraries and packaging `.app` |
| **CMake & Ninja** | CMake `3.25+`, Ninja `1.11+` | Native C++ build configuration and execution |
| **.NET 8 SDK** | `.NET 8.0+` with `ios` workload | Compiling `refii-launcher` with .NET NativeAOT (`ios-arm64`) |
| **Rust Toolchain** | Rust `1.88+` (`cargo` / `rustc`) | Building `rexnet-core` static library for `aarch64-apple-ios` |
| **Godot 4.7.1 (.NET)** | Pinned in `tools/godot/Godot_mono.app` | Exporting `.pck` and `refii-launcher_aot.xcframework` |

Install the .NET iOS workload if not already present:
```bash
dotnet workload install ios
```

## 2. Applying Patches (If Starting From a Clean Upstream Clone)

```bash
git apply "Fable: Return to Albion iOS/patches/ios-main-repo.patch"
git -C rexglue-net apply "../Fable: Return to Albion iOS/patches/ios-rexglue-net.patch"
cp -f "Fable: Return to Albion iOS/assets/fable.png" fable.png
cp -f "Fable: Return to Albion iOS/scripts/build-ios-ipa.sh" scripts/build-ios-ipa.sh
chmod +x scripts/build-ios-ipa.sh
```

## 3. Configure & Compile Native iOS ARM64 Libraries

```bash
cmake --preset ios-arm64-release
cmake --build out/build/ios-arm64-release --target rexruntime refii_core refii_runtime refii_hostbridge refii_generated refii_bnk_extractor refii_xmadecode refii_binkdecode refii_lua refii_vfs -j8
```

## 4. Export & Package `Fable_Return_To_Albion_V.0.5.0.ipa`

```bash
./scripts/build-ios-ipa.sh
```

The script performs four steps:
1. Builds all 10 native C++ iOS ARM64 runtime libraries + `rexruntime`.
2. Compiles the C# engine with .NET 8 NativeAOT and exports the Godot iOS Xcode bundle.
3. Copies all 11 `.dylib` payloads into `Frameworks/`, generates all `AppIcon` sizes from `fable.png`, sets `CFBundleIdentifier = https://vrkutak.com.frta`, and enables `GCSupportsGameMode = true` and `UIFileSharingEnabled = true`.
4. Packages the unsigned archive at `out/build/ios-xcode/Fable_Return_To_Albion_V.0.5.0.ipa`.

## 5. Installing & Copying Fable II Game Files onto iPhone / iPad

1. Sign and install `Fable_Return_To_Albion_V.0.5.0.ipa` via **AltStore**, **SideStore**, **Sideloadly**, or **Xcode**.
2. Launch **Fable: Return to Albion** once to create its `Documents/` sandbox folder, then close it.
3. Copy your pre-extracted **Fable II** files (with Title Update applied) into `On My iPad / On My iPhone -> Fable: Return to Albion`:
   - `Fable2/game/...`
   - `Fable2/generated/librefii_generated.dylib`
4. Launch the app, choose **Fable II**, and play.
