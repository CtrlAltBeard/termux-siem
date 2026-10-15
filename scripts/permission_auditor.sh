#!/bin/bash
source ~/siem/termux_siem_config

LOG_FILE="$PERMISSION_AUDIT_LOG"
ALERT_FILE="$PERMISSION_ALERTS_FILE.log"  # Added .log extension
TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

log_event() {
    echo "[$TIMESTAMP] $1" >> "$LOG_FILE"
}

log_event "=== Permission Audit Started ==="

# Initialize counters
WORLD_WRITABLE=0
UNUSUAL_PERMS=0
SUSPICIOUS_EXEC=0
BAD_SSH_PERMS=0
SUID_BINARIES=0

# Check for world-writable files (security risk)
WORLD_WRITABLE=$(find "$HOME" -type f -perm -002 2>/dev/null | wc -l)
if [ "$WORLD_WRITABLE" -gt 0 ]; then
    log_event "⚠️  ALERT: Found $WORLD_WRITABLE world-writable files"
    echo "[$TIMESTAMP] World-writable files:" >> "$ALERT_FILE"
    find "$HOME" -type f -perm -002 2>/dev/null >> "$ALERT_FILE"
fi

# Check for executable files in sensitive directories
if [ -d "$HOME/.ssh" ]; then
    SUSPICIOUS_EXEC=$(find "$HOME/.ssh" "$HOME/.local/bin" -type f -executable 2>/dev/null | wc -l)
    if [ "$SUSPICIOUS_EXEC" -gt 0 ]; then
        log_event "⚠️  Executable files in sensitive directories: $SUSPICIOUS_EXEC"
    fi
fi

# Check for files with unusual permissions (e.g., 777)
UNUSUAL_PERMS=$(find "$HOME" -type f -perm 777 2>/dev/null | wc -l)
if [ "$UNUSUAL_PERMS" -gt 0 ]; then
    log_event "⚠️  Files with 777 permissions: $UNUSUAL_PERMS"
    echo "[$TIMESTAMP] Files with 777 permissions:" >> "$ALERT_FILE"
    find "$HOME" -type f -perm 777 2>/dev/null >> "$ALERT_FILE"
fi

# Check SSH key permissions (must be 600)
if [ -d "$HOME/.ssh" ]; then
    BAD_SSH_PERMS=$(find "$HOME/.ssh" -type f ! -perm 600 2>/dev/null | wc -l)
    if [ "$BAD_SSH_PERMS" -gt 0 ]; then
        log_event "⚠️  ALERT: SSH keys with incorrect permissions: $BAD_SSH_PERMS"
        find "$HOME/.ssh" -type f ! -perm 600 2>/dev/null | xargs chmod 600
        log_event "Fixed SSH key permissions"
    fi
fi

# Check for SUID/SGID binaries (potential privilege escalation vectors)
SUID_BINARIES=$(find "$HOME" -type f \( -perm -4000 -o -perm -2000 \) 2>/dev/null | wc -l)
if [ "$SUID_BINARIES" -gt 0 ]; then
    log_event "⚠️  Found $SUID_BINARIES SUID/SGID binaries (potential risk)"
fi

log_event "=== Permission Audit Complete ==="
echo "Permission audit complete. World-writable: $WORLD_WRITABLE, Unusual perms: $UNUSUAL_PERMS"
