param(
    [ValidateSet("web", "itch", "crazygames")]
    [string]$Platform = "web",
    [string]$OutDir = "bundle"
)

$ErrorActionPreference = "Stop"

$jar = (Get-ChildItem "F:\Defold\packages\defold-*.jar" | Sort-Object LastWriteTime -Descending | Select-Object -First 1).FullName
if (-not $jar) {
    throw "Could not find Defold bob jar in F:\Defold\packages\"
}

$settingsFile = if ($Platform -eq "crazygames") {
    "build_profiles/crazygames.ini"
} else {
    "build_profiles/itch.ini"
}

Write-Host "Building Surrounded for platform '$Platform' using $settingsFile..."
if (Test-Path ".internal/lib") {
    Remove-Item -Recurse -Force ".internal/lib"
}
if (Test-Path $OutDir) {
    Remove-Item -Recurse -Force $OutDir
}

java -cp $jar com.dynamo.bob.Bob --settings $settingsFile --email dummy@example.com --auth dummy_token resolve
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

java -cp $jar com.dynamo.bob.Bob --settings $settingsFile --platform wasm-web --bundle-output $OutDir build bundle
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$indexPath = Get-ChildItem -Path $OutDir -Recurse -Filter "index.html" | Select-Object -First 1
if (-not $indexPath) {
    throw "index.html not found in $OutDir"
}

$bundleDir = $indexPath.Directory.FullName
$zipName = if ($Platform -eq "crazygames") { "Surrounded-crazygames.zip" } else { "Surrounded-web.zip" }
$zipPath = Join-Path $OutDir $zipName
if (Test-Path $zipPath) { Remove-Item -Force $zipPath }
Compress-Archive -Path (Join-Path $bundleDir "*") -DestinationPath $zipPath
Write-Host "Done! Created: $zipPath"
