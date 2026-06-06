$ErrorActionPreference = "Stop"

$projectRoot = (Resolve-Path "$PSScriptRoot\..").Path
$aliasPath = "C:\mihaad_app"

if (Test-Path -LiteralPath $aliasPath) {
  $item = Get-Item -LiteralPath $aliasPath -Force
  if ($item.LinkType -eq "Junction" -and ($item.Target -contains $projectRoot)) {
    return
  }

  if ($item.LinkType -eq "Junction") {
    Remove-Item -LiteralPath $aliasPath -Force
  } else {
    throw "$aliasPath already exists and is not the expected project junction."
  }
}

New-Item -ItemType Junction -Path $aliasPath -Target $projectRoot | Out-Null
