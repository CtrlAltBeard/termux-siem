#!/bin/bash
source ~/siem/termux_siem_config

LOG_FILE="$SIEM_LOGS_DIR/network_monitor_$(date +%Y-%m-%d).log"
> "$LOG_FILE"

# Log active connections
echo "=== Network Connections at $(date) ===" >> "$LOG_FILE"
if command -v iftop &>/dev/null; then
    iftop -nN -t -s 1 >> "$LOG_FILE" 2>/dev/null
elif command -v netstat &>/dev/null; then
    netstat -tuln >> "$LOG_FILE" 2>/dev/null
else
    echo "No network tools available (install iftop/netstat)" >> "$LOG_FILE"
fi

# Alert on unusual ports (e.g., 4444, 31337)
UNUSUAL_PORTS=$(grep -E ':4444|:31337|:6667' "$LOG_FILE" | wc -l)
if [ "$UNUSUAL_PORTS" -gt 0 ]; then
    echo "🚨 ALERT: $UNUSUAL_PORTS unusual ports detected!" >> "$LOG_FILE"
    termux-notification --title "🚨 Unusual Network Activity" --content "$UNUSUAL_PORTS suspicious ports open!" --id network_alert --priority high
fi

echo "Network monitoring complete. Unusual ports: $UNUSUAL_PORTS"
echo "Network alerts: $UNUSUAL_PORTS"  # Metric for dashboard
