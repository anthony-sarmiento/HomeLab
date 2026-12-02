<#
.SYNOPSIS
    Creates the HomeLab VMs in VirtualBox from the files in .\isos.

.DESCRIPTION
    Safe to re-run: VMs that already exist are skipped, and VMs whose
    installer file has not been downloaded yet are skipped with a warning.

.EXAMPLE
    .\scripts\New-Lab.ps1 -CheckOnly          # show which downloads are found
    .\scripts\New-Lab.ps1                     # create all core VMs
    .\scripts\New-Lab.ps1 -IncludeOptional    # also create the Windows DC
    .\scripts\New-Lab.ps1 -Name kali,msf2     # create only these
#>
[CmdletBinding()]
param(
    [string[]]$Name,
    [switch]$IncludeOptional,
    [switch]$CheckOnly
)

. (Join-Path $PSScriptRoot 'LabCommon.ps1')

function Set-VmNics($vm) {
    $vbArgs = @('modifyvm', $vm.Name)
    for ($i = 0; $i -lt $vm.Nics.Count; $i++) {
        $n = $i + 1
        $net = $vm.Nics[$i]
        if ($net -eq 'nat') {
            $vbArgs += @("--nic$n", 'nat')
        } else {
            $vbArgs += @("--nic$n", 'intnet', "--intnet$n", $net)
        }
        $vbArgs += @("--cable-connected$n", 'on')
    }
    # Disable any leftover adapters (e.g. from an imported OVA)
    for ($n = $vm.Nics.Count + 1; $n -le 4; $n++) { $vbArgs += @("--nic$n", 'none') }
    Invoke-VBox $vbArgs | Out-Null
}

function New-IsoVm($vm, $src) {
    $vmPath = Join-Path $VmDir $vm.Name
    Invoke-VBox createvm --name $vm.Name --ostype $vm.OsType --groups $Config.VBoxGroup `
        --basefolder $VmDir --register | Out-Null

    $gfx = if ($vm.OsType -like 'Windows*') { 'vboxsvga' } else { 'vmsvga' }
    Invoke-VBox modifyvm $vm.Name --memory $vm.MemoryMB --cpus $vm.Cpus --ioapic on `
        --graphicscontroller $gfx --vram 64 --audio-enabled off `
        --boot1 dvd --boot2 disk --boot3 none --boot4 none | Out-Null
    Set-VmNics $vm

    $disk = Join-Path $vmPath "$($vm.Name).vdi"
    Invoke-VBox createmedium disk --filename $disk --size ($vm.DiskGB * 1024) --format VDI | Out-Null

    Invoke-VBox storagectl $vm.Name --name SATA --add sata --controller IntelAhci --portcount 2 | Out-Null
    Invoke-VBox storageattach $vm.Name --storagectl SATA --port 0 --device 0 --type hdd --medium $disk | Out-Null
    Invoke-VBox storageattach $vm.Name --storagectl SATA --port 1 --device 0 --type dvddrive --medium $src.FullName | Out-Null
}

function New-VmdkVm($vm, $src) {
    # Metasploitable 2 ships as a VMDK; copy it to a VDI so the download stays pristine.
    $vmPath = Join-Path $VmDir $vm.Name
    Invoke-VBox createvm --name $vm.Name --ostype $vm.OsType --groups $Config.VBoxGroup `
        --basefolder $VmDir --register | Out-Null
    Invoke-VBox modifyvm $vm.Name --memory $vm.MemoryMB --cpus $vm.Cpus --pae on `
        --graphicscontroller vmsvga --vram 16 --audio-enabled off --boot1 disk | Out-Null
    Set-VmNics $vm

    $disk = Join-Path $vmPath "$($vm.Name).vdi"
    Invoke-VBox clonemedium disk $src.FullName $disk --format VDI | Out-Null
    Invoke-VBox storagectl $vm.Name --name IDE --add ide --controller PIIX4 | Out-Null
    Invoke-VBox storageattach $vm.Name --storagectl IDE --port 0 --device 0 --type hdd --medium $disk | Out-Null
}

function New-OvaVm($vm, $src) {
    Invoke-VBox import $src.FullName --vsys 0 --vmname $vm.Name --memory $vm.MemoryMB `
        --cpus $vm.Cpus --basefolder $VmDir --group $Config.VBoxGroup | Out-Null
    Invoke-VBox modifyvm $vm.Name --graphicscontroller vmsvga --audio-enabled off | Out-Null
    Set-VmNics $vm
}

# ---------------------------------------------------------------------------

$targets = Get-LabVms -Names $Name -IncludeOptional:$IncludeOptional
New-Item -ItemType Directory -Force -Path $IsoDir, $VmDir | Out-Null

Write-Host "HomeLab  (VMs -> $VmDir)" -ForegroundColor Cyan
$created = @(); $missing = @()

foreach ($vm in $targets) {
    $src = Find-LabSource $vm.Source
    $exists = Test-VmExists $vm.Name

    if ($CheckOnly) {
        $status = if ($exists) { 'already created' } elseif ($src) { "ready: $($src.Name)" } else { "MISSING: isos\$($vm.Source)" }
        $color  = if ($exists -or $src) { 'Green' } else { 'Yellow' }
        Write-Host ("  {0,-6} {1}" -f $vm.Name, $status) -ForegroundColor $color
        continue
    }

    if ($exists) { Write-Host "  [skip] $($vm.Name) already exists"; continue }
    if (-not $src) {
        Write-Warning "$($vm.Name): no file matching '$($vm.Source)' in $IsoDir - see isos\README.md"
        $missing += $vm.Name
        continue
    }

    Write-Host "  [make] $($vm.Name) from $($src.Name) ..." -NoNewline
    try {
        switch ($vm.Kind) {
            'iso'  { New-IsoVm  $vm $src }
            'vmdk' { New-VmdkVm $vm $src }
            'ova'  { New-OvaVm  $vm $src }
            default { throw "Unknown Kind '$($vm.Kind)'" }
        }
        Write-Host ' done' -ForegroundColor Green
        $created += $vm.Name
    } catch {
        Write-Host ' FAILED' -ForegroundColor Red
        Write-Warning "$($vm.Name): $_"
        Write-Warning "Clean up a half-built VM with: .\scripts\Remove-Lab.ps1 -Name $($vm.Name)"
    }
}

if (-not $CheckOnly) {
    Write-Host ''
    if ($created) { Write-Host "Created: $($created -join ', ')" -ForegroundColor Green }
    if ($missing) { Write-Host "Waiting on downloads for: $($missing -join ', ')" -ForegroundColor Yellow }
    Write-Host 'Next: follow docs\01-firewall.md to install OPNsense first.'
}
