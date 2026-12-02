# Renames the project: the Dart package (pubspec name + every import), the Android package
# (applicationId, namespace, MainActivity), the iOS bundle id, and the name under the app icon.
#
#   .\rename_project.bat -NewName my_sales_app -PackageId com.genweb2.mysales -AppLabel "My Sales"
#
# NewName:   snake_case, letters/digits/underscore (the Dart package name)
# PackageId: reverse domain, e.g. com.company.app (Android applicationId and iOS bundle id)
# AppLabel:  what the phone shows under the icon
#
# Close Android Studio first, and commit to git so you can see (or undo) every change.

param(
    [Parameter(Mandatory = $true)][string]$NewName,
    [Parameter(Mandatory = $true)][string]$PackageId,
    [Parameter(Mandatory = $true)][string]$AppLabel
)

$ErrorActionPreference = "Stop"
Set-Location -Path $PSScriptRoot

if ($NewName -notmatch '^[a-z][a-z0-9_]*$') { throw "NewName must be snake_case: lowercase letters, digits, underscore." }
if ($PackageId -notmatch '^[a-z][a-z0-9_]*(\.[a-z][a-z0-9_]*)+$') { throw "PackageId must look like com.company.app (lowercase)." }

function Read-Text($path) { [System.IO.File]::ReadAllText($path) }
function Write-Text($path, $text) { [System.IO.File]::WriteAllText($path, $text) }
function Step($text) { Write-Host "`n== $text" -ForegroundColor Cyan }

# --- 1. Dart package name -------------------------------------------------------------------
Step "Dart package: pubspec + imports"
$pubspec = Join-Path $PSScriptRoot "pubspec.yaml"
$old = ([regex]::Match((Read-Text $pubspec), '(?m)^name:\s*(\S+)')).Groups[1].Value
if (-not $old) { throw "Could not read the name in pubspec.yaml" }
Write-Host "   $old -> $NewName"
Write-Text $pubspec ([regex]::Replace((Read-Text $pubspec), '(?m)^name:\s*\S+', "name: $NewName", 1))

$count = 0
foreach ($dir in @("lib", "test", "tool", "integration_test")) {
    if (-not (Test-Path $dir)) { continue }
    Get-ChildItem -Path $dir -Recurse -Filter *.dart | ForEach-Object {
        $text = Read-Text $_.FullName
        $new = $text.Replace("package:$old/", "package:$NewName/")
        if ($new -ne $text) { Write-Text $_.FullName $new; $count++ }
    }
}
Write-Host "   imports updated in $count files"
foreach ($f in @("setup.ps1", "README.md", "ARCHITECTURE.md")) {
    if (Test-Path $f) { Write-Text (Join-Path $PSScriptRoot $f) ((Read-Text (Join-Path $PSScriptRoot $f)).Replace($old, $NewName)) }
}

# --- 2. Android -----------------------------------------------------------------------------
Step "Android: applicationId, namespace, MainActivity, label"
$gradle = @("android\app\build.gradle.kts", "android\app\build.gradle") | Where-Object { Test-Path $_ } | Select-Object -First 1
if ($gradle) {
    $g = Read-Text (Join-Path $PSScriptRoot $gradle)
    $oldId = ([regex]::Match($g, 'applicationId\s*=?\s*"([^"]+)"')).Groups[1].Value
    $g = [regex]::Replace($g, '(applicationId\s*=?\s*)"[^"]+"', "`$1`"$PackageId`"")
    $g = [regex]::Replace($g, '(namespace\s*=?\s*)"[^"]+"', "`$1`"$PackageId`"")
    Write-Text (Join-Path $PSScriptRoot $gradle) $g
    Write-Host "   $gradle : $oldId -> $PackageId"
} else {
    Write-Host "   android/app/build.gradle(.kts) not found - run setup.bat first" -ForegroundColor Yellow
}

$activity = Get-ChildItem -Path "android\app\src\main" -Recurse -Include MainActivity.kt, MainActivity.java -ErrorAction SilentlyContinue | Select-Object -First 1
if ($activity) {
    $lang = if ($activity.Extension -eq ".kt") { "kotlin" } else { "java" }
    $text = Read-Text $activity.FullName
    $semi = if ($lang -eq "java") { ";" } else { "" }
    $text = [regex]::Replace($text, '(?m)^package\s+[\w.]+;?', "package $PackageId$semi", 1)
    $targetDir = Join-Path $PSScriptRoot ("android\app\src\main\$lang\" + ($PackageId -replace '\.', '\'))
    New-Item -ItemType Directory -Force -Path $targetDir | Out-Null
    $target = Join-Path $targetDir $activity.Name
    if ($target -ne $activity.FullName) {
        Write-Text $target $text
        Remove-Item $activity.FullName
        # Drop the now-empty old folders.
        $root = Join-Path $PSScriptRoot "android\app\src\main\$lang"
        Get-ChildItem $root -Recurse -Directory | Sort-Object { $_.FullName.Length } -Descending |
            Where-Object { -not (Get-ChildItem $_.FullName -Force) } | Remove-Item
    } else {
        Write-Text $target $text
    }
    Write-Host "   MainActivity -> $target"
}

$manifest = Join-Path $PSScriptRoot "android\app\src\main\AndroidManifest.xml"
if (Test-Path $manifest) {
    $m = Read-Text $manifest
    $m = [regex]::Replace($m, 'android:label="[^"]*"', "android:label=`"$AppLabel`"", 1)
    # Old-style manifests also carry package="..."
    $m = [regex]::Replace($m, '(<manifest[^>]*?)\s+package="[^"]*"', '$1')
    Write-Text $manifest $m
    Write-Host "   label -> $AppLabel"
}

# --- 3. iOS ---------------------------------------------------------------------------------
Step "iOS: bundle id and display name"
$pbx = Join-Path $PSScriptRoot "ios\Runner.xcodeproj\project.pbxproj"
if (Test-Path $pbx) {
    $p = Read-Text $pbx
    $p = [regex]::Replace($p, 'PRODUCT_BUNDLE_IDENTIFIER = [^;]*\.RunnerTests;', "PRODUCT_BUNDLE_IDENTIFIER = $PackageId.RunnerTests;")
    $p = [regex]::Replace($p, 'PRODUCT_BUNDLE_IDENTIFIER = (?![^;]*RunnerTests)[^;]*;', "PRODUCT_BUNDLE_IDENTIFIER = $PackageId;")
    Write-Text $pbx $p
    Write-Host "   bundle id -> $PackageId"
}
$plist = Join-Path $PSScriptRoot "ios\Runner\Info.plist"
if (Test-Path $plist) {
    $i = Read-Text $plist
    $i = [regex]::Replace($i, '(<key>CFBundleDisplayName</key>\s*<string>)[^<]*(</string>)', "`${1}$AppLabel`${2}")
    $i = [regex]::Replace($i, '(<key>CFBundleName</key>\s*<string>)[^<]*(</string>)', "`${1}$NewName`${2}")
    Write-Text $plist $i
    Write-Host "   display name -> $AppLabel"
}

# --- 4. Rebuild -----------------------------------------------------------------------------
Step "flutter clean + pub get + gen-l10n"
flutter clean
flutter pub get
flutter gen-l10n

Write-Host "`nDone. Uninstall the old app from the phone (it has the old package id), then flutter run." -ForegroundColor Green
Write-Host "To rename the folder too: close Android Studio, rename the folder, open it again."
