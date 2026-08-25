<#
.SYNOPSIS
    Builds and signs the 7-Zip++ sparse MSIX package for the Windows 11 menu.

.DESCRIPTION
    Produces two files in installer\out:

      7-Zip++.msix   the sparse package Explorer registers
      7-Zip++.cer    the public certificate the installer must trust

    A sideloaded MSIX has to be signed by a certificate the machine trusts, so
    this script creates a self-signed code-signing certificate (subject
    CN=K-CORP, matching the Publisher in AppxManifest.xml) and reuses it on
    later runs. The private key stays in the developer's store and in
    installer\out\7-Zip++.pfx; only the .cer is shipped, and the installer puts
    it in LocalMachine\TrustedPeople, which is the documented sideloading store.

    Run this before compiling the Inno Setup script.
#>
[CmdletBinding()]
param(
    # Password protecting the exported .pfx. Only used locally at build time.
    [string]$PfxPassword = '7ZipPlusPlus-build',
    [switch]$ForceNewCertificate
)

$ErrorActionPreference = 'Stop'

$root      = Split-Path -Parent $MyInvocation.MyCommand.Path
$msixSrc   = Join-Path $root 'msix'
$outDir    = Join-Path $root 'out'
$stageDir  = Join-Path $root 'obj\msix'
$msixPath  = Join-Path $outDir '7-Zip++.msix'
$cerPath   = Join-Path $outDir '7-Zip++.cer'
$pfxPath   = Join-Path $outDir '7-Zip++.pfx'

$subject = 'CN=K-CORP'
$friendly = '7-Zip++ sparse package signing (K-CORP)'

# ---------------------------------------------------------------------------
# Locate the Windows SDK tools.
# ---------------------------------------------------------------------------
function Find-SdkTool([string]$name) {
    $roots = @(
        "${env:ProgramFiles(x86)}\Windows Kits\10\bin",
        "$env:ProgramFiles\Windows Kits\10\bin"
    ) | Where-Object { Test-Path $_ }

    $found = foreach ($r in $roots) {
        Get-ChildItem -Path $r -Filter $name -Recurse -ErrorAction SilentlyContinue |
            Where-Object { $_.DirectoryName -match '\\(x64|x86)$' }
    }

    $best = $found | Sort-Object { $_.DirectoryName } -Descending | Select-Object -First 1
    if (-not $best) { throw "Could not find $name in the Windows SDK." }
    return $best.FullName
}

$makeappx = Find-SdkTool 'makeappx.exe'
$signtool = Find-SdkTool 'signtool.exe'
Write-Host "makeappx: $makeappx"
Write-Host "signtool: $signtool"

New-Item -ItemType Directory -Force -Path $outDir | Out-Null
if (Test-Path $stageDir) { Remove-Item -Recurse -Force $stageDir }
New-Item -ItemType Directory -Force -Path $stageDir | Out-Null

# ---------------------------------------------------------------------------
# Certificate.
# ---------------------------------------------------------------------------
if ($ForceNewCertificate -and (Test-Path $pfxPath)) {
    Remove-Item -Force $pfxPath, $cerPath -ErrorAction SilentlyContinue
}

if (Test-Path $pfxPath) {
    Write-Host "Reusing existing signing certificate: $pfxPath"
} else {
    Write-Host "Creating a self-signed signing certificate ($subject)..."
    $cert = New-SelfSignedCertificate `
        -Type Custom `
        -Subject $subject `
        -FriendlyName $friendly `
        -KeyUsage DigitalSignature `
        -CertStoreLocation 'Cert:\CurrentUser\My' `
        -TextExtension @('2.5.29.37={text}1.3.6.1.5.5.7.3.3', '2.5.29.19={text}Subject Type:End Entity') `
        -NotAfter (Get-Date).AddYears(10)

    $securePwd = ConvertTo-SecureString -String $PfxPassword -Force -AsPlainText
    Export-PfxCertificate -Cert $cert -FilePath $pfxPath -Password $securePwd | Out-Null
    Export-Certificate  -Cert $cert -FilePath $cerPath -Type CERT | Out-Null
    Write-Host "  private key -> $pfxPath"
    Write-Host "  public cert -> $cerPath"
}

if (-not (Test-Path $cerPath)) {
    throw "The public certificate $cerPath is missing; re-run with -ForceNewCertificate."
}

# ---------------------------------------------------------------------------
# Stage and pack.
# ---------------------------------------------------------------------------
Copy-Item -Path (Join-Path $msixSrc 'AppxManifest.xml') -Destination $stageDir
Copy-Item -Path (Join-Path $msixSrc 'Assets') -Destination $stageDir -Recurse

if (Test-Path $msixPath) { Remove-Item -Force $msixPath }

Write-Host "Packing $msixPath ..."
& $makeappx pack /d $stageDir /p $msixPath /nv /o
if ($LASTEXITCODE -ne 0) { throw "makeappx failed with exit code $LASTEXITCODE." }

Write-Host "Signing ..."
& $signtool sign /fd SHA256 /a /f $pfxPath /p $PfxPassword $msixPath
if ($LASTEXITCODE -ne 0) { throw "signtool failed with exit code $LASTEXITCODE." }

Write-Host ""
Write-Host "Sparse package ready:"
Write-Host "  $msixPath"
Write-Host "  $cerPath"
