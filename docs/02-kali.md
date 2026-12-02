# 02 · kali: analyst workstation

Kali sits on the LAN (10.10.10.0/24). It's where you run tools and view the Wazuh
and OPNsense web consoles.

## 1. Install

1. Make sure **fw01 is running** (Kali needs its DHCP + internet during install).
2. `.\scripts\Lab.ps1 start -Name kali`
3. Choose **Graphical install**. Hostname `kali`, domain `lab.local`.
4. Create your user and password. Partitioning: *Guided, use entire disk*, all in
   one partition.
5. Software selection: keep the defaults (Xfce + the standard tool set). Install
   GRUB to `/dev/sda`. Reboot, then remove the ISO from *Devices → Optical Drives*.

## 2. First boot

```bash
sudo apt update && sudo apt full-upgrade -y
sudo apt install -y virtualbox-guest-x11   # clipboard + window auto-resize
sudo reboot
```

Optional: *Devices → Shared Clipboard → Bidirectional* in the VM window.

## 3. Check your network

```bash
ip -br a                       # eth0 10.10.10.1xx/24
ip route                       # default via 10.10.10.1
ping -c2 10.10.20.1            # DMZ gateway reachable
```

Then open Firefox → `https://10.10.10.1` and finish the OPNsense wizard
(docs/01-firewall.md §3).

## 4. Workspace setup

```bash
mkdir -p ~/engagements          # one folder per exercise: scans, notes, screenshots
sudo msfdb init                 # Metasploit database (stores hosts/services)
```

Keep a notes file per exercise from the start — it saves a lot of time when you
write up the journal entries later.

Snapshot when powered off: `.\scripts\Lab.ps1 snapshot -Snapshot clean -Name kali`.

## Where to learn the tooling

This lab gives you a safe place to practise; these teach the techniques properly:
- Kali's own docs: https://www.kali.org/docs/
- TryHackMe beginner paths (free tier) and the OWASP WebGoat/Juice Shop guides
- OPNsense docs: https://docs.opnsense.org/
