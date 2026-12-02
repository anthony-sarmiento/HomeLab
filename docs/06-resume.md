# 06 · Turning the lab into resume material

The lab itself isn't the resume line — the **documented work** is. Hiring managers
can't see your VMs, so you convert lab time into evidence: journal entries, a
diagram, and a short public write-up or two.

## While you work

For every exercise, fill in `journal/TEMPLATE.md` and save it as
`journal/NN-short-name.md`. Capture:
- the objective and scope,
- what you did (commands/tools, kept brief),
- **screenshots** of the key moments (the scan result, the SIEM alert, the
  before/after firewall test),
- the **defensive takeaway** — detection or fix. This is what separates you from
  someone who just ran tools.

Journal entries are git-ignored by default (they may hold lab passwords). Keep a
sanitized copy for anything you publish.

## Resume bullet patterns

Lead with the outcome and the defensive angle, not the tool:

- *Built an isolated multi-VM security lab (VirtualBox) with a segmented
  firewall/DMZ (OPNsense), attack host (Kali), and SIEM (Wazuh); validated network
  segmentation and alerting end-to-end.*
- *Authored custom Wazuh detection rules for brute-force and scanning activity and
  tuned them to eliminate false positives against baseline traffic.*
- *Enumerated and analyzed a vulnerable host, documented root causes and
  remediations (patching, service hardening, firewall policy) for each finding.*
- *Stood up Active Directory on Windows Server, mapped a common attack technique to
  its Windows Event IDs via Sysmon + Wazuh, and recommended hardening aligned to
  MITRE ATT&CK.*

Match the wording to the job description (SOC analyst → emphasize detection/Wazuh;
pentest → emphasize methodology/reporting).

## Show it publicly (optional but strong)

- A **GitHub repo** with your architecture diagram, this kind of README, and 2–3
  sanitized write-ups. (This folder is already a good starting point — `git init`
  and push once you've removed anything sensitive.)
- A short **blog post** per exercise. "How I detected X in my home lab" posts are
  exactly what SOC interviewers like to see.
- Add the diagram from the main README to your portfolio.

## Talking points for interviews

Be ready to explain, out loud:
- why the DMZ has no outbound rules and what that buys you,
- how a log travels from fw01/an agent into a Wazuh alert,
- one detection you wrote and how you tuned it,
- one vulnerability you studied and the *cheapest* control that would have stopped it.

## Where to grow the lab next

- Add pfSense or a second firewall and compare.
- Add a vulnerable web app VM (OWASP Juice Shop) and build detections for it.
- Pipe Wazuh alerts to a notification channel; practise an incident-response runbook.
- Try the free tiers of TryHackMe / Hack The Box to complement the hands-on build.
