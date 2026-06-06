$ErrorActionPreference = 'Stop'

$projectPath = 'C:\mihaad_app'
$shorebird = Join-Path $env:USERPROFILE '.shorebird\bin\shorebird.bat'

if (-not (Test-Path $shorebird)) {
    throw 'Shorebird CLI is not installed.'
}

Push-Location $projectPath
try {
    & $shorebird release android --flutter-version 3.44.1
    if ($LASTEXITCODE -ne 0) {
        throw "Shorebird release failed with exit code $LASTEXITCODE."
    }
}
finally {
    Pop-Location
}
