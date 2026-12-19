# This script compiles the mod into a .so or .a library.
# It supports clean builds and skipping the build process.

Param(
    [Parameter(Mandatory = $false)]
    [Switch] $clean,

    [Parameter(Mandatory = $false)]
    [Switch] $skipBuild,

    [Parameter(Mandatory = $false)]
    [Switch] $help
)

# Display help information if requested
if ($help -eq $true) {
    Write-Output "`"Build`" - Compiles your mod into a `".so`" or a `".a`" library"
    Write-Output "`n-- Arguments --`n"

    Write-Output "-Clean `t`t Deletes the `"build`" folder, so that the entire library is rebuilt"
    Write-Output "-SkipBuild `t`t Skips build, combine this with -Clean"

    exit
}

$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot/..

if ($clean) {
    if (Test-Path -LiteralPath build) {
        Remove-Item -LiteralPath build -Recurse -Force
    }
    $output = (Get-Content qpm2.json -Raw | ConvertFrom-Json).qmod.output
    if (Test-Path -LiteralPath $output) {
        Remove-Item -LiteralPath $output -Force
    }
}
if ($skipBuild) { exit 0 }

if (!(Test-Path toolchain.json) -or !(Test-Path extern) -or !(Test-Path qpm2.shared.json)) {
    & qpm2 restore
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}

& cmake -G Ninja -DCMAKE_BUILD_TYPE=RelWithDebInfo -S . -B build
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& cmake --build build
exit $LASTEXITCODE
