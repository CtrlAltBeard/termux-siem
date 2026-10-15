#!/bin/bash
source ~/siem/termux_siem_config

LOG_FILE="$SIEM_LOGS_DIR/login_monitor_$(date +%Y-%m-%d).log"
ALERT_FILE="$SIEM_LOGS_DIR/login_alerts.log"  # Fixed: Added .log extension
> "$LOG_FILE"

log_event() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> "$LOG_FILE"
}

log_event "=== Login monitoring check started ==="

# Monitor active SSH sessions
ACTIVE_SESSIONS=$(ps aux | grep -c "[s]shd" || echo "0")
log_event "Active SSH sessions: $ACTIVE_SESSIONS"

# Check for failed login attempts (simplified for Termux)
if [ -f "$SIEM_LOGS_DIR/permission_alerts.log" ]; then
    FAILED_ATTEMPTS=$(grep -c "ALERT:" "$LOG_DIR/permission_alerts.log" 2>/dev/null || echo "0")
    if [ "$FAILED_ATTEMPTS" -gt 0 ]; then
        log_event "⚠️  ALERT: $FAILED_ATTEMPTS security alerts detected"
        echo "[$(date '+%Y-%m-%d %H:%M:%S')] Failed attempts: $FAILED_ATTEMPTS" >> "$ALERT_FILE"
    fi
fi

log_event "=== Login monitoring check complete ==="
echo "Login monitoring complete. Check $LOG_FILE for details."
echo "Active SSH sessions: $ACTIVE_SESSIONS"  # Metric for dashboard
