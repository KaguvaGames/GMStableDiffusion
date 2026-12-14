# Builds GMStableDiffusion.dll (processor + Vulkan) with CMake and Visual Studio 2022 and puts it in the extension folder.
#     powershell -ExecutionPolicy Bypass -File tools\windows\build.ps1 [-Bench] [-Jobs 4]
# Needs Git for Windows (bash, patch), Python 3 (only to build glslc: -Python <python.exe>), CMake and Ninja; no Vulkan SDK.
param([string]$Root = (Resolve-Path "$PSScriptRoot\..\..").Path, [string]$Tools = 'C:\SDKs\tools', [string]$Out = 'C:\gmx\gmsd\b', [string]$Python = 'python', [int]$Jobs = 4, [switch]$Bench)
$ErrorActionPreference = 'Continue'
$vs = & "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -latest -products * -property installationPath
cmd /c "`"$vs\VC\Auxiliary\Build\vcvars64.bat`" > nul && set" | ForEach-Object { if ($_ -match '^([^=]+)=(.*)$') { Set-Item "env:$($matches[1])" $matches[2] } }
$env:PATH = "$Tools\cmake-4.5.1-windows-x86_64\bin;$Tools\ninja;$env:PATH"
$bash = @("$env:ProgramFiles\Git\bin\bash.exe", 'bash.exe') | Where-Object { Get-Command $_ -ErrorAction SilentlyContinue } | Select-Object -First 1
Set-Location $Root
& $bash tools/fetch_sdcpp.sh 2>&1 | Select-Object -Last 6
(Get-Process -Id $PID).PriorityClass = 'BelowNormal'
$glslc = "$Out\glslc\shaderc\glslc\glslc.exe"
if (-not (Test-Path $glslc)) {
    '== glslc'
    $py = (Get-Command $Python).Source -replace '\\','/'
    cmake -S tools\glslc -B "$Out\glslc" -G Ninja -DCMAKE_BUILD_TYPE=Release "-DPython_EXECUTABLE=$py" "-DPython3_EXECUTABLE=$py" 2>&1 | Select-Object -Last 3
    cmake --build "$Out\glslc" --target glslc_exe -j $Jobs 2>&1 | Select-Object -Last 3
}
if (-not (Test-Path $glslc)) { 'GLSLC BUILD FAILED'; exit 1 }
$env:GLSLC = $glslc
'== extension'
# a short build path: Windows stops at 260 characters and ggml's shader names are long
$src = "$Root\source\GMStableDiffusion_gml\extensions\GMStableDiffusion\source"
$b = if ($Bench) { 'ON' } else { 'OFF' }
cmake -S $src -B "$Out\win" -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_MSVC_RUNTIME_LIBRARY=MultiThreadedDLL "-DGMSD_BENCH=$b" "-DVulkan_GLSLC_EXECUTABLE=$($glslc -replace '\\','/')" 2>&1 | Out-File "$Out\configure.log"
Get-Content "$Out\configure.log" -Tail 4
cmake --build "$Out\win" -j $Jobs 2>&1 | Out-File "$Out\build.log"
Select-String -Path "$Out\build.log" -Pattern 'error|warning C.*src\\native|FAILED' | ForEach-Object { $_.Line } | Select-Object -First 40
Get-Content "$Out\build.log" -Tail 2
Get-ChildItem "$src\..\*.dll" | Select-Object Name, Length, LastWriteTime | Format-Table -AutoSize | Out-String
