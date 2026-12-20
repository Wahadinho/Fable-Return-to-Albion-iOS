# iOS & iPadOS Troubleshooting Guide

## 1. App Crashes in Dense Areas (Jetsam / Out-of-Memory)
- **Cause**: iOS enforces a strict per-process memory limit (~2.94 GB on 6 GB iPads, ~2.1 GB on 4 GB devices).
- **Solution**:
  - Ensure you have at least **3-5 GB of free disk space** on your iPhone/iPad so iOS virtual memory and the ASTC flash upload cache (`runtime/cache`) can operate without throttling.
  - If upgrading from an older test build, delete `runtime/refii.toml` inside the app's **Files** folder so the iOS defaults (`upscale = false`, `budget = 256MB`) take effect cleanly.

## 2. No In-Game Sound (Only Launcher Menu Music Plays)
- **Cause**: Godot's `RefiiGuestAudioEffect` GDExtension failed to locate `librefii_hostbridge.dylib` inside `Frameworks/`.
- **Solution**: Verify you are running `V.0.5.0` or newer (which registers `AppContext.BaseDirectory/Frameworks` and writes `ios.arm64` into `user://refii_godot_audio.gdextension`). Ensure your iPad/iPhone silent switch is off or headphones/Bluetooth audio are connected.

## 3. `ARCHIVE FAILED` / Code Signing Error During Godot Export
- **Cause**: `./scripts/build-ios-ipa.sh` invokes `godot --headless --export-release "iOS"` with a placeholder Team ID to compile the `.pck` and `.NET NativeAOT` binary before assembling the unsigned `.ipa`.
- **Solution**: This `ARCHIVE FAILED` message at the end of step 2 is expected and harmless; steps 3 and 4 continue automatically and output `out/build/ios-xcode/Fable_Return_To_Albion_V.0.5.0.ipa`.

## 4. `No space left on device` During Build on macOS
- **Solution**: Clear temporary Xcode DerivedData archives and retry:
  ```bash
  rm -rf out/build/ios-xcode/Payload ~/Library/Developer/Xcode/DerivedData/FableReturnToAlbion-*
  ./scripts/build-ios-ipa.sh
  ```

## 5. Sideloading & Bundle Identifier Notes
- The unsigned `.ipa` ships with `CFBundleIdentifier = https://vrkutak.com.frta`.
- Free Apple ID sideloading tools (**AltStore**, **SideStore**, **Sideloadly**) automatically rewrite the bundle identifier to match your personal provisioning profile and require refreshing every 7 days.
