param(
  [string]$ApiBaseUrl = "http://localhost:5000/api"
)

$ErrorActionPreference = "Stop"
$projectRoot = (Resolve-Path "$PSScriptRoot\..").Path
Push-Location $projectRoot

try {
  flutter run -d chrome --dart-define="API_BASE_URL=$ApiBaseUrl"
} finally {
  Pop-Location
}
