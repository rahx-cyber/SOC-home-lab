# SOC Home Lab — Active Directory & Threat Detection

[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Status](https://img.shields.io/badge/Status-In_Progress-yellow.svg)]()

A self-built enterprise network lab simulating a small organization's Windows domain environment, used to practice Active Directory administration, Windows/Sysmon logging, and basic attack simulation and log-based investigation.

**Author:** Abdur Rahman

---

## Project Summary

This lab was built to gain hands-on experience with the infrastructure a SOC analyst is expected to understand: a real Active Directory domain, domain-joined endpoints, host-level logging (Sysmon, Windows Event Viewer), and an isolated attacker machine used to generate real authentication and reconnaissance events for analysis.

The focus of this project is **infrastructure setup, Windows logging, and manual log investigation** — not a finished SIEM deployment. SIEM tooling (Wazuh) was attempted during this lab; that work is documented honestly in [Current Status](#current-status--limitations) below, not represented as complete.

---

## Lab Architecture

```
                    Host-Only Network (192.168.142.0/24)
                                  │
        ┌─────────────────────────────────────────────────┐
        │                                                   │
   ┌─────────┐        ┌─────────┐       ┌──────────┐  ┌──────────┐
   │  DC01   │        │  WIN10  │       │  UBUNTU  │  │   KALI   │
   │ Server  │◄──────►│  Domain │       │  Server  │  │ Attacker │
   │  2022   │  Auth  │  Client │       │          │  │ Machine  │
   │         │        │         │       │          │  │          │
   │ AD DS   │        │ Sysmon  │       │ Wazuh    │  │ nmap     │
   │ DNS     │        │ Event   │       │ pkgs     │  │ hydra    │
   │         │        │ Viewer  │       │ (attempt)│  │ enum4linux│
   │.10      │        │ .20     │       │ .30      │  │ .40      │
   └─────────┘        └─────────┘       └──────────┘  └──────────┘
```

### Mermaid Diagram

```mermaid
graph TB
    subgraph "Host-Only Network 192.168.142.0/24"
        DC01["DC01<br/>Windows Server 2022<br/>AD DS + DNS<br/>192.168.142.10"]
        WIN10["WIN10<br/>Windows 10 Pro<br/>CORP johnk<br/>192.168.142.20"]
        UBUNTU["UBUNTU<br/>Ubuntu Server<br/>192.168.142.30"]
        KALI["KALI<br/>Kali Linux<br/>Attacker<br/>192.168.142.40"]
    end

    WIN10 -->|Domain Authentication| DC01
    DC01 -->|DNS Resolution| WIN10
    KALI -.->|nmap / hydra / enum4linux<br/>Attack Simulation| WIN10
    KALI -.->|Reconnaissance| DC01

    style DC01 fill:#2563eb,color:#fff
    style WIN10 fill:#0891b2,color:#fff
    style UBUNTU fill:#ea580c,color:#fff
    style KALI fill:#dc2626,color:#fff
```

*(Editable Draw.io source: [`docs/diagrams/network-topology.drawio`](docs/diagrams/network-topology.drawio))*

---

## Virtual Machines

| VM | Role | OS | Hostname | IP |
|---|---|---|---|---|
| DC01 | Active Directory Domain Controller | Windows Server 2022 | DC01 | 192.168.142.10 |
| WIN10 | Domain-joined workstation | Windows 10 Pro | WIN10 | 192.168.142.20 |
| UBUNTU | Linux server (SIEM testing) | Ubuntu Server | UBUNTU | 192.168.142.30 |
| KALI | Attacker machine | Kali Linux | KALI | 192.168.142.40 |

**Hypervisor:** VMware Workstation Pro
**Network mode:** Host-Only (isolated lab network, no external gateway)
**Subnet:** 255.255.255.0
**DNS:** 192.168.142.10 (DC01)

---

## Active Directory Configuration

**Domain Name:** `corp.local`
**NetBIOS Name:** `CORP`

### Organizational Units
```
corp.local
├── IT
├── Employees
├── Servers
└── Workstations
```

### Users
- `Administrator`
- `john` (standard domain user, used for testing authentication and attack simulation)

### Groups
- Domain Admins
- Domain Users
- IT

### Services Running on DC01
- Active Directory Domain Services (AD DS)
- DNS Server
- Domain Authentication
- Windows Event Logging

---

## Endpoint Logging (WIN10)

- **Sysmon** — installed and configured for process creation, network connection, and registry event logging
- **Windows Event Viewer** — Security and System logs reviewed manually for authentication events
- **PowerShell** — used for local configuration, service checks, and command-line based investigation

---

## Attack Simulation (from KALI)

All testing was performed inside the isolated host-only lab network against systems I own and control. No external networks were targeted.

| Activity | Tool(s) Used | Target |
|---|---|---|
| Network scanning | `nmap` | DC01, WIN10 |
| Port scanning | `nmap` | DC01, WIN10 |
| SMB enumeration | `smbclient`, `enum4linux` | DC01 |
| Windows/domain enumeration | `enum4linux` | DC01 |
| Authentication testing | `hydra` | WIN10 (lab credentials only) |

### Commands Used

```bash
# Connectivity & reconnaissance
ping 192.168.142.10
nslookup corp.local
nmap -sV 192.168.142.10
nmap -p- 192.168.142.20

# SMB / domain enumeration
enum4linux -a 192.168.142.10
smbclient -L //192.168.142.10/

# Authentication testing (lab credentials, isolated network only)
hydra -l john -P /usr/share/wordlists/rockyou.txt smb://192.168.142.20
```

```powershell
# Windows-side verification commands
ipconfig /all
hostname
whoami
nslookup corp.local
nltest /dsgetdc:corp.local
```

---

## Detection & Investigation (Manual, Log-Based)

Following each attack simulation, events were manually reviewed in:

- **Windows Event Viewer → Security Log** — authentication attempts (Event ID 4624 success, 4625 failure), logon types, source IPs
- **Windows Event Viewer → System Log** — service and system-level changes
- **Sysmon Operational Log** — process creation events, network connection events triggered by enumeration tools reaching WIN10

This was done manually via Event Viewer filtering — there is currently no centralized SIEM aggregating or alerting on these logs (see [Current Status](#current-status--limitations)).

### Example: What was verified manually
- Failed logon attempts (Event ID 4625) correlated to the timestamp of `hydra` brute-force testing from KALI's IP
- Successful domain authentication (Event ID 4624, Logon Type 3) when legitimate testing was performed
- Sysmon Event ID 3 (network connection) entries corresponding to `nmap`/`enum4linux` scans reaching WIN10

---

## Current Status & Limitations

This section exists to be transparent about what is and isn't finished. This is a learning lab, not a production deployment.

**Completed:**
- Full Active Directory domain with OUs, users, and groups
- Domain-joined Windows 10 client with verified authentication
- Static IP / DNS configuration across all four VMs
- Sysmon deployed and logging on WIN10
- Attack simulation performed from Kali against domain infrastructure
- Manual log review and correlation of attack activity in Windows Event Viewer / Sysmon logs

**Not yet completed:**
- Centralized SIEM log aggregation — Wazuh packages were installed on the Ubuntu VM, but agent deployment, log forwarding, and dashboard-based alerting are **not yet functional** and are not represented as working in this repository
- No automated detection rules or alerting are currently active
- No formal incident response or threat correlation workflow has been built yet

This honest accounting reflects where the project currently stands and what the next phase of work involves.

---

## Repository Structure

```
SOC-Home-Lab/
├── README.md
├── LICENSE
├── .gitignore
├── docs/
│   ├── diagrams/
│   │   └── network-topology.drawio
│   └── screenshots/
│       └── SCREENSHOTS_CHECKLIST.md
└── scripts/
    └── verification-commands.md
```

---

## Skills Demonstrated

Active Directory administration, DNS configuration, Windows Server 2022, domain join / Windows authentication, Sysmon deployment and configuration, Windows Event Viewer log analysis, VMware Workstation virtualization and host-only network design, basic offensive tooling (nmap, hydra, enum4linux, smbclient), manual log correlation and investigation.

---

## License

MIT License — see [LICENSE](LICENSE)
