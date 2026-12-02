# Downloads

Put every file below in this folder (sub-folders are fine; the scripts search
recursively). Always download from the official source and **verify the SHA-256
checksum** each site publishes:

```powershell
Get-FileHash .\isos\<file> -Algorithm SHA256
```

| VM    | What to download | Where | File the script looks for |
|-------|------------------|-------|---------------------------|
| fw01  | OPNsense, architecture **amd64**, image type **dvd** | https://opnsense.org/download/ | `OPNsense-*-dvd-amd64.iso` |
| kali  | Kali **Installer** image, 64-bit (not the "Virtual Machines" image) | https://www.kali.org/get-kali/#kali-installer-images | `kali-linux-*-installer-amd64.iso` |
| msf2  | Metasploitable 2 | Rapid7 docs → SourceForge: https://docs.rapid7.com/metasploit/metasploitable-2/ | `Metasploitable.vmdk` |
| wazuh | Wazuh virtual machine **OVA** | https://documentation.wazuh.com/current/deployment-options/virtual-machine/virtual-machine.html | `wazuh-*.ova` |
| dc01 *(optional)* | Windows Server 2022 **Evaluation** ISO (180-day trial, free) | https://www.microsoft.com/en-us/evalcenter/evaluate-windows-server-2022 | `*SERVER_EVAL*x64*.iso` |

## Unpacking

- **OPNsense** downloads as `.iso.bz2`. Extract it with [7-Zip](https://www.7-zip.org/)
  (right-click → 7-Zip → Extract Here) so you get the `.iso`.
- **Metasploitable 2** is a `.zip`. Extract it here; the script finds
  `Metasploitable2-Linux\Metasploitable.vmdk` inside.
- The Wazuh `.ova` and the Kali/Windows `.iso` files are used as-is.

If a file name doesn't match the pattern (e.g. a vendor renames its downloads),
edit the `Source` value for that VM in `lab.config.psd1`.

Then run:

```powershell
.\scripts\New-Lab.ps1 -CheckOnly
```
