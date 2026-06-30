# Network Topology Diagram

This diagram renders automatically on GitHub (Mermaid is natively supported in `.md` files).

```mermaid
graph TB
    subgraph NET["Host-Only Network — 192.168.142.0/24"]
        DC["🖥️ DC01<br/>Windows Server 2022<br/>192.168.142.10<br/><br/>AD DS · DNS Server<br/>Domain Controller"]
        WIN["💻 WIN10<br/>Windows 10 Pro<br/>192.168.142.20<br/><br/>Domain-Joined<br/>CORP\\john"]
        UBT["🐧 UBUNTU<br/>Ubuntu Server<br/>192.168.142.30<br/><br/>SIEM Target<br/>(Wazuh — in progress)"]
        KALI["☠️ KALI<br/>Kali Linux<br/>192.168.142.40<br/><br/>Attacker Machine"]
    end

    DC ===|"Kerberos / LDAP / DNS"| WIN
    KALI -.->|"nmap, enum4linux, hydra"| DC
    KALI -.->|"nmap, hydra"| WIN
    WIN -.->|"Planned: Wazuh agent log forwarding"| UBT

    style DC fill:#0078D6,color:#fff,stroke:#fff,stroke-width:2px
    style WIN fill:#0078D6,color:#fff,stroke:#fff,stroke-width:2px
    style UBT fill:#E95420,color:#fff,stroke:#fff,stroke-width:2px
    style KALI fill:#557C94,color:#fff,stroke:#fff,stroke-width:2px
    style NET fill:#0f172a,color:#fff,stroke:#334155
```

## IP Address Scheme

| Host | Hostname | Role | IP Address |
|---|---|---|---|
| DC01 | DC01 | Domain Controller / DNS | 192.168.142.10 |
| WIN10 | WIN10 | Domain-Joined Workstation | 192.168.142.20 |
| UBUNTU | UBUNTU | SIEM Target Server | 192.168.142.30 |
| KALI | KALI | Attacker Machine | 192.168.142.40 |

**Subnet:** 255.255.255.0
**Network Mode:** VMware Host-Only (isolated)
**Gateway:** None (no external routing needed for lab traffic)
**DNS Server:** 192.168.142.10 (DC01)

## Traffic Flow Legend

| Line Style | Meaning |
|---|---|
| `===` Solid bold | Core domain services (authentication, DNS) |
| `-.->`  Dotted arrow | Offensive/testing traffic, or planned future integration |
