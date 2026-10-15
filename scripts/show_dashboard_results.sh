#!/bin/bash
source ~/siem/termux_siem_config

# Run the dashboard and capture the summary
bash ~/siem/scripts/security_dashboard.sh > /dev/null 2>&1
SUMMARY=$(grep -A 10 "===== SUMMARY =====" ~/siem/logs/security_dashboard.log | tail -n +2 | head -n 10)

# Show the summary in a dialog
termux-gui-dialog \
    --title "🛡️ Security Dashboard Results" \
    --title-size 20 \
    label "$SUMMARY" \
    --no-cancel-outside
