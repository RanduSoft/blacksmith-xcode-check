# blacksmith-xcode-check

Tracks which **Xcode versions are actually installed on [Blacksmith](https://blacksmith.sh) macOS runners**.

## Installed Xcode versions

<!-- XCODE-LIST:START -->
_Last checked: **2026-12-16 01:46 UTC** · runner macOS 27.0 (26A428)_

| Xcode | Build | Path | Default |
| --- | --- | --- | :---: |
| 27.2 | `27B52` | `/Applications/Xcode_27.2.app` |  |
| 27.1 | `27A9275` | `/Applications/Xcode_27.1.app` | ✅ |
| 27.0 | `27A266a` | `/Applications/Xcode_27.app` |  |

> ✅ marks the default toolchain selected by `xcode-select` (what a plain `xcodebuild` uses). `xcode-select -p` on this runner: `/Volumes/XC271/Xcode_27.1.app/Contents/Developer`
<!-- XCODE-LIST:END -->

## Why this exists

Blacksmith [documents](https://docs.blacksmith.sh/blacksmith-runners/overview#macos) that its macOS runners "follow the corresponding GitHub-hosted macOS runner images" but in practice they lag behind. As of writing, Xcode 26.5 ships on the GitHub-hosted `macos-latest` image but is **not** present on Blacksmith yet, and Blacksmith does not publish the exact contents anywhere.

This repo runs a tiny GitHub Action **once a day** on a `blacksmith-6vcpu-macos-27` runner (the newest macOS image Blacksmith offers, since `macos-latest` still resolves to macOS 26), lists every Xcode install it finds, and commits the result back to this README. So the table above is always the real, current state of the runner image.

> 💡 **Want to be notified when a new Xcode lands on Blacksmith?** Watch this repo's **Releases** (Watch → Custom → Releases). A release titled with the date is published automatically whenever a new Xcode version shows up.
