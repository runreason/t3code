# Runreason Code

Personal Windows and Android fork of [T3 Code](https://github.com/pingdotgg/t3code). Work on [custom](https://github.com/runreason/t3code/tree/custom). The Windows app hosts the agents. The Android app connects to that host.

## Source and updates

The Windows shell is in apps/desktop, the renderer in apps/web, the host in apps/server and the phone app in apps/mobile. The Windows updater uses the fork release feed when built with the personal build script. The production Android package is com.runreason.t3code. Its embedded JavaScript updates with each locally signed APK.

Use a clean checkout for an upstream update. Stop on any error and resolve merge conflicts on custom before building.

    git switch main
    git fetch upstream
    git merge --ff-only upstream/main
    git push origin main
    git switch custom
    git merge main

Test the merged build, then push custom to origin. Both installable artifacts use the same checkout. The first setup put project-specific build tools and logs in the locally excluded .local-tools directory.

[Task handoffs](task-handoffs/)

For desktop live preview, put the pinned Node and pnpm from .local-tools on PATH, then run pnpm exec vp run dev:desktop. The [development guide](docs/operations/00_development.md) covers mobile Metro and development-client installation.

## Build on this PC

From PowerShell 7, run one of these commands from the repository root.

    ./scripts/build-personal.ps1 Windows
    ./scripts/build-personal.ps1 Android

The Windows build targets x64 and uses the native Windows host. A WSL-enabled installer additionally needs the matching Linux CLI archive. The Android build targets 64-bit ARM phones. Its private signing key and Windows-user-encrypted password are under %LOCALAPPDATA%/RunreasonCode/Signing.

On this Windows checkout, the Android SDK uses Ninja 1.13.2 in cmake/3.22.1/bin for long pnpm paths. The Windows build uses the Spectre-mitigated x64 MSVC libraries. Both compilers run locally. Windows installer output is in release/. Android release output is in apps/mobile/android/app/build/outputs/apk/release/.

Reviewed 2026-12-11.
