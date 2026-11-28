$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
& "$root\src\StreakWatch\make-release.bat"
if ($LASTEXITCODE -ne 0) {
    throw "Release build failed."
}
