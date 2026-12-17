# Compile the existing stub without creating a loadable mod.
$ErrorActionPreference = "Stop"
$ndk = if (Test-Path ndkpath.txt) { (Get-Content ndkpath.txt -Raw).Trim() } else { $env:ANDROID_NDK_HOME }
if (-not $ndk) { throw "Run qpm2 ndk resolve or set ANDROID_NDK_HOME" }

$hostTag = if ($IsWindows) { "windows-x86_64" } elseif ($IsMacOS) { "darwin-x86_64" } else { "linux-x86_64" }
$clang = Join-Path $ndk "toolchains/llvm/prebuilt/$hostTag/bin/clang++"
$toolchain = Get-Content toolchain.json -Raw | ConvertFrom-Json
$flags = @("--target=aarch64-linux-android24", "-std=c++23", "-fsyntax-only", "-DANDROID", "-DUNITY_6", "-DUNITY_6_3", "-fdeclspec", '-DMOD_ID="autohooks"')
$flags += "-I$($toolchain.includeDir)"
$flags += $toolchain.compileOptions.cppFlags
foreach ($include in $toolchain.compileOptions.includePaths) { $flags += "-I$include" }
foreach ($include in $toolchain.compileOptions.systemIncludes) { $flags += @("-isystem", $include) }
& $clang @flags src/main.cpp
exit $LASTEXITCODE
