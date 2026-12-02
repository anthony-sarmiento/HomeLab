# 05 · Exercises

A structured progression that takes you from "lab is built" to "I can talk about
this in an interview." Each exercise names a **learning objective**, the **red**
activity (what you practise on your own isolated targets), and the **blue**
activity (what that activity looks like in the firewall/IDS/SIEM, and how you'd
detect or stop it). The walkthroughs for the red side live in well-known, official
training resources — this file points you to them rather than repeating step-by-step
commands, so you learn the *why*, not just copy-paste.

> **Scope reminder:** everything here is done only against the lab VMs you built,
> which cannot reach your home network or the internet beyond fw01's NAT. Doing any
> of this against systems you don't own is illegal. The value on a resume is the
> methodology and the defensive understanding, not the exploitation itself.

Restore targets to a clean state between exercises:
`.\scripts\Lab.ps1 restore -Snapshot clean -Name msf2`

Record every exercise with `journal/TEMPLATE.md`.

---

## 1. Network discovery & service enumeration · scenario `core`
**Objective:** map an unknown subnet and inventory its attack surface.
**Red:** use `nmap` from Kali for host discovery and service/version enumeration of
the DMZ. Produce a table of host, port, service, version, and the known weakness or
CVE associated with each version. Reference: the official Nmap docs
(https://nmap.org/book/) and Rapid7's Metasploitable 2 exploitability guide.
**Blue:** watch *Firewall → Log Files → Live View* during the scan; with Suricata
on, locate the scan-detection alerts in Wazuh.
**Resume skills:** reconnaissance, service fingerprinting, attack-surface analysis.

## 2. Exploiting a known-vulnerable service · scenario `core`
**Objective:** understand how an unpatched service becomes remote code execution,
and how you'd have prevented it.
**Red:** pick one vulnerable service from your exercise-1 table and work through its
public, documented exploitation path using Metasploit. The Metasploit Unleashed
course (https://www.offsec.com/metasploit-unleashed/) walks this safely against
Metasploitable. For each one, write down the **root cause** and the **fix**
(patch, disable service, firewall rule, input validation).
**Blue:** find the IDS/firewall evidence of the attempt. Which signature fired?
Which control would have blocked or detected it earliest?
**Resume skills:** vulnerability analysis, CVE research, remediation recommendations.

## 3. Proving network segmentation · scenario `core`
**Objective:** demonstrate that a compromised DMZ host cannot pivot.
**Red/Blue:** from a shell on msf2, attempt to reach the LAN and the internet; all
attempts must fail because of the empty DMZ ruleset. Then temporarily add an
"allow DMZ → any" rule, show the difference, and remove it. Document before/after.
**Resume skills:** network segmentation, firewall rule design, least privilege,
blast-radius reduction.

## 4. Detecting a brute-force attempt · scenario `blue`
**Objective:** this is primarily a **detection-engineering** exercise.
**Red:** generate repeated failed SSH logins against a lab target (a short password
spray with a built-in wordlist is enough to create the pattern).
**Blue:** in Wazuh, find the burst of connection/auth events, then **write a custom
Wazuh rule** that raises a high-severity alert when one source exceeds ~10 attempts
in 60 seconds (Wazuh `frequency`/`timeframe` options). Tune it to avoid false
positives from your own logins. This "write the detection" half is the most
resume-valuable part of the whole lab.
**Resume skills:** SIEM rule authoring, alert tuning, log analysis.

## 5. Web application security · scenario `core`
**Objective:** see the OWASP Top 10 in action and understand the code-level fix.
**Red:** msf2 hosts DVWA and Mutillidae. Work through injection, XSS, and broken
access control at the *low* security level, then raise DVWA to *medium*/*high* and
use its **View Source** button to see exactly what changed in the fix. Official
practice targets: OWASP Juice Shop and WebGoat have guided lessons.
**Blue:** which web-attack IDS rules fired, and which attacks slipped past
(encoded payloads, POST bodies)? What logging would a real app need to catch them?
**Resume skills:** OWASP Top 10, secure code review, Burp Suite, input validation.

## 6. Active Directory security · scenario `ad`
**Objective:** understand common AD attack paths and the Windows events that reveal
them.
**Red:** study one documented AD technique (e.g. Kerberoasting) against your lab
domain using the official tool docs (Impacket, Hashcat). Keep the focus on *what
signal it produces*.
**Blue:** on dc01 (via Sysmon + Wazuh), map the technique to its Windows Event IDs
and Sysmon events, and identify the hardening that reduces it (strong service-account
passwords / gMSAs, tiering, monitoring Event ID 4769). Cross-reference MITRE ATT&CK.
**Resume skills:** Active Directory security, Windows event analysis, MITRE ATT&CK
mapping, detection engineering.

---

## Suggested order

`core` exercises 1–3 and 5 first (no extra RAM needed), then `blue` exercise 4 once
Wazuh is set up, then `ad` exercise 6 if you build the DC. Each one is a journal
entry; four or five solid write-ups are enough to anchor a resume and talk
confidently in an interview.
