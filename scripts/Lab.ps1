<#
.SYNOPSIS
    Day-to-day lab control: status, start, stop, snapshot, restore.

.EXAMPLE
    .\scripts\Lab.ps1 status
    .\scripts\Lab.ps1 start -Scenario blue        # fw01 + kali + msf2 + wazuh
    .\scripts\Lab.ps1 start -Name kali
    .\scripts\Lab.ps1 stop                       # stops every running lab VM
    .\scripts\Lab.ps1 snapshot -Snapshot clean   # all lab VMs must be powered off
    .\scripts\Lab.ps1 restore  -Snapshot clean -Name msf2
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory, Position = 0)]
    [ValidateSet('status', 'start', 'stop', 'snapshot', 'restore')]
    [string]$Action,
    [string[]]$Name,
    [string]$Scenario,
    [string]$Snapshot = 'clean'
)

. (Join-Path $PSScriptRoot 'LabCommon.ps1')

if ($Scenario) {
    if (-not $Config.Scenarios.ContainsKey($Scenario)) {
        throw "Unknown scenario '$Scenario'. Known: $($Config.Scenarios.Keys -join ', ')"
    }
    $Name = $Config.Scenarios[$Scenario]
}

# Only act on VMs that are both in the config and actually created.
$vms = Get-LabVms -Names $Name -IncludeOptional | Where-Object { Test-VmExists $_.Name }

function Wait-PoweredOff([string]$vmName, [int]$TimeoutSec) {
    $deadline = (Get-Date).AddSeconds($TimeoutSec)
    while ((Get-Date) -lt $deadline) {
        if ((Get-RunningVmNames) -notcontains $vmName) { return $true }
        Start-Sleep -Seconds 2
    }
    return $false
}

switch ($Action) {
    'status' {
        $running = @(Get-RunningVmNames)
        $usedMb = 0
        foreach ($vm in (Get-LabVms -IncludeOptional)) {
            $state = Get-VmState $vm.Name
            if ($running -contains $vm.Name) { $usedMb += $vm.MemoryMB }
            $color = switch ($state) { 'running' { 'Green' } 'not created' { 'DarkGray' } default { 'Gray' } }
            Write-Host ("  {0,-6} {1,-12} {2,5} MB  {3}" -f $vm.Name, $state, $vm.MemoryMB, $vm.Role) -ForegroundColor $color
        }
        Write-Host "`n  Lab RAM in use: $usedMb MB"
    }

    'start' {
        # Firewall first so the other VMs get DHCP leases.
        $ordered = @($vms | Where-Object Name -eq 'fw01') + @($vms | Where-Object Name -ne 'fw01')
        $running = @(Get-RunningVmNames)
        foreach ($vm in $ordered) {
            if ($running -contains $vm.Name) { Write-Host "  [skip] $($vm.Name) already running"; continue }
            $type = if ($vm.Headless) { 'headless' } else { 'gui' }
            Write-Host "  [start] $($vm.Name) ($type)"
            Invoke-VBox startvm $vm.Name --type $type | Out-Null
            if ($vm.Name -eq 'fw01' -and $ordered.Count -gt 1) { Start-Sleep -Seconds 20 }
        }
    }

    'stop' {
        $running = @(Get-RunningVmNames)
        $toStop = @($vms | Where-Object { $running -contains $_.Name })
        foreach ($vm in $toStop) {
            Write-Host "  [stop] $($vm.Name) (ACPI shutdown)"
            & $VBox controlvm $vm.Name acpipowerbutton | Out-Null
        }
        foreach ($vm in $toStop) {
            if (-not (Wait-PoweredOff $vm.Name 90)) {
                Write-Warning "$($vm.Name) ignored ACPI shutdown - powering off"
                Invoke-VBox controlvm $vm.Name poweroff | Out-Null
            }
        }
    }

    'snapshot' {
        $running = @(Get-RunningVmNames)
        foreach ($vm in $vms) {
            if ($running -contains $vm.Name) { Write-Warning "$($vm.Name) is running - stop it first for a consistent snapshot. Skipped."; continue }
            Write-Host "  [snap] $($vm.Name) -> '$Snapshot'"
            Invoke-VBox snapshot $vm.Name take $Snapshot --description "Taken $(Get-Date -Format 'yyyy-MM-dd HH:mm')" | Out-Null
        }
    }

    'restore' {
        $running = @(Get-RunningVmNames)
        foreach ($vm in $vms) {
            if ($running -contains $vm.Name) { Write-Warning "$($vm.Name) is running - stop it first. Skipped."; continue }
            Write-Host "  [restore] $($vm.Name) <- '$Snapshot'"
            Invoke-VBox snapshot $vm.Name restore $Snapshot | Out-Null
        }
    }
}
