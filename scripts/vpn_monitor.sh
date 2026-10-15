#!/bin/bash
source ~/siem/termux_siem_config

LOG_FILE="$SIEM_LOGS_DIR/vpn_monitor_$(date +%Y-%m-%d).log"
> "$LOG_FILE"

if ifconfig | grep -q "tun0"; then
    echo "VPN is ACTIVE at $(date)" >> "$LOG_FILE"
    echo "VPN status: ACTIVE"  # Metric for dashboard
else
    echo "VPN is INACTIVE at $(date)" >> "$LOG_FILE"
    echo "VPN status: INACTIVE"  # Metric for dashboard
fi
