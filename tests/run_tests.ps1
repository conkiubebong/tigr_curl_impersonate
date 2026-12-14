# Builds and runs the tests (Windows x64).
#
#   tests\run_tests.ps1 -Dll C:\path\to\libcurl-impersonate.dll [-Daomai daomai.exe]
#                       [-Modules <dir from `daomai install`> | -Checkouts E:\github] [-Online]
#
# -Online also runs tests/test_online.tg, which contacts public fingerprint echo services.
param(
    [string]$Dll = $env:CURL_IMPERSONATE_DLL,
    [string]$Daomai = $(if ($env:DAOMAI) { $env:DAOMAI } else { 'daomai' }),
    [string]$Modules = '',
    [string]$Checkouts = '',
    [switch]$Online
)
$ErrorActionPreference = 'Stop'
$repo = Split-Path $PSScriptRoot -Parent
if (-not $Dll -or -not (Test-Path $Dll)) { throw 'give -Dll <path to libcurl-impersonate.dll> or set CURL_IMPERSONATE_DLL' }
$env:CURL_IMPERSONATE_DLL = (Resolve-Path $Dll).Path

$paths = @('--path', $repo)
$names = 'url', 'json', 'cookie', 'charset', 'process'
# tigr_<name>, or tigr-<name> for a module installed before the rename.
function Find-Module([string]$root, [string]$name) {
    foreach ($folder in "tigr_$name", "tigr-$name") {
        $path = Join-Path $root $folder
        if (Test-Path $path) { return $path }
    }
    throw "tigr_$name not found under $root"
}
if ($Checkouts) { foreach ($n in $names) { $paths += '--path', (Find-Module $Checkouts $n) } }
else {
    if (-not $Modules) { $Modules = Join-Path $repo 'modules' }
    foreach ($n in $names) { $paths += '--path', (Find-Module $Modules $n) }
}

$out = Join-Path ([IO.Path]::GetTempPath()) 'curl_impersonate_tests'
New-Item -ItemType Directory -Force $out | Out-Null
$failed = 0
function Build-Program([string]$source, [string]$name) {
    $exe = Join-Path $out "$name.exe"
    & $Daomai build $source -o $exe @paths
    if ($LASTEXITCODE -ne 0) { throw "build failed: $source" }
    return $exe
}

$offline = Build-Program (Join-Path $PSScriptRoot 'test_offline.tg') 'test_offline'
$loading = Build-Program (Join-Path $PSScriptRoot 'test_loading.tg') 'test_loading'
foreach ($example in Get-ChildItem (Join-Path $PSScriptRoot '..\curl_impersonate\docs\examples') -Filter *.tg) {
    Build-Program $example.FullName $example.BaseName | Out-Null
}

$server = Start-Process powershell -PassThru -WindowStyle Hidden -ArgumentList '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$(Join-Path $PSScriptRoot 'test_server.ps1')`""
try {
    $ready = $false
    for ($i = 0; $i -lt 50 -and -not $ready; $i++) {
        Start-Sleep -Milliseconds 100
        try { (New-Object Net.Sockets.TcpClient('127.0.0.1', 18765)).Close(); $ready = $true } catch {}
    }
    if (-not $ready) { throw 'the test server did not start' }
    & $offline
    if ($LASTEXITCODE -ne 0) { $failed++ }
}
finally { Stop-Process -Id $server.Id -Force -ErrorAction SilentlyContinue }

& $loading
if ($LASTEXITCODE -ne 0) { $failed++ }

if ($Online) {
    $onlineExe = Build-Program (Join-Path $PSScriptRoot 'test_online.tg') 'test_online'
    & $onlineExe
    if ($LASTEXITCODE -ne 0) { $failed++ }
}
if ($failed -gt 0) { Write-Host "FAILED: $failed test program(s)"; exit 1 }
Write-Host 'all tests passed'
