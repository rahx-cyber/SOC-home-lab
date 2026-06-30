# Installation Guide

Step-by-step record of how this lab environment was built. Written so the build is reproducible.

---

## 1. Hypervisor Setup

**Tool:** VMware Workstation Pro

Four virtual machines were created on an isolated **Host-Only** virtual network, meaning the VMs can communicate with each other and the host machine, but have no direct route to the public internet by default. This isolation is intentional — it allows safe attack simulation without risk to any external network.

| VM | OS | vCPU | RAM | Disk |
|---|---|---|---|---|
| DC01 | Windows Server 2022 (Desktop Experience) | 2 | 4 GB | 60 GB |
| WIN10 | Windows 10 Pro 22H2 | 2 | 4 GB | 60 GB |
| UBUNTU | Ubuntu Server | 2 | 4 GB | 40 GB |
| KALI | Kali Linux | 2 | 4 GB | 40 GB |

---

## 2. Domain Controller (DC01) Setup

1. Installed Windows Server 2022 Standard Evaluation (Desktop Experience)
2. Set static IP: `192.168.142.10 / 255.255.255.0`
3. Installed server roles via Server Manager:
   - Active Directory Domain Services (AD DS)
   - DNS Server
4. Promoted the server to a domain controller, creating a new forest:
   - Root domain: `corp.local`
   - NetBIOS name: `CORP`
5. Verified DNS zones were created automatically:
   ```
   Forward Lookup Zones
   ├── corp.local
   └── _msdcs.corp.local
   ```

### Organizational Units Created

```
corp.local
├── IT
├── Employees
├── Servers
└── Workstations
```

### Security Groups Created

- Domain Admins (built-in)
- Domain Users (built-in)
- IT (custom)

### Users Created

- `Administrator` (built-in)
- `john` (placed in Employees OU)

---

## 3. Windows 10 Client (WIN10) Setup

1. Installed Windows 10 Pro 22H2
2. Configured static network settings:

| Setting | Value |
|---|---|
| IP Address | 192.168.142.20 |
| Subnet Mask | 255.255.255.0 |
| Default Gateway | 192.168.142.2 |
| DNS Server | 192.168.142.10 |

3. Joined the machine to the domain:
   - System Properties → Change → Domain: `corp.local`
   - Confirmed with message: *"Welcome to the corp.local domain."*
4. Logged in using domain credentials: `CORP\john`
5. Confirmed successful domain authentication

### Sysmon Installation

1. Downloaded Sysmon from Microsoft Sysinternals
2. Downloaded a community-maintained `sysmonconfig.xml` (SwiftOnSecurity baseline configuration)
3. Installed with:
   ```powershell
   .\Sysmon64.exe -accepteula -i sysmonconfig.xml
   ```
4. Verified service running:
   ```powershell
   Get-Service Sysmon64
   ```
5. Verified events populating in:
   ```
   Event Viewer → Applications and Services Logs → Microsoft → Windows → Sysmon → Operational
   ```

---

## 4. Ubuntu Server (UBUNTU) Setup

1. Installed Ubuntu Server (minimal install)
2. Configured static IP: `192.168.142.30 / 255.255.255.0`
3. Installed base packages:
   ```bash
   sudo apt update
   sudo apt install openssh-server curl wget git -y
   ```
4. Wazuh package installation attempted — **in progress, not yet complete**. See [`ROADMAP.md`](ROADMAP.md) for current status and next steps.

---

## 5. Kali Linux (KALI) Setup

1. Deployed the official Kali Linux VMware image
2. Configured static IP: `192.168.142.40 / 255.255.255.0`
3. Confirmed pre-installed tooling: `nmap`, `hydra`, `enum4linux`, `smbclient`
4. Verified `netexec` availability for SMB/AD enumeration testing

---

## 6. Connectivity Verification

All commands below were run from KALI targeting DC01 and/or WIN10, and confirmed successful (✅) before proceeding to attack simulation.

```bash
# ICMP reachability
ping 192.168.142.10        # ✅ DC01 reachable
ping 192.168.142.20        # ✅ WIN10 reachable

# DNS resolution
nslookup corp.local        # ✅ Resolves correctly

# Domain controller discovery (run from WIN10)
nltest /dsgetdc:corp.local # ✅ DC located

# LDAP service record lookup
nslookup -type=srv _ldap._tcp.dc._msdcs.corp.local   # ✅ SRV record found
```

See [`scripts/connectivity-test.ps1`](../scripts/connectivity-test.ps1) for a consolidated PowerShell verification script.
