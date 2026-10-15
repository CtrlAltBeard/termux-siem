#!/bin/bash
source ~/siem/termux_siem_config

# Ensure log directory exists
mkdir -p "$SIEM_LOGS_DIR"

# Clean cache
rm -rf "$HOME/.cache"/* 2>/dev/null
rm -rf "$HOME/.local/share/Trash"/* 2>/dev/null

# Log action with timestamp
echo "[$(date '+%Y-%m-%d %H:%M:%S')] Cache cleaned." >> "$CLEANUP_LOG"
echo "Cache cleaned: 1"  # Metric for dashboard
