# Tracking Upstream Development (`Fable2Recomp/Fable-Return-to-Albion`)

This fork keeps all iOS/iPadOS modifications organized on a dedicated Git branch (`ios-port`) and mirrored inside `Fable: Return to Albion iOS/` so upstream engine improvements can be merged cleanly.

## One-Time Setup

```bash
# 1. Create and switch to your dedicated iOS branch (keeps main clean)
git checkout -b ios-port

# 2. Add the upstream repository remote
git remote add upstream https://github.com/Fable2Recomp/Fable-Return-to-Albion.git
```

## Merging New Upstream Releases

```bash
# 1. Fetch latest upstream commits
git fetch upstream

# 2. Update your local main branch
git checkout main
git merge upstream/main

# 3. Merge upstream changes into your iOS branch
git checkout ios-port
git merge main
```

## If a Merge Conflict Occurs

If an upstream commit modifies files touched by the iOS port (`Engine_TexturePrepare.cs`, `Engine_TexSettings.cs`, `AndroidTouchControls.cs`, etc.):
1. Resolve the conflict keeping the `Refii.Core.Engine_Platform.IsIOS` guards intact.
2. Refresh the backup patches inside `Fable: Return to Albion iOS/patches/`:
   ```bash
   git status -s > "Fable: Return to Albion iOS/patches/ios-modified-files.txt"
   git diff > "Fable: Return to Albion iOS/patches/ios-main-repo.patch"
   ```
3. Rebuild and verify:
   ```bash
   ./scripts/build-ios-ipa.sh
   ```
