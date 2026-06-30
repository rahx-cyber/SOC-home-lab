# Detection & Investigation

This document covers the **manual, host-level** detection and log review process used to investigate the activity generated in [`ATTACK_SIMULATION.md`](ATTACK_SIMULATION.md).

No SIEM correlation or automated alerting was used for this phase — investigation was performed directly against Windows Event Viewer and Sysmon logs on WIN10. This reflects the foundational, host-level analysis skills that automated tooling (SIEM/EDR) is later built on top of.

---

## Detection Sources Used

```mermaid
graph TD
    A[WIN10 Host] --> B[Windows Event Viewer]
    B --> C[Security Logs]
    B --> D[System Logs]
    A --> E[Sysmon Operational Log]

    C --> F[Authentication Events]
    E --> G[Process Creation Events]
    E --> H[Network Connection Events]

    style A fill:#0078D6,color:#fff
    style B fill:#2d3748,color:#fff
    style E fill:#2d3748,color:#fff
```

---

## 1. Windows Security Log — Authentication Events

**Location:** `Event Viewer → Windows Logs → Security`

**Key Event IDs reviewed:**

| Event ID | Meaning |
|---|---|
| 4624 | Successful logon |
| 4625 | Failed logon |
| 4634 | Logoff |
| 4648 | Logon using explicit credentials |

**What was found:**
Following the `hydra` authentication testing against WIN10 (documented in `ATTACK_SIMULATION.md`), multiple **Event ID 4625** (failed logon) entries appeared in the Security log, all referencing the `john` account as the target and KALI's IP address (192.168.142.40) as the source — consistent with the brute-force attempt that was performed.

---

## 2. Windows System Log

**Location:** `Event Viewer → Windows Logs → System`

Reviewed for service-level anomalies (e.g. unexpected service starts/stops) that might correlate with the testing window. Used as a secondary cross-reference alongside the Security log.

---

## 3. Sysmon Operational Log

**Location:** `Event Viewer → Applications and Services Logs → Microsoft → Windows → Sysmon → Operational`

**Key Event IDs reviewed:**

| Event ID | Meaning |
|---|---|
| 1 | Process creation |
| 3 | Network connection |
| 11 | File creation |

**What was found:**
- **Event ID 3** (network connection) entries showing inbound connections from KALI's IP during the enumeration and authentication-testing phase
- **Event ID 1** (process creation) used to confirm what processes were active on WIN10 during the test window, establishing a baseline for "normal" vs. activity coinciding with the simulated attack

---

## Investigation Workflow

```mermaid
sequenceDiagram
    participant Kali as KALI (Attacker)
    participant Win10 as WIN10
    participant Analyst as Analyst (Abdur)

    Kali->>Win10: nmap scan
    Win10-->>Win10: Sysmon logs Event ID 3 (network connection)
    Kali->>Win10: hydra brute-force (account: john)
    Win10-->>Win10: Security log records Event ID 4625 (failed logon) x N
    Analyst->>Win10: Open Event Viewer
    Analyst->>Win10: Filter Security log by Event ID 4625
    Analyst->>Win10: Cross-reference Sysmon Event ID 3 by source IP
    Analyst->>Analyst: Confirm attack timeline and source
```

---

## Key Takeaway

This phase demonstrates the ability to manually correlate network-layer activity (Sysmon network connections) with authentication-layer activity (Windows Security log failed logons) using only built-in Windows tooling — no SIEM required. This is the foundational analyst skill that SIEM platforms like Wazuh/Splunk later automate at scale; see [`ROADMAP.md`](ROADMAP.md) for the planned SIEM integration that will build on top of this manual baseline.
