# iOS & iPadOS Engineering Fixes (`V.0.5.0`)

Every major adaptation made to run **Fable: Return to Albion (Fable II)** natively at 60 FPS on iOS and iPadOS:

## 1. Zero-JIT Execution (W^X Compliance)
- **Static Recompilation (`librefii_generated.dylib`)**: Xbox 360 PowerPC code is compiled ahead-of-time into a signed Mach-O `arm64` dynamic library instead of runtime JIT page allocation.
- **.NET 8 NativeAOT (`refii-launcher.framework`)**: All C# game systems, UI, and bridges are AOT-compiled for `ios-arm64`.
- **Lua Interpreter Mode**: Disabled LuaJIT on iOS so Lua scripts execute cleanly via standard C++ `luaL_loadbuffer` without executable heap mappings.
- **ReXGlue Runtime (`rexglue-net`)**: Guarded `mprotect(PROT_EXEC)` / virtual memory page permissions and patched iOS-specific Mach/POSIX signal and thread APIs.

## 2. Metal Rendering & Hardware Texture Transcoding (`ASTC 4x4` + `EAC`)
- **Explicit Mobile GPU Formats (`Engine_TexturePrepare.cs`)**: Because `RenderingServer.CreateLocalRenderingDevice()` returns `null` under iOS Metal, `Engine_TexturePrepare` explicitly enables **ASTC 4x4** color compression and **EAC RG11** normal maps on iOS instead of falling back to uncompressed `RGBA8`.
- **Top-Mip Reduction (`DropsTopMip`)**: Drops the 1024x1024 / 2048x2048 top mip level on iOS mobile GPUs, reducing texture memory footprint by 4x-8x while preserving crisp visual fidelity.

## 3. Jetsam Memory Ceiling (~2.9 GB) & 256 MB Flash Offload
- **Disabled Background Neural Upscaling (`Engine_TexSettings.cs`)**: Forces `upscale = false` and `workers = 1` on iOS, preventing background upscaler threads from consuming 1.3+ GB of RAM and saturating CPU cores.
- **256 MB LRU Texture Cache + Native Disposal (`Engine_TexLibrary.cs`)**: Caps live texture memory at **256 MB** (`TrimToBudget`), explicitly calling `.Dispose()` on evicted `ImageTexture` instances so Metal frees physical memory immediately, while keeping transcoded ASTC textures cached on flash disk (`runtime/cache`).
- **Result**: Total app memory stays stable at **~2.34-2.50 GB** (`Metal: ~1.00-1.20 GB`) in dense hubs like Bowerstone Slums instead of exceeding 4 GB and triggering iOS Jetsam termination.

## 4. Spatial Audio Bridge (`CoreAudio` + `GDExtension`)
- **Resolver & GDExtension Path (`Engine_NativeLibraries.cs` & `Engine_AudioOutput.cs`)**: Added `AppContext.BaseDirectory/Frameworks` ahead of `ProjectDirectory()` and configured `ios.arm64 = ".../Frameworks/librefii_hostbridge.dylib"` in `refii_godot_audio.gdextension` with `NativeLibrary.TryLoad` so Godot's `RefiiGuestAudioEffect` shares the single active audio ring buffer.

## 5. iOS Game Mode & Liquid Glass Touch Controls
- **iOS Game Mode (`Info.plist`)**: Enabled `GCSupportsGameMode = true` for prioritized GPU/CPU scheduling and low Bluetooth controller latency.
- **iOS Liquid Glass UI (`AndroidTouchControls.cs` & `AndroidTouchStick.cs`)**: Redesigned on-screen controls with smoked translucent glass, warm Fable II gold accents, white specular highlights, crisp Fable II typography on `A / B / X / Y`, and a pure crystal-white floating left analog stick.
- **Enhanced Layout Editor (`AndroidTouchCustomLayout.cs` & `AndroidTouchEditor.cs`)**: Enabled moving and resizing the full **D-Pad** (with priority over the stick zone) and resizing the floating **Left Analog Stick**, plus automatic aspect-ratio scaling (`AndroidTouchLayout.Unit`) for iPad and iPhone displays.
