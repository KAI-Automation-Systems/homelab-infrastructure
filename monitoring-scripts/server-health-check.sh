#!/bin/bash
#
# Server Health Check Script
# Monitors critical system metrics and sends Telegram alerts
#
# Installation:
#   1. Update TELEGRAM_BOT_TOKEN and TELEGRAM_CHAT_ID below
#   2. chmod +x server-health-check.sh
#   3. Add to crontab: */5 * * * * /opt/monitoring/server-health-check.sh
#
# Prerequisites:
#   - lm-sensors (for CPU temperature): sudo apt install lm-sensors

# === CONFIGURATION ===
TELEGRAM_BOT_TOKEN="your_bot_token_here"
TELEGRAM_CHAT_ID="your_chat_id_here"
HOSTNAME=$(hostname)

# Thresholds
DISK_THRESHOLD=85      # Percentage
TEMP_THRESHOLD=75      # Celsius
RAM_THRESHOLD=90       # Percentage

# Critical containers to monitor (space-separated)
CRITICAL_CONTAINERS="n8n vault"

# === FUNCTIONS ===

send_alert() {
    local message="🚨 *Server Alert: $HOSTNAME*\n\n$1"
    curl -s -X POST "https://api.telegram.org/bot$TELEGRAM_BOT_TOKEN/sendMessage" \
        -d chat_id="$TELEGRAM_CHAT_ID" \
        -d text="$message" \
        -d parse_mode="Markdown" > /dev/null
}

# 1. Disk space check
check_disk() {
    local usage=$(df / | tail -1 | awk '{print $5}' | sed 's/%//')
    if [ "$usage" -gt "$DISK_THRESHOLD" ]; then
        send_alert "⚠️ Disk space: ${usage}% used\nPartition: /\nAction required!"
    fi
}

# 2. CPU temperature check
check_cpu_temp() {
    if command -v sensors &> /dev/null; then
        local temp=$(sensors 2>/dev/null | grep -i 'Package id 0\|Core 0' | head -1 | awk '{print $4}' | sed 's/+//;s/°C//' | cut -d'.' -f1)
        if [ ! -z "$temp" ] && [ "$temp" -gt "$TEMP_THRESHOLD" ]; then
            send_alert "🔥 CPU temperature: ${temp}°C\nThreshold exceeded!"
        fi
    fi
}

# 3. RAM usage check
check_ram() {
    local usage=$(free | grep Mem | awk '{printf "%.0f", ($3/$2) * 100}')
    if [ "$usage" -gt "$RAM_THRESHOLD" ]; then
        send_alert "💾 RAM usage: ${usage}%\nMemory almost full!"
    fi
}

# 4. Docker containers check
check_docker_containers() {
    for container in $CRITICAL_CONTAINERS; do
        if docker ps -a --format '{{.Names}}' | grep -q "^${container}$"; then
            local status=$(docker inspect -f '{{.State.Status}}' "$container" 2>/dev/null)
            if [ "$status" != "running" ]; then
                send_alert "🐳 Container '$container' is STOPPED\nStatus: $status"
            fi
        fi
    done
}

# 5. Failed systemd services check
check_failed_services() {
    local failed=$(systemctl list-units --state=failed --no-pager --no-legend | wc -l)
    if [ "$failed" -gt 0 ]; then
        local services=$(systemctl list-units --state=failed --no-pager --no-legend | awk '{print $1}')
        send_alert "⚙️ Failed systemd services: $failed\n\nServices:\n$services"
    fi
}

# === MAIN ===
check_disk
check_cpu_temp
check_ram
check_docker_containers
check_failed_services
