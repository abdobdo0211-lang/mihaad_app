$ErrorActionPreference = 'Stop'

$projectPath = 'C:\mihaad_app'
$shorebird = Join-Path $env:USERPROFILE '.shorebird\bin\shorebird.bat'

if (-not (Test-Path $shorebird)) {
    throw 'Shorebird CLI is not installed.'
}

$pubspec = Get-Content (Join-Path $projectPath 'pubspec.yaml')
$versionLine = $pubspec | Where-Object { $_ -match '^version:\s*(.+)$' } | Select-Object -First 1
if (-not $versionLine) {
    throw 'Could not read the app version from pubspec.yaml.'
}

$releaseVersion = ($versionLine -replace '^version:\s*', '').Trim()

Push-Location $projectPath
try {
    & flutter pub get
    if ($LASTEXITCODE -ne 0) {
        throw "flutter pub get failed with exit code $LASTEXITCODE."
    }

    & flutter analyze
    if ($LASTEXITCODE -ne 0) {
        throw "flutter analyze failed with exit code $LASTEXITCODE."
    }

    & flutter test
    if ($LASTEXITCODE -ne 0) {
        throw "flutter test failed with exit code $LASTEXITCODE."
    }

    & $shorebird patch --platforms=android --release-version=$releaseVersion
    if ($LASTEXITCODE -ne 0) {
        throw "Shorebird patch failed with exit code $LASTEXITCODE."
    }
}
finally {
    Pop-Location
}
