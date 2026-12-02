# 01 · fw01: OPNsense firewall

fw01 is the lab's router, DHCP server, firewall and (later) IDS. Build it first —
the other VMs get their IP addresses from it.

| Adapter | VirtualBox network | OPNsense interface | Address |
|---------|--------------------|--------------------|---------|
| 1       | NAT                | WAN (`em0`)        | DHCP (10.0.2.15) |
| 2       | intnet `lab-lan`   | LAN (`em1`)        | 10.10.10.1/24 |
| 3       | intnet `lab-dmz`   | OPT1 → DMZ (`em2`) | 10.10.20.1/24 |

## 1. Install

1. `.\scripts\Lab.ps1 start -Name fw01`. A console window opens and the ISO boots
   into a live system.
2. At the login prompt, log in as **`installer`** / **`opnsense`**.
3. Pick your keymap, then **Install (UFS)**. Select the 20 GB disk and confirm.
4. Set a root password when asked (store it in a password manager).
5. Choose **Complete Install → Reboot**. While it reboots, remove the ISO
   (VM window → Devices → Optical Drives → Remove disk) so it boots from disk.

## 2. Assign interfaces (console)

After boot, log in as `root`.

1. Option **1) Assign interfaces**. LAGGs: no. VLANs: no.
   WAN = `em0`, LAN = `em1`, Optional 1 = `em2`. Confirm.
2. Option **2) Set interface IP address**:
   - **LAN**: IPv4 `10.10.10.1`, subnet bits `24`, no upstream gateway, no IPv6.
     **Enable DHCP server: yes**, range `10.10.10.100`–`10.10.10.200`. When asked
     to revert to HTTP, answer **no** (keep HTTPS).
   - Run option 2 again for **OPT1**: IPv4 `10.10.20.1`, bits `24`, no gateway,
     **DHCP yes**, range `10.10.20.100`–`10.10.20.200`.

## 3. Web GUI (from Kali, once it's built)

Browse to `https://10.10.10.1` from Kali, log in as `root`, and finish the setup
wizard (hostname `fw01`, domain `lab.local`, keep DNS defaults). Then:

1. **Interfaces → [OPT1]**: tick *Enable*, set the description to **DMZ**, save, apply.
2. **Firewall → Rules → DMZ**: leave it **empty**. In OPNsense an interface with no
   pass rules blocks everything that *originates* from it, so the DMZ hosts can't
   reach the LAN or the internet, while LAN → DMZ is allowed by the LAN's default
   rule (replies return statefully). This is the whole point of the segment.
3. Recommended for visibility: on the DMZ tab add a **Block** rule, source
   `DMZ net`, destination `any`, with **Log** ticked, so blocked attempts appear in
   *Firewall → Log Files → Live View* and later in Wazuh.
4. **System → Firmware → Updates**: update and reboot.

## 4. Verify segmentation

This verification is the security objective of the whole firewall build.

From Kali (LAN):
```bash
ip a                    # expect 10.10.10.1xx
ping -c2 10.10.20.1     # firewall DMZ interface: works
ping -c2 1.1.1.1        # internet: works
```

From msf2 (DMZ), once built:
```bash
ping -c2 10.10.10.1xx   # Kali: must FAIL
ping -c2 1.1.1.1        # internet: must FAIL
```

Screenshot both results — this is your first piece of evidence (see docs/06-resume.md).

## 5. Snapshot

Shut down (console option **5) Power off**), then
`.\scripts\Lab.ps1 snapshot -Snapshot clean -Name fw01`.

> **Later: Suricata IDS.** In docs/04-wazuh.md you'll enable *Services → Intrusion
> Detection*. Suricata wants more memory, so raise fw01 to 2048 MB first (VM powered
> off): `& "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe" modifyvm fw01 --memory 2048`
> and update `MemoryMB` for fw01 in lab.config.psd1 to match.
