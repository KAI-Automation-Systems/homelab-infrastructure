#!/bin/bash
#
# Reboot Alert Script
# Sends notification when server reboots
#
# Installation:
#   1. Update TELEGRAM_BOT_TOKEN and TELEGRAM_CHAT_ID below
#   2. chmod +x reboot-alert.sh
#   3. Add to crontab: @reboot sleep 60 && /opt/monitoring/reboot-alert.sh

# === CONFIGURATION ===
TELEGRAM_BOT_TOKEN="your_bot_token_here"
TELEGRAM_CHAT_ID="your_chat_id_here"

# === MAIN ===
HOSTNAME=$(hostname)
UPTIME=$(uptime -p)
BOOT_TIME=$(who -b | awk '{print $3, $4}')

curl -s -X POST "https://api.telegram.org/bot$TELEGRAM_BOT_TOKEN/sendMessage" \
    -d chat_id="$TELEGRAM_CHAT_ID" \
    -d text="🔄 *Server Reboot: $HOSTNAME*

System has restarted.
Boot time: $BOOT_TIME
Uptime: $UPTIME

Check if all services are running correctly." \
    -d parse_mode="Markdown" > /dev/null
