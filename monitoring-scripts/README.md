# Server Monitoring Scripts

Lightweight bash-based monitoring with Telegram alerts. No heavy dependencies, just cron jobs.

## Setup

### 1. Install lm-sensors (for CPU temperature monitoring)

```bash
sudo apt install lm-sensors -y
sudo sensors-detect --auto
```

### 2. Create monitoring directory

```bash
sudo mkdir -p /opt/monitoring
sudo cp *.sh /opt/monitoring/
sudo chmod +x /opt/monitoring/*.sh
```

### 3. Configure Telegram Bot

1. Create a bot via [@BotFather](https://t.me/botfather)
2. Get your chat ID via [@userinfobot](https://t.me/userinfobot)
3. Update `TELEGRAM_BOT_TOKEN` and `TELEGRAM_CHAT_ID` in each script

### 4. Add to crontab

```bash
crontab -e
```

Add these lines:

```cron
# Server health checks every 5 minutes
*/5 * * * * /opt/monitoring/server-health-check.sh

# Network check every minute
* * * * * /opt/monitoring/network-check.sh

# Reboot detection (runs once at boot after 60s delay)
@reboot sleep 60 && /opt/monitoring/reboot-alert.sh
```

## Scripts

| Script | Purpose | Schedule |
|--------|---------|----------|
| `server-health-check.sh` | Disk, CPU temp, RAM, Docker, systemd | Every 5 min |
| `network-check.sh` | Internet connectivity | Every 1 min |
| `reboot-alert.sh` | Notify on system reboot | At boot |

## Thresholds

Default thresholds (configurable in `server-health-check.sh`):

- Disk usage: >85%
- CPU temperature: >75°C
- RAM usage: >90%

## Testing

Test Telegram delivery:

```bash
/opt/monitoring/server-health-check.sh
```

Force a test alert by temporarily lowering thresholds.
