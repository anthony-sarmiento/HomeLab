# 04 · wazuh: SIEM / XDR (the blue-team half)

Wazuh collects logs from agents and syslog sources, applies detection rules, and
shows alerts in a web dashboard. This is where you *see* what the activity in your
exercises looks like from a defender's seat.

## 1. Boot and find its IP

1. Start fw01 first, then `.\scripts\Lab.ps1 start -Name wazuh` (headless).
2. Open the console from VirtualBox Manager → *Show*. Log in with the default OVA
   credentials from the Wazuh VM documentation and **change the password** (`passwd`).
3. `ip -br a` shows its `10.10.10.1xx` address.
4. Make it predictable: in OPNsense, *Services → DHCPv4 → [LAN] → Static DHCP
   mappings*, map the Wazuh VM's MAC → `10.10.10.20`, then reboot wazuh.

## 2. Dashboard

From Kali: `https://10.10.10.20` (accept the self-signed cert). Log in with the
default dashboard credentials from the Wazuh docs and **change them immediately**
using Wazuh's *Securing Wazuh → Password management* procedure.

Give it a few minutes after boot; the indexer is slow to start on 4 GB RAM.

## 3. Log source A: Wazuh agent on Kali

Dashboard → **Agents → Deploy new agent** → *Linux / DEB amd64*. Server address
`10.10.10.20`, agent name `kali`. Run the generated commands on Kali, then:

```bash
sudo systemctl enable --now wazuh-agent
```

The agent should show **Active** within a minute. To confirm end-to-end flow,
generate a couple of failed `sudo` attempts on Kali and look for the matching
authentication-failure events under *Threat Hunting / Security events*. Seeing your
own benign activity appear is how you verify the pipeline before any exercise.

## 4. Log source B: firewall + IDS logs from fw01

### 4a. Make Wazuh listen for syslog

On the wazuh VM, edit `/var/ossec/etc/ossec.conf` and add inside `<ossec_config>`:

```xml
<remote>
  <connection>syslog</connection>
  <port>514</port>
  <protocol>udp</protocol>
  <allowed-ips>10.10.10.1</allowed-ips>
  <local_ip>10.10.10.20</local_ip>
</remote>
```

```bash
sudo systemctl restart wazuh-manager
```

### 4b. Turn on Suricata in OPNsense

(Raise fw01 to 2 GB RAM first; see the end of docs/01-firewall.md.)

1. *Services → Intrusion Detection → Administration*: Enabled ✔, **IPS mode off**
   (detect only, which is right for a learning lab), Interfaces **LAN** and **DMZ**,
   Pattern matcher Hyperscan if offered. Apply.
2. *Download* tab: enable the **ET open** rulesets (e.g. `emerging-scan`,
   `emerging-exploit`, `emerging-attack_response`), then *Download & Update Rules*.

### 4c. Forward logs to Wazuh

*System → Settings → Logging → Remote*: add destination `10.10.10.20`, UDP, port
514, applications **filterlog** and **suricata**.

Now routine network activity you generate during the exercises will appear both in
OPNsense (*Services → Intrusion Detection → Alerts*) and in Wazuh. A good milestone:
run a simple `nmap` service scan from Kali against msf2 and confirm the scan shows
up as IDS alerts. If events arrive but aren't parsed cleanly, writing a custom
Wazuh decoder/rule for them is an excellent blue-team exercise (Wazuh docs →
*Ruleset → Custom rules and decoders*).

## 5. Log source C: Windows DC (ad scenario)

On dc01, deploy a Windows agent the same way (Agents → Deploy new agent → Windows).
Then install **Sysmon** (Microsoft Sysinternals) with a well-known community config
such as SwiftOnSecurity's, and add to the agent's `ossec.conf`
(`C:\Program Files (x86)\ossec-agent\ossec.conf`):

```xml
<localfile>
  <location>Microsoft-Windows-Sysmon/Operational</location>
  <log_format>eventchannel</log_format>
</localfile>
```

Restart the agent (`Restart-Service WazuhSvc`). Windows Security-log events (logons,
Kerberos tickets, account changes) then flow into Wazuh, which is what lets you
study AD activity from the defender's side.

> RAM tip: the `ad` scenario leaves Wazuh out by default. To run DC + Wazuh
> together on 16 GB, stop msf2 and drop Kali to 2 GB.

Snapshot wazuh once agents are connected:
`.\scripts\Lab.ps1 snapshot -Snapshot configured -Name wazuh`.
