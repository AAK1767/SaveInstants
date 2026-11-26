<#
.SYNOPSIS
    Builds the Save Instants patch bundle (patches\build\libs\patches-<version>.mpp).

.DESCRIPTION
    Runs the wiring check, the extension's unit tests and the bundle build, in that order, and
    stops at the first failure.

    Morphe's Gradle plugin will not even configure the build without GitHub credentials for its
    package registry. Nothing is downloaded from it when the dependencies are already cached, so
    placeholder values are enough; real ones are only needed on a machine with an empty cache.

.PARAMETER Offline
    Build from the local Gradle cache only (fast; works once you have built before).

.EXAMPLE
    .\scripts\build.ps1 -Offline
#>
param([switch]$Offline)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

if (-not $env:GITHUB_ACTOR) { $env:GITHUB_ACTOR = 'dummy' }
if (-not $env:GITHUB_TOKEN) { $env:GITHUB_TOKEN = 'dummy' }
$extra = @('--no-daemon', '--console=plain')
if ($Offline) { $extra += '--offline' }

Write-Host '== wiring check' -ForegroundColor Cyan
python (Join-Path $PSScriptRoot 'check-wiring.py')
if ($LASTEXITCODE -ne 0) { throw 'The Kotlin patch and the Java extension no longer agree. See above.' }

Write-Host '== unit tests' -ForegroundColor Cyan
& .\gradlew.bat ':extensions:instagram:testDebugUnitTest' @extra
if ($LASTEXITCODE -ne 0) { throw 'Unit tests failed.' }

Write-Host '== bundle' -ForegroundColor Cyan
& .\gradlew.bat ':patches:buildAndroid' @extra
if ($LASTEXITCODE -ne 0) { throw 'The bundle did not build.' }

$bundle = Get-ChildItem (Join-Path $root 'patches\build\libs') -Filter 'patches-*.mpp' |
    Sort-Object LastWriteTime -Descending | Select-Object -First 1
Write-Host ''
Write-Host "Built: $($bundle.FullName)  ($([math]::Round($bundle.Length / 1KB)) KB)" -ForegroundColor Green