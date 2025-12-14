#!/bin/bash
#
# Network Connectivity Check Script
# Alerts when network is down for more than 5 minutes
#
# Installation:
#   1. Update TELEGRAM_BOT_TOKEN and TELEGRAM_CHAT_ID below
#   2. chmod +x network-check.sh
#   3. Add to crontab: * * * * * /opt/monitoring/network-check.sh

# === CONFIGURATION ===
TELEGRAM_BOT_TOKEN="your_bot_token_here"
TELEGRAM_CHAT_ID="your_chat_id_here"
PING_TARGET="8.8.8.8"
STATE_FILE="/tmp/network-down-state"
DOWN_THRESHOLD=300  # seconds (5 minutes)

# === MAIN ===
HOSTNAME=$(hostname)

if ! ping -c 3 -W 5 "$PING_TARGET" > /dev/null 2>&1; then
    # Network is down
    if [ ! -f "$STATE_FILE" ]; then
        # First detection, mark timestamp
        date +%s > "$STATE_FILE"
    else
        # Check if down for >5 minutes
        down_since=$(cat "$STATE_FILE")
        current_time=$(date +%s)
        down_duration=$((current_time - down_since))
        
        if [ "$down_duration" -gt "$DOWN_THRESHOLD" ]; then
            # Only alert once
            if [ ! -f "${STATE_FILE}.alerted" ]; then
                curl -s -X POST "https://api.telegram.org/bot$TELEGRAM_BOT_TOKEN/sendMessage" \
                    -d chat_id="$TELEGRAM_CHAT_ID" \
                    -d text="🌐 *Network Connectivity Loss*

Server: $HOSTNAME
Duration: >5 minutes
Ping target: $PING_TARGET

Network unreachable!" \
                    -d parse_mode="Markdown" > /dev/null
                touch "${STATE_FILE}.alerted"
            fi
        fi
    fi
else
    # Network is up, cleanup state files
    rm -f "$STATE_FILE" "${STATE_FILE}.alerted"
fi
