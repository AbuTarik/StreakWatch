# StreakWatch

StreakWatch is a Windows utility that monitors selected Twitch
channels and manages real Twitch tabs through a Firefox Browser Bridge.

## Current versions

- Windows application: v10.2.0
- Firefox Browser Bridge: v1.0.6
- Platform: Windows 10/11 x64
- Browser: Mozilla Firefox
- License: MIT

## Features

- Automatic Twitch LIVE/OFFLINE monitoring.
- Automatic opening of managed Twitch tabs.
- Playback monitoring and recovery.
- Low Data Mode and simultaneous stream limits.
- Managed tab ownership and duplicate prevention.
- Discord webhook notifications.
- Optional Cloudflare remote monitoring.
- Local configuration and diagnostic logs.

## What's new in v10.2.0

- Improved update version validation.
- DPAPI protection for Discord webhook credentials.
- Improved JSON file persistence.
- Stronger Twitch URL validation.
- Improved managed tab ownership.
- Improved playback and watch-time tracking.
- Improved stream scheduling and tab cleanup.
- Reduced overlapping background operations.
- Removed forced Firefox termination.
- Removed Discord bot and device pairing.
- Updated Firefox Browser Bridge to v1.0.6.

## Installation

1. Download the Windows x64 package from GitHub Releases.
2. Extract the ZIP archive.
3. Run INSTALL.bat.
4. Install the Mozilla-signed Firefox Browser Bridge.
5. Open Firefox and StreakWatch.
6. Verify that the Browser Bridge is connected.

The Windows release is self-contained.
End users do not need to install .NET.

## Build from source

Requirements:

- Windows 10/11 x64
- .NET 10 SDK

Run BUILD-RELEASE.bat from the repository root.

## Firefox Browser Bridge

Native Messaging host:

    com.streakwatch.bridge

Extension ID:

    streakwatch-bridge@local

Use the Mozilla-signed extension for normal Firefox installations.

## Privacy and security

User settings are stored locally under:

    %APPDATA%\StreakWatch

Discord webhook credentials are protected using Windows DPAPI.

Never commit personal settings, webhook URLs or credentials.

## Limitations

StreakWatch opens and monitors real Twitch pages.
It does not emulate views or guarantee Twitch Watch Streak credit.

Twitch web GraphQL/HLS signals may change without notice.

## Downloads

https://github.com/AbuTarik/StreakWatch/releases

## License

MIT License. See LICENSE.
