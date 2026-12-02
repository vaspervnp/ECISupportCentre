# Builds the signed release bundle (.aab) for Google Play.
# Asks for the keystore password without echoing it and keeps it only in this process.
param(
    [string]$Keystore = (Join-Path $env:USERPROFILE 'keys\eci-upload.keystore'),
    [string]$Alias = 'upload'
)

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent

if (-not (Test-Path $Keystore)) { throw "Keystore not found: $Keystore" }

$secure = Read-Host 'Keystore password' -AsSecureString
$bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
try {
    $env:ECI_KEYSTORE_PASSWORD = [Runtime.InteropServices.Marshal]::PtrToStringAuto($bstr)
    dotnet publish (Join-Path $root 'src/EciSupportCentre.App') -f net10.0-android -c Release "-p:EciKeystore=$Keystore" "-p:EciKeyAlias=$Alias"
    if ($LASTEXITCODE -ne 0) { throw "dotnet publish failed with exit code $LASTEXITCODE" }
}
finally {
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
    Remove-Item Env:ECI_KEYSTORE_PASSWORD -ErrorAction SilentlyContinue
}

Get-ChildItem (Join-Path $root 'src/EciSupportCentre.App/bin/Release/net10.0-android/publish') -Filter '*-Signed.aab' |
    Select-Object Name, Length, LastWriteTime | Format-Table -AutoSize
