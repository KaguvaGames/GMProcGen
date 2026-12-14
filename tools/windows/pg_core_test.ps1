# Builds the C++ core's own tests with Visual Studio and compares them with tests/golden.txt.
param([string]$Root = (Resolve-Path "$PSScriptRoot\..\..").Path, [string]$Tools = 'C:\SDKs\tools')
$ErrorActionPreference = 'Continue'
$env:PATH = "$Tools\cmake-4.5.1-windows-x86_64\bin;$env:PATH"
Set-Location "$Root\source\GMProcGen_gml\extensions\GMProcGen\source"
cmake -S tests -B out\tests -G "Visual Studio 17 2022" -A x64 2>&1 | Select-Object -Last 3
cmake --build out\tests --config Release 2>&1 | Select-String -Pattern 'error|warning C|-> ' | Select-Object -First 40
$exe = Get-ChildItem out\tests -Recurse -Filter pg_test.exe | Select-Object -First 1
& $exe.FullName tests\golden.txt 2>&1 | Select-Object -Last 12
