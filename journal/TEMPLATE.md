# Exercise NN — <short name>

- **Date:**
- **Scenario:** core | blue | ad
- **Objective:** <one sentence: what security concept this demonstrates>
- **Scope:** lab VMs only (<which ones>). No external systems touched.

## Environment
- Attacker: kali (10.10.10.___)
- Target(s): <vm> (10.10.___.___)
- Monitoring: fw01 firewall/IDS, wazuh SIEM

## What I did (red)
<brief steps / key commands. Keep it high-level enough to reproduce.>

## What I observed (blue)
<the firewall log / IDS alert / SIEM event this produced. Paste the rule id or
event id. Screenshot references: ./img/NN-*.png>

## Root cause & fix
<why the target was vulnerable, and the cheapest effective control:
patch / service hardening / firewall rule / detection rule>

## Defensive takeaway
<the one or two sentences you'd actually say in an interview>

## Evidence
- [ ] screenshot: <the key moment>
- [ ] screenshot: <the detection in Wazuh/OPNsense>
- [ ] notes/output saved under ~/engagements/exNN on kali

## References
<official docs, CVE links, MITRE ATT&CK technique id>
