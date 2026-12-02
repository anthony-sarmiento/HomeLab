# 03 · Targets

## msf2: Metasploitable 2 (DMZ)

Metasploitable 2 is Rapid7's intentionally vulnerable training server. The script
already copied its disk, so there's nothing to install.

1. `.\scripts\Lab.ps1 start -Name msf2` (headless; open its window from the
   VirtualBox Manager → *Show* if you want the console).
2. Log in on the console with the default lab credentials printed in Rapid7's
   Metasploitable 2 documentation.
3. `ifconfig eth0` — it should have a `10.10.20.1xx` address from fw01.
   If not: `sudo dhclient eth0`.
4. Run the DMZ segmentation checks from docs/01-firewall.md §4.
5. Power off (`sudo poweroff`) and snapshot:
   `.\scripts\Lab.ps1 snapshot -Snapshot clean -Name msf2`

You'll change this box a lot during exercises.
`.\scripts\Lab.ps1 restore -Snapshot clean -Name msf2` returns it to a known-good
state in seconds.

> ⚠️ Never attach msf2 to a NAT or bridged adapter, and never port-forward to it.
> It is deliberately insecure and must stay on the isolated DMZ network only.

### Adding more targets later

Any vulnerable training VM (VulnHub images, OWASP Juice Shop in a small Linux VM,
etc.) can go in the DMZ: add an entry to `VMs` in `lab.config.psd1` with
`Nics = @('lab-dmz')` and run `New-Lab.ps1 -Name <newvm>`.

---

## dc01: Windows Server 2022 domain controller (optional)

Created only with `.\scripts\New-Lab.ps1 -IncludeOptional`. It runs on the LAN,
because a domain controller is internal infrastructure.

### Install Windows

1. `.\scripts\Lab.ps1 start -Name dc01`, then press a key when asked to boot from CD.
2. Choose **Windows Server 2022 Standard Evaluation (Desktop Experience)**.
3. *Custom: Install Windows only*, select the 60 GB disk, install.
4. Set the local Administrator password. Then *Devices → Insert Guest Additions
   CD image*, run `VBoxWindowsAdditions.exe` from the CD, and reboot.

### Static IP + promote to a DC (PowerShell as Administrator, inside dc01)

```powershell
Rename-Computer -NewName dc01 -Restart
```

After the reboot:

```powershell
$if = (Get-NetAdapter | Where-Object Status -eq 'Up' | Select-Object -First 1).Name
New-NetIPAddress -InterfaceAlias $if -IPAddress 10.10.10.10 -PrefixLength 24 -DefaultGateway 10.10.10.1
Set-DnsClientServerAddress -InterfaceAlias $if -ServerAddresses 127.0.0.1,10.10.10.1

Install-WindowsFeature AD-Domain-Services -IncludeManagementTools
Install-ADDSForest -DomainName lab.local -DomainNetbiosName LAB -InstallDns
# prompts for a DSRM password, then reboots
```

10.10.10.10 is outside fw01's DHCP range (100–200), so it won't collide.

### Populate the domain

Log in as `LAB\Administrator` and create a few ordinary users so you have a
realistic directory to work with:

```powershell
New-ADOrganizationalUnit -Name LabUsers
$ou = "OU=LabUsers,DC=lab,DC=local"
'alice','bob','carol' | ForEach-Object {
    New-ADUser -Name $_ -SamAccountName $_ -Path $ou -Enabled $true `
        -AccountPassword (Read-Host -AsSecureString "Password for $_")
}
```

For the blue-team AD exercise you'll also want Sysmon and a Wazuh agent on dc01 —
see docs/04-wazuh.md §5.

Snapshot once it's a working DC: `.\scripts\Lab.ps1 snapshot -Snapshot clean -Name dc01`.

> The evaluation licence lasts 180 days (`slmgr /dlv` shows days remaining).
> Restoring the `clean` snapshot returns the machine to its initial state.
