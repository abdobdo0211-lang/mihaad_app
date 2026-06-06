$ErrorActionPreference = "Stop"

$projectRoot = (Resolve-Path "$PSScriptRoot\..").Path
$buildPath = Join-Path $projectRoot "build"
$targetPath = "G:\mihaad_app_build\build"

New-Item -ItemType Directory -Force $targetPath | Out-Null

if (Test-Path -LiteralPath $buildPath) {
  $item = Get-Item -LiteralPath $buildPath -Force
  if ($item.LinkType -eq "Junction" -and ($item.Target -contains $targetPath)) {
    return
  }

  throw "The build path already exists and is not the expected junction: $buildPath"
}

New-Item -ItemType Junction -Path $buildPath -Target $targetPath | Out-Null
