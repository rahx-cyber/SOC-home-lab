<#
.SYNOPSIS
    SOC Home Lab — Connectivity & Domain Verification Script

.DESCRIPTION
    Runs through the same verification checks documented in docs/INSTALLATION.md,
    consolidated into a single script. Run from WIN10 (domain-joined client)
    with an account that has network access to DC01.

.NOTES
    Author: Abdur Rahman
    Lab: SOC Home Lab — Active Directory & Threat Detection
#>

$dc01 = "192.168.142.10"
$domain = "corp.local"

Write-Host "=============================================" -ForegroundColor Cyan
Write-Host " SOC Home Lab — Connectivity Verification" -ForegroundColor Cyan
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host ""

# 1. Hostname / current user context
Write-Host "[1] Current host and user context" -ForegroundColor Yellow
hostname
whoami
Write-Host ""

# 2. IP configuration
Write-Host "[2] Local IP configuration" -ForegroundColor Yellow
ipconfig | Select-String "IPv4|Subnet|Default Gateway"
Write-Host ""

# 3. ICMP reachability to DC01
Write-Host "[3] Ping test to DC01 ($dc01)" -ForegroundColor Yellow
$pingResult = Test-Connection -ComputerName $dc01 -Count 4 -ErrorAction SilentlyContinue
if ($pingResult) {
    Write-Host "  PASS — DC01 is reachable" -ForegroundColor Green
} else {
    Write-Host "  FAIL — DC01 unreachable" -ForegroundColor Red
}
Write-Host ""

# 4. DNS resolution test
Write-Host "[4] DNS resolution test for $domain" -ForegroundColor Yellow
try {
    $dnsResult = Resolve-DnsName -Name $domain -ErrorAction Stop
    Write-Host "  PASS — $domain resolved" -ForegroundColor Green
    $dnsResult | Format-Table -AutoSize
} catch {
    Write-Host "  FAIL — Could not resolve $domain" -ForegroundColor Red
}
Write-Host ""

# 5. Domain controller discovery
Write-Host "[5] Domain controller discovery" -ForegroundColor Yellow
nltest /dsgetdc:$domain
Write-Host ""

# 6. LDAP SRV record lookup
Write-Host "[6] LDAP SRV record lookup" -ForegroundColor Yellow
try {
    Resolve-DnsName -Type SRV -Name "_ldap._tcp.dc._msdcs.$domain" -ErrorAction Stop |
        Format-Table -AutoSize
    Write-Host "  PASS — LDAP SRV record found" -ForegroundColor Green
} catch {
    Write-Host "  FAIL — LDAP SRV record not found" -ForegroundColor Red
}
Write-Host ""

# 7. Sysmon service status
Write-Host "[7] Sysmon service status" -ForegroundColor Yellow
$sysmon = Get-Service -Name "Sysmon64" -ErrorAction SilentlyContinue
if ($sysmon -and $sysmon.Status -eq "Running") {
    Write-Host "  PASS — Sysmon64 is running" -ForegroundColor Green
} else {
    Write-Host "  FAIL — Sysmon64 is not running or not installed" -ForegroundColor Red
}
Write-Host ""

# 8. Wazuh agent status (will fail until Wazuh deployment is complete — expected during current project phase)
Write-Host "[8] Wazuh agent service status (optional — in progress)" -ForegroundColor Yellow
$wazuh = Get-Service -Name "WazuhSvc" -ErrorAction SilentlyContinue
if ($wazuh -and $wazuh.Status -eq "Running") {
    Write-Host "  PASS — Wazuh agent is running" -ForegroundColor Green
} else {
    Write-Host "  INFO — Wazuh agent not yet deployed (expected at current project stage)" -ForegroundColor DarkYellow
}

Write-Host ""
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host " Verification complete" -ForegroundColor Cyan
Write-Host "=============================================" -ForegroundColor Cyan
