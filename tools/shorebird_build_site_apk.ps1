$ErrorActionPreference = 'Stop'

$projectPath = 'C:\mihaad_app'
$bundletool = Join-Path $env:USERPROFILE '.shorebird\bin\cache\artifacts\bundletool\bundletool.jar'
$keyPropertiesPath = Join-Path $projectPath 'android\key.properties'
$aabPath = Join-Path $projectPath 'build\app\outputs\bundle\release\app-release.aab'
$distPath = Join-Path $projectPath 'dist'

foreach ($requiredPath in @($bundletool, $keyPropertiesPath, $aabPath)) {
    if (-not (Test-Path $requiredPath)) {
        throw "Required file not found: $requiredPath"
    }
}

$properties = @{}
Get-Content $keyPropertiesPath | ForEach-Object {
    if ($_ -match '^\s*([^#][^=]*)=(.*)$') {
        $properties[$matches[1].Trim()] = $matches[2].Trim()
    }
}

foreach ($requiredKey in @('storeFile', 'storePassword', 'keyAlias', 'keyPassword')) {
    if (-not $properties.ContainsKey($requiredKey)) {
        throw "Missing '$requiredKey' in android/key.properties."
    }
}

$versionLine = Get-Content (Join-Path $projectPath 'pubspec.yaml') |
    Where-Object { $_ -match '^version:\s*(.+)$' } |
    Select-Object -First 1
if (-not $versionLine) {
    throw 'Could not read the app version from pubspec.yaml.'
}

$version = ($versionLine -replace '^version:\s*', '').Trim()
$safeVersion = $version -replace '[^\w.+-]', '_'
$apksPath = Join-Path $distPath "mihaad-$safeVersion.apks"
$apkPath = Join-Path $distPath "mihaad-$safeVersion.apk"
$keystorePath = Join-Path (Join-Path $projectPath 'android\app') $properties.storeFile

New-Item -ItemType Directory -Force -Path $distPath | Out-Null
Remove-Item -LiteralPath $apksPath, $apkPath -Force -ErrorAction SilentlyContinue

& java -jar $bundletool build-apks `
    "--bundle=$aabPath" `
    "--output=$apksPath" `
    '--mode=universal' `
    "--ks=$keystorePath" `
    "--ks-pass=pass:$($properties.storePassword)" `
    "--ks-key-alias=$($properties.keyAlias)" `
    "--key-pass=pass:$($properties.keyPassword)"

if ($LASTEXITCODE -ne 0) {
    throw "bundletool failed with exit code $LASTEXITCODE."
}

Add-Type -AssemblyName System.IO.Compression.FileSystem
$archive = [System.IO.Compression.ZipFile]::OpenRead($apksPath)
try {
    $entry = $archive.GetEntry('universal.apk')
    if (-not $entry) {
        throw 'universal.apk was not found in the generated APK set.'
    }

    [System.IO.Compression.ZipFileExtensions]::ExtractToFile($entry, $apkPath, $true)
}
finally {
    $archive.Dispose()
}

Remove-Item -LiteralPath $apksPath -Force
Write-Host "Website APK created: $apkPath"
