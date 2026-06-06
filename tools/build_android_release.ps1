param(
  [string]$ApiBaseUrl = "https://mihaad.madaarik-agancy.com/api"
)

$ErrorActionPreference = "Stop"
& "$PSScriptRoot\ensure_build_on_g.ps1"
& "$PSScriptRoot\ensure_ascii_alias.ps1"

try {
  Push-Location "C:\mihaad_app"
  flutter build appbundle --release --dart-define="API_BASE_URL=$ApiBaseUrl"
  if ($LASTEXITCODE -ne 0) {
    throw "flutter build appbundle failed with exit code $LASTEXITCODE"
  }

  flutter build apk --release --dart-define="API_BASE_URL=$ApiBaseUrl"
  if ($LASTEXITCODE -ne 0) {
    throw "flutter build apk failed with exit code $LASTEXITCODE"
  }

  New-Item -ItemType Directory -Force -Path "release" | Out-Null
  Copy-Item -Force -LiteralPath "build\app\outputs\bundle\release\app-release.aab" -Destination "release\mihaad-v1.0.0.aab"
  Copy-Item -Force -LiteralPath "build\app\outputs\flutter-apk\app-release.apk" -Destination "release\mihaad-v1.0.0.apk"
  Write-Host "AAB ready: C:\mihaad_app\release\mihaad-v1.0.0.aab"
  Write-Host "APK ready: C:\mihaad_app\release\mihaad-v1.0.0.apk"
} finally {
  Pop-Location
}
