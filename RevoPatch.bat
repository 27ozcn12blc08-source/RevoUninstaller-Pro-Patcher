@echo off
setlocal
title RevoPatch
color 0F
cls
cd /d "%~dp0"
net session >nul 2>&1
if errorlevel 1 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)
set "PS1=%TEMP%\revo_lic.ps1"
>"%PS1%" echo $ErrorActionPreference = 'Stop'
>>"%PS1%" echo $exe = ''
>>"%PS1%" echo $keys = @('HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*','HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*')
>>"%PS1%" echo foreach ($k in $keys) {
>>"%PS1%" echo     $found = $null
>>"%PS1%" echo     $apps = Get-ItemProperty $k -ErrorAction SilentlyContinue
>>"%PS1%" echo     foreach ($a in $apps) {
>>"%PS1%" echo         if ($a.DisplayName -like '*Revo Uninstaller Pro*') { $found = $a; break }
>>"%PS1%" echo     }
>>"%PS1%" echo     if ($null -ne $found -and $found.InstallLocation) {
>>"%PS1%" echo         $cand = Join-Path $found.InstallLocation 'ruplp.exe'
>>"%PS1%" echo         if (Test-Path $cand) { $exe = $cand; break }
>>"%PS1%" echo     }
>>"%PS1%" echo }
>>"%PS1%" echo if ($exe -eq '') {
>>"%PS1%" echo     $disks = Get-WmiObject -Class Win32_LogicalDisk -Filter 'DriveType=3' -ErrorAction SilentlyContinue
>>"%PS1%" echo     foreach ($d in $disks) {
>>"%PS1%" echo         $root = $d.DeviceID + '\'
>>"%PS1%" echo         Write-Host ('taraniyor: ' + $root)
>>"%PS1%" echo         $hits = Get-ChildItem -Path $root -Filter 'ruplp.exe' -Recurse -ErrorAction SilentlyContinue
>>"%PS1%" echo         foreach ($f in $hits) {
>>"%PS1%" echo             $main = Join-Path $f.DirectoryName 'RevoUninPro.exe'
>>"%PS1%" echo             if (Test-Path $main) { $exe = $f.FullName; break }
>>"%PS1%" echo         }
>>"%PS1%" echo         if ($exe -eq '') {
>>"%PS1%" echo             foreach ($f in $hits) { $exe = $f.FullName; break }
>>"%PS1%" echo         }
>>"%PS1%" echo         if ($exe -ne '') { break }
>>"%PS1%" echo     }
>>"%PS1%" echo }
>>"%PS1%" echo Write-Host ('hedef: ' + $exe)
>>"%PS1%" echo if (-not (Test-Path $exe)) { Write-Host 'ruplp.exe bulunamadi'; exit 1 }
>>"%PS1%" echo foreach ($n in @('RevoUninPro','ruplp','RevoAppBar')) {
>>"%PS1%" echo     $pr = Get-Process -Name $n -ErrorAction SilentlyContinue
>>"%PS1%" echo     if ($null -ne $pr) { Stop-Process -InputObject $pr -Force -ErrorAction SilentlyContinue }
>>"%PS1%" echo }
>>"%PS1%" echo Start-Sleep -Milliseconds 800
>>"%PS1%" echo $bytes = [System.IO.File]::ReadAllBytes($exe)
>>"%PS1%" echo $orig = [byte[]](0x53,0x56,0x8B,0xD8,0x33,0xF6,0xDD,0x43,0x28,0xD8,0x1D,0x14,0x4A,0x81,0x00,0x9B)
>>"%PS1%" echo $patched = [byte[]](0xB8,0xFF,0xFF,0xFF,0xFF,0xC3,0xDD,0x43,0x28,0xD8,0x1D,0x14,0x4A,0x81,0x00,0x9B)
>>"%PS1%" echo function Find-Bytes($data, $needle) {
>>"%PS1%" echo     $limit = $data.Length - $needle.Length
>>"%PS1%" echo     for ($i = 0; $i -le $limit; $i++) {
>>"%PS1%" echo         $hit = $true
>>"%PS1%" echo         for ($j = 0; $j -lt $needle.Length; $j++) {
>>"%PS1%" echo             if ($data[$i + $j] -ne $needle[$j]) { $hit = $false; break }
>>"%PS1%" echo         }
>>"%PS1%" echo         if ($hit) { return $i }
>>"%PS1%" echo     }
>>"%PS1%" echo     return -1
>>"%PS1%" echo }
>>"%PS1%" echo $pos = Find-Bytes $bytes $patched
>>"%PS1%" echo if ($pos -ge 0) { Write-Host 'zaten yamali'; exit 0 }
>>"%PS1%" echo $pos = Find-Bytes $bytes $orig
>>"%PS1%" echo if ($pos -lt 0) { Write-Host 'desteklenmeyen surum'; exit 2 }
>>"%PS1%" echo $bak = $exe + '.bak'
>>"%PS1%" echo if (-not (Test-Path $bak)) { Copy-Item -Path $exe -Destination $bak -Force }
>>"%PS1%" echo $pb = [byte[]](0xB8,0xFF,0xFF,0xFF,0xFF,0xC3)
>>"%PS1%" echo [Array]::Copy($pb,0,$bytes,$pos,6)
>>"%PS1%" echo [System.IO.File]::WriteAllBytes($exe,$bytes)
>>"%PS1%" echo Write-Host ('yamalandi: ' + $exe)
>>"%PS1%" echo Write-Host 'islem tamam'
>>"%PS1%" echo Start-Process -FilePath (Join-Path (Split-Path $exe) 'RevoUninPro.exe')
>>"%PS1%" echo exit 0
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS1%"
del "%PS1%" >nul 2>&1
echo.
pause
