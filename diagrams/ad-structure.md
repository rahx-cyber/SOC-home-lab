# Active Directory Structure Diagram

```mermaid
graph TD
    ROOT["🏢 corp.local<br/>NetBIOS: CORP<br/>Forest Root Domain"]

    ROOT --> OU1["📁 OU: IT"]
    ROOT --> OU2["📁 OU: Employees"]
    ROOT --> OU3["📁 OU: Servers"]
    ROOT --> OU4["📁 OU: Workstations"]

    ROOT --> G1["👥 Domain Admins"]
    ROOT --> G2["👥 Domain Users"]
    ROOT --> G3["👥 IT"]

    OU2 --> U1["👤 john<br/>(Employee account)"]
    ROOT --> U2["👤 Administrator<br/>(Built-in)"]

    style ROOT fill:#0078D6,color:#fff,stroke:#fff,stroke-width:2px
    style OU1 fill:#2d3748,color:#fff
    style OU2 fill:#2d3748,color:#fff
    style OU3 fill:#2d3748,color:#fff
    style OU4 fill:#2d3748,color:#fff
    style G1 fill:#7c2d12,color:#fff
    style G2 fill:#7c2d12,color:#fff
    style G3 fill:#7c2d12,color:#fff
    style U1 fill:#1e3a5f,color:#fff
    style U2 fill:#1e3a5f,color:#fff
```

## Object Summary

| Type | Name | Notes |
|---|---|---|
| Domain | corp.local | Forest root, single domain |
| OU | IT | Reserved for IT-managed objects |
| OU | Employees | Standard user accounts (e.g. `john`) |
| OU | Servers | Reserved for server computer objects |
| OU | Workstations | Reserved for client computer objects |
| Group | Domain Admins | Built-in, full domain administrative rights |
| Group | Domain Users | Built-in, default user group |
| Group | IT | Custom group for IT-role accounts |
| User | Administrator | Built-in domain administrator |
| User | john | Standard employee account, used for domain login testing on WIN10 |

## DNS Zones

```
Forward Lookup Zones
├── corp.local
└── _msdcs.corp.local
```

LDAP SRV records verified and resolving correctly (see [`INSTALLATION.md`](../docs/INSTALLATION.md) for verification commands and output).
