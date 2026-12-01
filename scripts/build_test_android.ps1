param([string]$FlutterCommand = 'flutter')

$ErrorActionPreference = 'Stop'
$projectRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..')).Path
$definesFile = Join-Path $projectRoot 'flutter_defines.env'
if (-not (Test-Path -LiteralPath $definesFile -PathType Leaf)) {
    throw 'Create flutter_defines.env with the Supabase URL and publishable key first.'
}

Push-Location -LiteralPath $projectRoot
try {
    & $FlutterCommand build apk --release --split-per-abi --target-platform android-arm64 --no-pub `
        '--dart-define-from-file=flutter_defines.env' `
        '--dart-define=GOAL_SYNC_ENABLED=true' `
        '--dart-define=DAILY_SYNC_ENABLED=true' `
        '--dart-define=GAME_REMOTE_ENABLED=true' `
        '--dart-define=GAME_DRAW_ENABLED=true' `
        '--dart-define=GAME_STAGE_REWARDS_ENABLED=true'
    if ($LASTEXITCODE -ne 0) { throw 'Flutter Android build failed.' }

    $source = Join-Path $projectRoot 'build/app/outputs/flutter-apk/app-arm64-v8a-release.apk'
    $destination = Join-Path $projectRoot 'growup-android-arm64.apk'
    Copy-Item -LiteralPath $source -Destination $destination -Force
    Get-FileHash -LiteralPath $destination -Algorithm SHA256
} finally {
    Pop-Location
}
