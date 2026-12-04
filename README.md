# Cybersecurity HomeLab (VirtualBox)

A small, isolated attack-and-defend lab that runs entirely on one Windows PC using
VirtualBox. You attack deliberately vulnerable machines from Kali. An OPNsense
firewall segments the network, and Wazuh (a SIEM) watches what happens. An optional
Windows Server domain controller adds Active Directory practice.

Config-driven PowerShell scripts build and manage the VMs; ordered guides walk the
OS installs and a set of exercises; a journal template turns lab work into resume
evidence. The VMs themselves aren't tracked in git — you download the installers
yourself (see [isos/README.md](isos/README.md)) and the scripts build everything
locally.

```powershell
git clone https://github.com/anthony-sarmiento/HomeLab.git
cd HomeLab
```

## Architecture

```
                     Internet (via VirtualBox NAT)
                                 │  WAN 10.0.2.15 (DHCP)
                        ┌────────┴────────┐
                        │   fw01          │  OPNsense firewall / router
                        │   + Suricata IDS│  syslog ─► wazuh
                        └───┬─────────┬───┘
            LAN 10.10.10.1  │         │  DMZ 10.10.20.1
       ┌────────────────────┘         └─────────────────────┐
  lab-lan (intnet) 10.10.10.0/24                lab-dmz (intnet) 10.10.20.0/24
   ├─ kali    attacker workstation               └─ msf2   Metasploitable 2
   ├─ wazuh   SIEM / XDR (dashboard: https)                (no internet, can't
   └─ dc01    Windows Server AD DC (optional)               reach the LAN)
```

| VM    | Role                              | RAM    | Network            |
|-------|-----------------------------------|--------|--------------------|
| fw01  | OPNsense firewall, DHCP, IDS      | 1 GB   | NAT + LAN + DMZ    |
| kali  | Attacker / analyst workstation    | 3 GB   | LAN                |
| msf2  | Metasploitable 2 (vulnerable)     | 0.5 GB | DMZ                |
| wazuh | Wazuh SIEM (official OVA)         | 4 GB   | LAN                |
| dc01  | Windows Server 2022 eval, AD DC   | 3 GB   | LAN *(optional)*   |

All lab networks are VirtualBox **internal networks**. They have no path to your
home Wi-Fi/LAN. The only way out is through fw01's NAT adapter, and fw01 blocks the
DMZ from using it.

**Your PC has 16 GB RAM**, so don't run everything at once. Use scenarios:

| Scenario | VMs                        | RAM     | Use it for                       |
|----------|----------------------------|---------|----------------------------------|
| `core`   | fw01, kali, msf2           | ~4.5 GB | Recon & exploitation practice    |
| `blue`   | fw01, kali, msf2, wazuh    | ~8.5 GB | Attack + detect in the SIEM      |
| `ad`     | fw01, kali, dc01           | ~7 GB   | Active Directory attacks         |

## Quick start

All commands run from this folder in PowerShell. If scripts are blocked, prefix
each with `powershell -ExecutionPolicy Bypass -File`.

1. **Download the installers** into `isos\` using [isos/README.md](isos/README.md).
2. **Check what's found:**
   ```powershell
   .\scripts\New-Lab.ps1 -CheckOnly
   ```
3. **Create the VMs** (anything not downloaded yet is skipped; re-run later):
   ```powershell
   .\scripts\New-Lab.ps1
   ```
   Add `-IncludeOptional` to also build the Windows DC.
4. **Build each VM, in order:**
   1. [docs/01-firewall.md](docs/01-firewall.md): OPNsense (do this first; it provides DHCP)
   2. [docs/02-kali.md](docs/02-kali.md): Kali attacker
   3. [docs/03-targets.md](docs/03-targets.md): Metasploitable 2 (+ Windows DC)
   4. [docs/04-wazuh.md](docs/04-wazuh.md): Wazuh SIEM + log sources
5. **Snapshot the clean state** (with VMs powered off):
   ```powershell
   .\scripts\Lab.ps1 snapshot -Snapshot clean
   ```
6. **Do the exercises** in [docs/05-exercises.md](docs/05-exercises.md) and record
   each one with [journal/TEMPLATE.md](journal/TEMPLATE.md).

## Daily use

```powershell
.\scripts\Lab.ps1 status                       # what's built / running, RAM in use
.\scripts\Lab.ps1 start -Scenario blue         # fw01 boots first, then the rest
.\scripts\Lab.ps1 stop                         # graceful shutdown of all lab VMs
.\scripts\Lab.ps1 restore -Snapshot clean -Name msf2   # reset a target you broke
.\scripts\Remove-Lab.ps1 -Name msf2            # delete a VM + its disk (asks first)
```

Settings (RAM, CPUs, disk sizes, file name patterns, scenarios) live in
[lab.config.psd1](lab.config.psd1).

## Folder layout

```
HomeLab/
├─ lab.config.psd1      VM definitions, networks, scenarios
├─ scripts/             New-Lab, Lab (start/stop/snapshot), Remove-Lab
├─ isos/                your downloads go here (git-ignored)
├─ vms/                 VM disks created by the scripts (git-ignored)
├─ docs/                build guides + exercises
└─ journal/             write-ups of what you did = resume evidence
```

## Rules of the lab

- **Only attack machines inside this lab.** Scanning or exploiting anything you
  don't own or have written permission to test is illegal.
- **Never** give Metasploitable a bridged or NAT adapter or port-forward to it. It is
  trivially exploitable.
- Keep the Windows eval and Kali updated through fw01. Don't reuse real passwords
  anywhere in the lab.

## Performance note: Hyper-V

Hyper-V is active on this PC (it's used by WSL2, Docker Desktop, Windows Sandbox
and Memory Integrity). VirtualBox still works on top of it, but VMs run noticeably
slower and you'll see a green turtle icon in the VM status bar. Slow is fine to
start with. If it bothers you, look up "disable hypervisorlaunchtype" and decide
whether you can give up those features. It's your call; the lab works either way.

## Turning this into resume material

See [docs/06-resume.md](docs/06-resume.md).

## License

Released under the [MIT License](LICENSE) — free to use, copy, and adapt.
