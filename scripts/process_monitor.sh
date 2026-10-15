#!/bin/bash
source ~/siem/termux_siem_config

LOG_FILE="$SIEM_LOGS_DIR/process_monitor_$(date +%Y-%m-%d).log"
> "$LOG_FILE"

# Known safe processes (customize)
SAFE_PROCESSES=("bash" "sh" "zsh" "termux" "sshd" "ps" "grep" "cat" "find")

# Log all processes
echo "=== Running Processes at $(date) ===" >> "$LOG_FILE"
ps aux >> "$LOG_FILE" 2>/dev/null

# Alert on unknown processes
UNKNOWN_PROCESSES=0
ps aux | awk '{print $11}' | while read -r proc; do
    if [[ ! " ${SAFE_PROCESSES[@]} " =~ " $proc " ]]; then
        echo "🚨 Unknown process: $proc" >> "$LOG_FILE"
        UNKNOWN_PROCESSES=$((UNKNOWN_PROCESSES + 1))
    fi
done

echo "Process monitoring complete. Unknown processes: $UNKNOWN_PROCESSES"
echo "Unknown processes: $UNKNOWN_PROCESSES"  # Metric for dashboard
