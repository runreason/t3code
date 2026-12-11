#requires -Version 7
param([Parameter(Mandatory)][ValidateSet('Windows','Android')][string]$Platform)
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
$repo = Split-Path $PSScriptRoot
$tools = Join-Path $repo '.local-tools'
$nodeVersion = (Get-Content "$repo/package.json" -Raw | ConvertFrom-Json).engines.node
$env:PATH = "$tools/node-v$nodeVersion-win-x64;$tools/node_modules/.bin;$tools/cargo/bin;$repo/node_modules/.bin;$env:PATH"
Push-Location $repo
try {
    if ($Platform -eq 'Windows') {
        $env:CARGO_HOME = "$tools/cargo"
        $env:RUSTUP_HOME = "$tools/rustup"
        $env:T3CODE_DESKTOP_UPDATE_REPOSITORY = 'runreason/t3code'
        $env:RUNREASON_SKIP_PREBUILT_CACHE = '1'
        pnpm exec vp run dist:desktop:win:x64
    } else {
        $env:ANDROID_HOME = "$tools/android-sdk"
        $env:JAVA_HOME = (Get-ChildItem "$tools/jdk-*" -Directory | Select-Object -First 1).FullName
        $env:GRADLE_USER_HOME = "$tools/gradle"
        $env:NODE_ENV = 'production'
        $env:APP_VARIANT = 'production'
        $env:CI = '1'
        Set-Location "$repo/apps/mobile"
        pnpm exec expo prebuild --platform android --no-install
        Set-Location android
        $signing = Join-Path $env:LOCALAPPDATA 'RunreasonCode/Signing'
        $secret = Get-Content "$signing/password.dpapi" | ConvertTo-SecureString
        $password = [Net.NetworkCredential]::new('', $secret).Password
        $properties = @{
            'store.file' = "$signing/release.p12"
            'store.password' = $password
            'key.alias' = 'runreason'
            'key.password' = $password
        }
        foreach ($entry in $properties.GetEnumerator()) {
            [Environment]::SetEnvironmentVariable("ORG_GRADLE_PROJECT_android.injected.signing.$($entry.Key)", $entry.Value)
        }
        # The APK embeds its JS bundle. The fork disables Expo OTA updates, so it needs no OTA manifest.
        .\gradlew.bat :app:assembleRelease --init-script "$repo/scripts/personal-android.gradle" -PreactNativeArchitectures=arm64-v8a --no-daemon --max-workers=3
    }
} finally {
    foreach ($key in $properties.Keys) {
        [Environment]::SetEnvironmentVariable("ORG_GRADLE_PROJECT_android.injected.signing.$key", $null)
    }
    Pop-Location
}
