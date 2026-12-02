# Shared helpers - dot-sourced by the other lab scripts.

$ErrorActionPreference = 'Stop'
$LabRoot = Split-Path -Parent $PSScriptRoot

function Resolve-LabPath([string]$Path) {
    if ([System.IO.Path]::IsPathRooted($Path)) { return $Path }
    return (Join-Path $LabRoot $Path)
}

$Config = Import-PowerShellDataFile (Join-Path $LabRoot 'lab.config.psd1')
$VBox   = $Config.VBoxManage
if (-not (Test-Path $VBox)) {
    throw "VBoxManage not found at '$VBox'. Install VirtualBox or fix VBoxManage in lab.config.psd1."
}
$IsoDir = Resolve-LabPath $Config.IsoFolder
$VmDir  = Resolve-LabPath $Config.VmFolder

function Invoke-VBox {
    # Runs VBoxManage with the given arguments and throws on a non-zero exit code.
    # Deliberately has no param() block so '--flags' land in $args untouched.
    $Arguments = @($args | ForEach-Object { $_ })   # flattens splatted arrays
    $out = & $VBox @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "VBoxManage $($Arguments -join ' ') failed (exit $LASTEXITCODE)"
    }
    return $out
}

function Get-RegisteredVmNames {
    # Parses 'VBoxManage list vms' -> names. Inaccessible VMs are ignored.
    & $VBox list vms | ForEach-Object {
        if ($_ -match '^"(.+)" \{') { $Matches[1] }
    }
}

function Get-RunningVmNames {
    & $VBox list runningvms | ForEach-Object {
        if ($_ -match '^"(.+)" \{') { $Matches[1] }
    }
}

function Test-VmExists([string]$Name) {
    return (@(Get-RegisteredVmNames) -contains $Name)
}

function Get-VmState([string]$Name) {
    if (-not (Test-VmExists $Name)) { return 'not created' }
    $info = & $VBox showvminfo $Name --machinereadable
    $line = $info | Where-Object { $_ -like 'VMState=*' } | Select-Object -First 1
    if ($line) { return ($line -replace '^VMState="?([^"]*)"?$', '$1') }
    return 'unknown'
}

function Find-LabSource([string]$Pattern) {
    # Newest file under the iso folder (recursive) matching the pattern.
    if (-not (Test-Path $IsoDir)) { return $null }
    Get-ChildItem -Path $IsoDir -Recurse -File -Filter $Pattern -ErrorAction SilentlyContinue |
        Sort-Object LastWriteTime -Descending | Select-Object -First 1
}

function Get-LabVms {
    param([string[]]$Names, [switch]$IncludeOptional)
    $vms = $Config.VMs
    if ($Names) {
        $unknown = $Names | Where-Object { $_ -notin $vms.Name }
        if ($unknown) { throw "Unknown VM name(s): $($unknown -join ', '). Known: $($vms.Name -join ', ')" }
        return @($vms | Where-Object { $_.Name -in $Names })
    }
    return @($vms | Where-Object { $IncludeOptional -or -not $_.Optional })
}
