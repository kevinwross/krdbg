# Builds the debugger with two IDebugTarget adapters enabled and runs the whole
# unit suite.
#
# The render goldens must not depend on the linked layout: adding an adapter
# shifts every address in the binary, and the surface and golden tests compare
# pixels. Running with two adapters at once is what keeps that true, so every
# registered test must pass.
#
# Run from a Visual Studio developer shell (the gate scripts initialize one).
$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$build = Join-Path $root 'build/two-adapters'

# Same prefix resolution as the gate: the bare configure needs the compiler
# package for krc::debug, and the gate's environment is not inherited by this
# script's explicit cmake call.
$prefix = $env:KRG_PREFIX
if (-not $prefix -and $env:KRG_KRC) {
    $prefix = Split-Path -Parent (Split-Path -Parent $env:KRG_KRC)
}
if (-not $prefix) {
    $family = Join-Path (Split-Path -Parent $root) 'build/family-prefix'
    if (Test-Path $family) { $prefix = $family }
}
$prefixArgs = @()
if ($prefix) { $prefixArgs = @("-DCMAKE_PREFIX_PATH=$prefix") }

# --fresh matters: a reused build directory keeps the prefix from an earlier
# configure, so the gate could test a stale krc/display package without saying
# so.
cmake -S $root -B $build -G Ninja --fresh -DCMAKE_BUILD_TYPE=Debug @prefixArgs `
    -DKRDBG_KR216_ADAPTER=ON -DKRDBG_KR232_ADAPTER=ON
if ($LASTEXITCODE -ne 0) { throw "configuring two adapters failed" }

# Build the adapter test binaries too, not only the bare suite: they are the
# only Windows build that compiles the adapter code this check exists for.
cmake --build $build --target krdbg_tests krdbg_kr232_tests krdbg_kr216_tests
if ($LASTEXITCODE -ne 0) { throw "building the two-adapter test binaries failed" }

foreach ($name in @('krdbg_tests', 'krdbg_kr232_tests', 'krdbg_kr216_tests')) {
    $exe = Join-Path $build "$name.exe"
    $output = & $exe 2>&1
    $summary = ($output | Select-Object -Last 1)
    $output | Select-String -Pattern '\[ FAIL \]' | ForEach-Object { $_.Line }
    Write-Output "$name`: $summary"
    if ($summary -notmatch '0 failure') { throw "the two-adapter suite failed: $name`: $summary" }
}
