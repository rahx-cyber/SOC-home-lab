# Attack Simulation

All activity documented here was performed against lab-owned virtual machines on an isolated, host-only VMware network with no route to any external or production system. Performed for educational purposes only.

---

## Methodology

The simulation follows a basic reconnaissance → enumeration → authentication-testing flow, mirroring early-stage attacker behavior against an internal network.

```mermaid
graph LR
    A[Network Scanning] --> B[Port Scanning]
    B --> C[SMB Enumeration]
    C --> D[Windows Host Enumeration]
    D --> E[Authentication Testing]

    style A fill:#557C94,color:#fff
    style B fill:#557C94,color:#fff
    style C fill:#557C94,color:#fff
    style D fill:#557C94,color:#fff
    style E fill:#dc2626,color:#fff
```

---

## 1. Network Scanning

**Tool:** `nmap`
**Source:** KALI (192.168.142.40)
**Target:** 192.168.142.0/24

```bash
nmap -sn 192.168.142.0/24
```

Purpose: identify live hosts on the subnet before targeting specific machines.

---

## 2. Port Scanning

```bash
nmap -sV -p- 192.168.142.10    # DC01
nmap -sV -p- 192.168.142.20    # WIN10
```

Purpose: identify open ports and running services on the domain controller and workstation — e.g. confirming AD-related ports (LDAP 389, Kerberos 88, SMB 445, DNS 53) are exposed as expected for a domain controller.

---

## 3. SMB Enumeration

**Tools:** `enum4linux`, `smbclient`

```bash
enum4linux -a 192.168.142.10
smbclient -L //192.168.142.10/ -N
```

Purpose: enumerate SMB shares, users, and domain information exposed over SMB on the domain controller — a common early-stage AD reconnaissance technique.

---

## 4. Windows Host Enumeration

Used `enum4linux` and `netexec` to gather additional information about domain structure, user accounts, and OS details exposed via SMB/RPC null sessions and authenticated enumeration where applicable.

---

## 5. Authentication Testing

**Tool:** `hydra`

```bash
hydra -l john -P /usr/share/wordlists/rockyou.txt smb://192.168.142.20
```

Purpose: simulate brute-force / password-guessing authentication attempts against the domain-joined workstation using the `john` account, to generate realistic failed-logon telemetry for later log review.

> **Note:** This was performed using lab-only credentials created specifically for this environment. No production, personal, or third-party systems were targeted.

---

## What This Simulation Produced

This activity was designed specifically to generate Windows Security Event Log entries and Sysmon telemetry for the [Detection & Investigation](DETECTION.md) phase of this project — namely:

- Failed logon events (Event ID 4625) on WIN10
- Network connection events captured by Sysmon
- SMB session/enumeration activity visible in Security logs

No automated detection or alerting was in place during this phase — detection at this stage was manual log review, documented separately in [`DETECTION.md`](DETECTION.md).
