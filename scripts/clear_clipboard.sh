#!/bin/bash
source ~/siem/termux_siem_config

# Ensure log directory exists
mkdir -p "$SIEM_LOGS_DIR"

# Clear clipboard
termux-clipboard-set "" 2>/dev/null

# Log action with timestamp
echo "[$(date '+%Y-%m-%d %H:%M:%S')] Clipboard cleared." >> "$CLIPBOARD_LOG"
echo "Clipboard cleared: 1"  # Metric for dashboard
