# Roadmap

This document tracks what has been completed versus what remains, so the project's true state is always clear and easy to verify.

---

## ✅ Completed

- [x] VMware Workstation Pro lab environment provisioned (4 VMs)
- [x] Host-only isolated network configured with static IP scheme
- [x] Windows Server 2022 installed and configured as Domain Controller (DC01)
- [x] Active Directory Domain Services + DNS installed
- [x] `corp.local` domain forest created
- [x] Organizational Units created (IT, Employees, Servers, Workstations)
- [x] Security groups created (Domain Admins, Domain Users, IT)
- [x] User accounts created (Administrator, john)
- [x] Windows 10 Pro installed and configured (WIN10)
- [x] WIN10 successfully joined to `corp.local` domain
- [x] Domain authentication verified (`CORP\john` login confirmed)
- [x] Sysmon installed and verified running on WIN10
- [x] Windows Event Viewer logging confirmed (Security, System, Sysmon Operational)
- [x] Ubuntu Server installed and configured (base OS, networking, base packages)
- [x] Kali Linux deployed and configured with attacker tooling
- [x] Inter-VM connectivity fully verified (ping, DNS, domain discovery, LDAP SRV records)
- [x] Attack simulation performed (nmap scanning, SMB enumeration, hydra authentication testing)
- [x] Manual log investigation performed (Security log + Sysmon correlation)

---

## 🔶 In Progress

- [ ] **Wazuh SIEM installation on UBUNTU**
  Wazuh packages have been downloaded; installation is in progress. Current blocker history and resolution steps are tracked in lab notes, not yet finalized.

---

## ⬜ Planned (Not Yet Started)

- [ ] Complete Wazuh manager/indexer/dashboard installation and verify all services running
- [ ] Deploy Wazuh agent to WIN10
- [ ] Configure Wazuh agent to ingest Sysmon Operational log and Windows Security log
- [ ] Verify WIN10 events arriving in Wazuh dashboard in real time
- [ ] Re-run attack simulation (hydra brute-force) with Wazuh active
- [ ] Confirm Wazuh's built-in authentication-failure detection rules trigger correctly
- [ ] (Stretch goal) Build a custom Wazuh detection rule for repeated failed logons within a time window
- [ ] (Stretch goal) Document a full attack timeline correlating Kali activity → Sysmon → Wazuh alert

---

## Why This Document Exists

This roadmap is maintained deliberately so that anyone reviewing this repository — including a hiring manager or SOC team lead — can see exactly what has been built and verified versus what is still planned, without ambiguity. Nothing in the main `README.md` describes SIEM dashboards, automated alerts, or detection rules that do not yet exist.
