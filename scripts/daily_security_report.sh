#!/bin/bash
source ~/siem/termux_siem_config

LOG_FILE="$DAILY_SECURITY_REPORT_LOG"
> "$LOG_FILE"

echo "========================================" >> "$LOG_FILE"
echo "TERMUX DAILY SECURITY REPORT" >> "$LOG_FILE"
echo "Date: $(date '+%Y-%m-%d %H:%M:%S')" >> "$LOG_FILE"
echo "========================================" >> "$LOG_FILE"

# Include sensitive cleaner log
if [ -f "$SENSITIVE_CLEANER_LOG" ]; then
    echo "" >> "$LOG_FILE"
    echo "--- SENSITIVE DATA CLEANUP ---" >> "$LOG_FILE"
    tail -5 "$SENSITIVE_CLEANER_LOG" >> "$LOG_FILE" 2>/dev/null
fi

# Include login monitor log
if [ -f "$LOG_MONITOR_LOG" ]; then
    echo "" >> "$LOG_FILE"
    echo "--- LOGIN MONITORING ---" >> "$LOG_FILE"
    tail -5 "$LOG_MONITOR_LOG" >> "$LOG_FILE" 2>/dev/null
fi

# Include integrity checker log
if [ -f "$INTEGRITY_CHECKER_LOG" ]; then
    echo "" >> "$LOG_FILE"
    echo "--- FILE INTEGRITY ---" >> "$LOG_FILE"
    tail -5 "$INTEGRITY_CHECKER_LOG" >> "$LOG_FILE" 2>/dev/null
fi

# Include permission auditor log
if [ -f "$PERMISSION_AUDIT_LOG" ]; then
    echo "" >> "$LOG_FILE"
    echo "--- PERMISSION AUDIT ---" >> "$LOG_FILE"
    tail -5 "$PERMISSION_AUDIT_LOG" >> "$LOG_FILE" 2>/dev/null
fi

# Count alerts (fixed: force numeric values)
TOTAL_ALERTS=0
for alert_file in "$SIEM_LOGS_DIR"/{permission_alerts,suspicious_scan,integrity_checker,login_monitor}.log; do
    if [ -f "$alert_file" ]; then
        ALERTS=$(grep -c "ALERT:" "$alert_file" 2>/dev/null)
        ALERTS=${ALERTS:-0}  # Default to 0 if empty
        TOTAL_ALERTS=$((TOTAL_ALERTS + ALERTS))
    fi
done

echo "" >> "$LOG_FILE"
echo "========================================" >> "$LOG_FILE"
echo "SUMMARY: Total security alerts today: $TOTAL_ALERTS" >> "$LOG_FILE"
echo "========================================" >> "$LOG_FILE"

echo "Daily security report generated: $LOG_FILE"
echo "Security alerts: $TOTAL_ALERTS"  # Metric for dashboard
