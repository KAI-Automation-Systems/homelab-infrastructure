# Ubuntu Server Homelab Journey

*Building a professional home server infrastructure for an AI automation consultancy*

---

## Why I Started This Project

I converted an old HP laptop into a dedicated Ubuntu Server (24.04 LTS) as homelab infrastructure for my AI consultancy. The goal: self-hosted automation workflows, VPN access, and a professional business server — without relying on cloud providers.

As an automation consultant, I wanted full control over my infrastructure. Local hosting means better security, no recurring cloud costs, and hands-on experience with the same technologies I recommend to clients.

---

## How It Began

### Hardware Setup
- HP laptop configured for 24/7 operation (disabled sleep functions via `logind.conf`)
- Physically positioned next to the router for wired connectivity
- Acer Windows 11 laptop as management machine via SSH

### Initial Network Configuration
- Server initially ran on WiFi
- Connected ethernet cable for more stable connectivity
- Configured Netplan for dual-network setup

---

## Problems Encountered & Solutions

### 1. Ethernet vs WiFi Routing Priority

**Problem:** Server kept using WiFi even though ethernet was connected.

**Solution:** Configured Netplan with ethernet as primary (metric 100) and WiFi as automatic fallback (metric 200).

```yaml
network:
  version: 2
  ethernets:
    enp8s0:
      dhcp4: true
      routes:
        - to: default
          metric: 100
  wifis:
    wlo1:
      dhcp4: true
      optional: true
      routes:
        - to: default
          metric: 200
```

**Lesson learned:** Metric values determine route priority — lower is better.

---

### 2. SSH Connection Timeout After Ethernet Switch

**Problem:** SSH connections to the ethernet IP hung indefinitely.

**Diagnosis:** The connection was established but authentication took forever.

**Solution:** Added `UseDNS no` to `/etc/ssh/sshd_config` and restarted SSH service.

**Lesson learned:** SSH's reverse DNS lookup can cause significant delays when DNS isn't properly configured.

---

### 3. Remote Access Outside Home Network (The WireGuard Saga)

**Problem:** WireGuard VPN wouldn't connect from mobile network — no packets arrived at the server.

**Diagnosis steps:**
1. Added UFW firewall rule for UDP 51820
2. Configured port forwarding in router
3. Ran `tcpdump -i any udp port 51820` — zero incoming packets
4. Checked WAN IP — discovered I was behind double NAT

**Root cause:** 4G/5G router with CGNAT — ISP blocks all inbound traffic regardless of port forwarding rules.

**Workaround:** Installed Tailscale — working remote access within 10 minutes.

**Lesson learned:** Always verify WAN IP and NAT situation BEFORE debugging firewalls. Would have saved hours of troubleshooting.

---

### 4. Tailscale DNS Conflict

**Problem:** After Tailscale installation, external DNS resolution stopped working entirely.

**Cause:** Tailscale's MagicDNS hijacked the system resolver.

**Solution:** 
```bash
tailscale up --accept-dns=false
```

**Lesson learned:** Mesh VPN tools often override DNS settings — check this immediately after installation.

---

### 5. Nginx Port Conflict

**Problem:** Nginx failed to start — port 80 was already in use.

**Cause:** AdGuard Home claimed the same port.

**Solution:** Deprioritized AdGuard Home for now; will revisit when fiber connection is installed.

---

## Current State

### Running Services
- **Docker + Docker Compose** — Container orchestration
- **n8n** — Workflow automation platform with PostgreSQL backend (port 5678)
- **Nginx** — Reverse proxy
- **Tailscale** — Mesh VPN for remote access

### Security Implementation
- UFW firewall with documented rules
- fail2ban for SSH brute-force protection
- SSH key-only authentication (password auth disabled)
- Custom health monitoring scripts with Telegram alerts

### Monitoring
Bash scripts running via cron that alert on:
- Disk space >85%
- CPU temperature >75°C
- RAM usage >90%
- Docker container crashes
- System reboots
- Network connectivity loss >5 minutes

---

## Key Takeaways

1. **Check network topology first** — Understanding your NAT situation saves hours of firewall debugging
2. **Tailscale is magic** — When traditional port forwarding fails, mesh VPNs just work
3. **Ethernet > WiFi for servers** — Lower latency, no packet loss, more reliable SSH sessions
4. **Always have a fallback** — Dual-network config means you never lock yourself out
5. **Monitor everything** — If you're not watching it, you won't know when it breaks

---

## Next Steps

- [ ] Fiber internet installation (proper public IPv4 for real port forwarding)
- [ ] Migrate automation scripts from Windows to server
- [ ] Implement proper backup strategy (Restic/Borg)
- [ ] SSL certificates via Let's Encrypt once public access works

---

## Tech Stack

| Category | Technology |
|----------|------------|
| OS | Ubuntu Server 24.04 LTS |
| Containers | Docker, Docker Compose |
| Automation | n8n |
| Database | PostgreSQL 16 |
| Reverse Proxy | Nginx |
| VPN | Tailscale (WireGuard-based) |
| Firewall | UFW |
| Security | fail2ban |
| Monitoring | Custom bash scripts + Telegram API |

---

*This is part of my journey building KAI Automation Systems — an AI automation consultancy focused on workflow automation, API integration, and system orchestration.*
