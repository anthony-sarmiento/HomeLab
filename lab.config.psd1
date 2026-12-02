@{
    # ---------------------------------------------------------------------------
    # HomeLab configuration. Edit values here; the scripts read this file.
    # Paths are relative to the HomeLab folder unless absolute.
    # ---------------------------------------------------------------------------

    VBoxManage   = 'C:\Program Files\Oracle\VirtualBox\VBoxManage.exe'
    IsoFolder    = 'isos'          # put downloaded ISOs / OVAs / VMDKs here
    VmFolder     = 'vms'           # where VM disks and settings are stored
    VBoxGroup    = '/HomeLab'      # group shown in the VirtualBox Manager

    # Internal networks (VirtualBox "intnet" - no route to your home LAN)
    #   lab-lan  10.10.10.0/24   trusted lab network (Kali, Wazuh, DC)
    #   lab-dmz  10.10.20.0/24   vulnerable targets, isolated by the firewall

    # Which VMs to start together (Lab.ps1 start -Scenario <name>). 16 GB host -> keep running total <= ~10 GB.
    Scenarios = @{
        core = @('fw01', 'kali', 'msf2')                 # ~4.5 GB  attack practice
        blue = @('fw01', 'kali', 'msf2', 'wazuh')        # ~8.5 GB  attack + detect
        ad   = @('fw01', 'kali', 'dc01')                 # ~7 GB    Active Directory
    }

    VMs = @(
        @{
            Name     = 'fw01'
            Role     = 'OPNsense firewall / router (WAN=NAT, LAN, DMZ)'
            Kind     = 'iso'
            Source   = 'OPNsense-*-dvd-amd64.iso'
            OsType   = 'FreeBSD_64'
            MemoryMB = 1024
            Cpus     = 2
            DiskGB   = 20
            Nics     = @('nat', 'lab-lan', 'lab-dmz')
            Headless = $false   # needs the console for first-time install
            Optional = $false
        }
        @{
            Name     = 'kali'
            Role     = 'Attacker workstation'
            Kind     = 'iso'
            Source   = 'kali-linux-*-installer-amd64.iso'
            OsType   = 'Debian_64'
            MemoryMB = 3072
            Cpus     = 2
            DiskGB   = 60
            Nics     = @('lab-lan')
            Headless = $false
            Optional = $false
        }
        @{
            Name     = 'msf2'
            Role     = 'Metasploitable 2 - intentionally vulnerable target (DMZ)'
            Kind     = 'vmdk'
            Source   = 'Metasploitable.vmdk'
            OsType   = 'Ubuntu'      # 32-bit guest
            MemoryMB = 512
            Cpus     = 1
            Nics     = @('lab-dmz')
            Headless = $true
            Optional = $false
        }
        @{
            Name     = 'wazuh'
            Role     = 'Wazuh SIEM / XDR (official OVA)'
            Kind     = 'ova'
            Source   = 'wazuh-*.ova'
            MemoryMB = 4096          # Wazuh recommends 8 GB; 4 GB is fine for a small lab
            Cpus     = 2
            Nics     = @('lab-lan')
            Headless = $true
            Optional = $false
        }
        @{
            Name     = 'dc01'
            Role     = 'Windows Server 2022 (eval) domain controller'
            Kind     = 'iso'
            Source   = '*SERVER_EVAL*x64*.iso'
            OsType   = 'Windows2022_64'
            MemoryMB = 3072
            Cpus     = 2
            DiskGB   = 60
            Nics     = @('lab-lan')
            Headless = $false
            Optional = $true         # created only with -IncludeOptional
        }
    )
}
