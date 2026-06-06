param(
  [string]$ApiBaseUrl = "http://10.0.2.2:5000/api"
)

$ErrorActionPreference = "Stop"
& "$PSScriptRoot\ensure_build_on_g.ps1"
& "$PSScriptRoot\ensure_ascii_alias.ps1"

try {
  Push-Location "C:\mihaad_app"
  flutter run -d android --dart-define="API_BASE_URL=$ApiBaseUrl"
  if ($LASTEXITCODE -ne 0) { throw "flutter run android failed with exit code $LASTEXITCODE" }
} finally {
  Pop-Location
}
