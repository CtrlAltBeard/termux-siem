#!/bin/bash
source ~/siem/termux_siem_config

LOG_FILE="$SENSITIVE_CLEANER_LOG"
TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

log_action() {
    echo "[$TIMESTAMP] $1" >> "$LOG_FILE"
}

log_action "=== Sensitive Data Cleanup Started ==="

# Clean temporary files
if [ -d "$HOME/.cache" ]; then
    rm -rf "$HOME/.cache"/* 2>/dev/null
    log_action "Cleaned: ~/.cache"
fi

# Clear bash/shell history
history -c 2>/dev/null
if [ -f "$HOME/.bash_history" ]; then
    cat /dev/null > "$HOME/.bash_history"
    log_action "Cleared: Shell history"
fi
if [ -f "$HOME/.sh_history" ]; then
    cat /dev/null > "$HOME/.sh_history"
    log_action "Cleared: Shell history"
fi

# Clean wget history
if [ -f "$HOME/.wget-hsts" ]; then
    cat /dev/null > "$HOME/.wget-hsts"
    log_action "Cleared: Wget history"
fi

# Clean less history
if [ -f "$HOME/.lesshst" ]; then
    cat /dev/null > "$HOME/.lesshst"
    log_action "Cleared: Less history"
fi

# Clean pip cache (if used)
if [ -d "$HOME/.cache/pip" ]; then
    rm -rf "$HOME/.cache/pip"/* 2>/dev/null
    log_action "Cleaned: pip cache"
fi

# Clean npm cache (if used)
if [ -d "$HOME/.npm" ]; then
    rm -rf "$HOME/.npm"/* 2>/dev/null
    log_action "Cleaned: npm cache"
fi

# Securely wipe recent files list
if [ -f "$HOME/.local/share/recently-used.xbel" ]; then
    cat /dev/null > "$HOME/.local/share/recently-used.xbel"
    log_action "Cleared: Recent files"
fi

# Clean temporary Termux files
if [ -d "$PREFIX/tmp" ]; then
    rm -rf "$PREFIX/tmp"/* 2>/dev/null
    log_action "Cleaned: Termux temp directory"
fi

# Clear environment variables that may contain sensitive data
unset SSH_ASKPASS 2>/dev/null
unset AWS_SECRET_ACCESS_KEY 2>/dev/null
unset ANDROID_ADB_SERVER_PORT 2>/dev/null
log_action "Cleared: Sensitive environment variables"

log_action "=== Cleanup Complete ==="

# Clean up old log entries (older than 7 days)
if [ -f "$LOG_FILE" ]; then
    awk -v date=$(date -d "7 days ago" +%Y-%m-%d) '$0 > "["date' "$LOG_FILE" > "$LOG_FILE.tmp" && mv "$LOG_FILE.tmp" "$LOG_FILE"
fi

# Clean up old logs in $LOG_DIR (older than 7 days)
find "$LOG_DIR" -name "*.log" -mtime +7 -delete 2>/dev/null

echo "Sensitive data cleanup completed. Check $LOG_FILE for details."
