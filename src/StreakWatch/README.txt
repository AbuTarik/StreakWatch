StreakWatch 10.2.0 — source build, not a precompiled release.
Windows x64: install .NET 10 SDK, close StreakWatch and Firefox, run INSTALL.bat.
Firefox: about:debugging#/runtime/this-firefox > Load Temporary Add-on > installed FirefoxExtension/manifest.json. Temporary add-ons disappear on restart; permanent installation requires Mozilla signing. Remove/disable the old extension first. Old URL-marked tabs are not automatically adopted; close them manually.
Discord: use the Discord settings button to configure webhooks. Hosted bot and pairing removed. Revoke any previously issued remote device token on the old server; local deletion does not revoke it.
Remote Sentinel remains optional and uses webhooks only.
Limitations: Windows build, DPAPI migration, real Firefox playback and installer rollback not tested here. No signing key supplied. Named Pipes, full state machine and complete modular refactor not implemented.
