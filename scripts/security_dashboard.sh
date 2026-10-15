#!/bin/bash
source ~/siem/termux_siem_config

# --- Helper Function for ASCII Bar Charts (FIXES ALL PRINTF ERRORS) ---
bar_chart() {
    local val=${1:-0}  # Default to 0 if empty
    # Ensure val is a positive integer (fallback to 1 if invalid)
    if ! [[ "$val" =~ ^[0-9]+$ ]]; then
        val=1
    elif [ "$val" -eq 0 ]; then
        val=1
    fi
    printf '%*s' "$val" | tr ' ' '#'
}
# --- Initialize Metrics ---
ORGANIZED_FILES=0
SUSPICIOUS_FILES=0
AUDITED_PERMISSIONS=0
CLEANED_CACHE=0
CLEARED_CLIPBOARD=0
SECURITY_ALERTS=0
MODIFIED_FILES=0
ACTIVE_SESSIONS=0
VPN_ACTIVE=0
UNKNOWN_PROCESSES=0
UNUSUAL_PORTS=0

# --- Clear Dashboard Log ---
> "$SECURITY_DASHBOARD_LOG"

# --- Log Function with Timestamps ---
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> "$SECURITY_DASHBOARD_LOG"
}

# --- Header ---
log "===== Security Dashboard - $(date) ====="
log ""

# --- Scripts to Run ---
SCRIPTS=(
    "update_threat_intel.sh"
    "permission_auditor.sh"
    "scan_suspicious.sh"
    "sensitive_cleaner.sh"
    "clean_cache.sh"
    "clear_clipboard.sh"
    "daily_security_report.sh"
    "integrity_checker.sh"
    "log_monitor.sh"
    "vpn_monitor.sh"
    "network_monitor.sh"
    "process_monitor.sh"
)

# --- Run Each Script ---
for script in "${SCRIPTS[@]}"; do
    SCRIPT_PATH="$SIEM_SCRIPTS_DIR/$script"
    log "--- Running $script at $(date) ---"

    if [ -f "$SCRIPT_PATH" ]; then
        SCRIPT_OUTPUT=$(bash "$SCRIPT_PATH" 2>&1)
        echo "$SCRIPT_OUTPUT" >> "$SECURITY_DASHBOARD_LOG"

        # --- Extract Metrics ---
        case "$script" in
            "permission_auditor.sh")
                AUDITED_PERMISSIONS=$(echo "$SCRIPT_OUTPUT" | grep -oP 'World-writable: \K[0-9]+' || echo "0")
                ;;
            "scan_suspicious.sh")
                SUSPICIOUS_FILES=$(echo "$SCRIPT_OUTPUT" | grep -oP 'Found \K[0-9]+' || echo "0")
                ;;
            "clean_cache.sh")
                CLEANED_CACHE=$(echo "$SCRIPT_OUTPUT" | grep -oP 'Cache cleaned: \K[0-9]+' || echo "0")
                ;;
            "clear_clipboard.sh")
                CLEARED_CLIPBOARD=$(echo "$SCRIPT_OUTPUT" | grep -oP 'Clipboard cleared: \K[0-9]+' || echo "0")
                ;;
            "daily_security_report.sh")
                SECURITY_ALERTS=$(echo "$SCRIPT_OUTPUT" | grep -oP 'Security alerts: \K[0-9]+' || echo "0")
                ;;
            "integrity_checker.sh")
                MODIFIED_FILES=$(echo "$SCRIPT_OUTPUT" | grep -oP 'Modified files: \K[0-9]+' || echo "0")
                ;;
            "log_monitor.sh")
                ACTIVE_SESSIONS=$(echo "$SCRIPT_OUTPUT" | grep -oP 'Active SSH sessions: \K[0-9]+' || echo "0")
                ;;
            "vpn_monitor.sh")
                VPN_STATUS=$(echo "$SCRIPT_OUTPUT" | grep -oP 'VPN status: \K\w+' || echo "UNKNOWN")
                [ "$VPN_STATUS" = "ACTIVE" ] && VPN_ACTIVE=1 || VPN_ACTIVE=0
                ;;
            "network_monitor.sh")
                UNUSUAL_PORTS=$(echo "$SCRIPT_OUTPUT" | grep -oP 'Network alerts: \K[0-9]+' || echo "0")
                ;;
            "process_monitor.sh")
                UNKNOWN_PROCESSES=$(echo "$SCRIPT_OUTPUT" | grep -oP 'Unknown processes: \K[0-9]+' || echo "0")
                ;;
        esac

        log "✅ $script completed"
    else
        log "❌ Script not found: $SCRIPT_PATH"
    fi
    echo "" >> "$SECURITY_DASHBOARD_LOG"
