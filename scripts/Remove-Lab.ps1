<#
.SYNOPSIS
    Deletes lab VMs AND their disks. Only touches VMs defined in lab.config.psd1.

.EXAMPLE
    .\scripts\Remove-Lab.ps1 -Name msf2     # asks for confirmation
    .\scripts\Remove-Lab.ps1 -All -Force    # everything, no prompt
#>
[CmdletBinding()]
param(
    [string[]]$Name,
    [switch]$All,
    [switch]$Force
)

. (Join-Path $PSScriptRoot 'LabCommon.ps1')

if (-not $Name -and -not $All) { throw 'Specify -Name <vm> or -All.' }
$names = if ($All) { $null } else { $Name }
$vms = @(Get-LabVms -Names $names -IncludeOptional | Where-Object { Test-VmExists $_.Name })

if (-not $vms) { Write-Host 'Nothing to remove.'; return }

Write-Host "This permanently deletes these VMs and their disks (including snapshots):" -ForegroundColor Yellow
$vms | ForEach-Object { Write-Host "  - $($_.Name)" }
if (-not $Force) {
    $answer = Read-Host 'Type DELETE to continue'
    if ($answer -cne 'DELETE') { Write-Host 'Cancelled.'; return }
}

$running = @(Get-RunningVmNames)
foreach ($vm in $vms) {
    if ($running -contains $vm.Name) { Invoke-VBox controlvm $vm.Name poweroff | Out-Null; Start-Sleep -Seconds 3 }
    Invoke-VBox unregistervm $vm.Name --delete | Out-Null
    Write-Host "  [removed] $($vm.Name)"
}