done

# --- Log Correlation ---
if [ "$SUSPICIOUS_FILES" -gt 0 ] && [ "$AUDITED_PERMISSIONS" -gt 0 ]; then
    log "🚨 CRITICAL: Suspicious files AND permission issues detected!"
    termux-notification --title "🚨 CRITICAL SECURITY ALERT" --content "Check dashboard immediately!" --id critical_alert --priority high
fi

if [ "$SUSPICIOUS_FILES" -gt 5 ]; then
    log "🚨 HIGH: More than 5 suspicious files found!"
    termux-notification --title "🚨 HIGH ALERT" --content "6+ suspicious files detected!" --id high_alert --priority high
fi

# --- Check for Failed Scripts ---
FAILED_SCRIPTS=0
for script in "${SCRIPTS[@]}"; do
    if ! grep -q "✅ $script completed" "$SECURITY_DASHBOARD_LOG"; then
        FAILED_SCRIPTS=$((FAILED_SCRIPTS + 1))
    fi
done
if [ "$FAILED_SCRIPTS" -gt 0 ]; then
    log "⚠️  WARNING: $FAILED_SCRIPTS scripts failed to run!"
    termux-notification --title "⚠️ SIEM Warning" --content "$FAILED_SCRIPTS scripts failed!" --id siem_warning --priority high
fi

# --- Aggregate All Logs ---
cat "$SIEM_LOGS_DIR"/*.log > "$SIEM_LOGS_DIR/all_logs_$(date +%Y-%m-%d).log" 2>/dev/null

# --- Prepend Summary with ASCII Bar Charts ---
{
    log "===== SUMMARY ====="
    log "Suspicious files found: $SUSPICIOUS_FILES $(bar_chart "$SUSPICIOUS_FILES")"
    log "Permissions audited: $AUDITED_PERMISSIONS $(bar_chart "$AUDITED_PERMISSIONS")"
    log "Cache cleaned: $CLEANED_CACHE $(bar_chart "$CLEANED_CACHE")"
    log "Clipboard cleared: $CLEARED_CLIPBOARD $(bar_chart "$CLEARED_CLIPBOARD")"
    log "Security alerts: $SECURITY_ALERTS $(bar_chart "$SECURITY_ALERTS")"
    log "Modified files: $MODIFIED_FILES $(bar_chart "$MODIFIED_FILES")"
    log "Active SSH sessions: $ACTIVE_SESSIONS $(bar_chart "$ACTIVE_SESSIONS")"
    log "VPN active: $VPN_ACTIVE $(bar_chart "$VPN_ACTIVE")"
    log "Unknown processes: $UNKNOWN_PROCESSES $(bar_chart "$UNKNOWN_PROCESSES")"
    log "Unusual ports: $UNUSUAL_PORTS $(bar_chart "$UNUSUAL_PORTS")"
    echo "" >> "$SECURITY_DASHBOARD_LOG"
    cat "$SECURITY_DASHBOARD_LOG"
} > "$SECURITY_DASHBOARD_LOG.tmp" && mv "$SECURITY_DASHBOARD_LOG.tmp" "$SECURITY_DASHBOARD_LOG"

# --- Log File Paths Reference ---
log ""
log "===== Log File Paths (for reference) ====="
log "All logs are stored in: $SIEM_LOGS_DIR"
log "   - Suspicious files scan: $SUSPICIOUS_SCAN_LOG"
log "   - Sensitive cleaner: $SENSITIVE_CLEANER_LOG"
log "   - Permission auditor: $PERMISSION_AUDIT_LOG"
log "   - Daily security report: $DAILY_SECURITY_REPORT_LOG"
log "   - Integrity checker: $INTEGRITY_CHECKER_LOG"
log "   - Login monitor: $LOG_MONITOR_LOG"
log "   - Cleanup: $CLEANUP_LOG"
log "   - Clipboard: $CLIPBOARD_LOG"
log "   - VPN monitor: $VPN_MONITOR_LOG"
log "   - Network monitor: $NETWORK_MONITOR_LOG"
log "   - Process monitor: $PROCESS_MONITOR_LOG"

# --- Clean Up Old Logs ---
find "$HOME" -name "security_dashboard.log" -mtime +7 -delete

# --- Notification ---
termux-notification --title "🛡️ Security Dashboard Updated" --content "Run: cat $SECURITY_DASHBOARD_LOG" --id security_dashboard --priority high
