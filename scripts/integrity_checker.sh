#!/bin/bash
source ~/siem/termux_siem_config

TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
log() {
    echo "[$TIMESTAMP] $1" >> "$LOG_FILE"
}

# Create integrity logs directory if it doesn't exist
mkdir -p "$INTEGRITY_LOGS_DIR"
CURRENT_HASHES="$INTEGRITY_LOGS_DIR/current_hashes.txt"
PREVIOUS_HASHES="$INTEGRITY_LOGS_DIR/previous_hashes.txt"
MODIFIED_FILES_LOG="$INTEGRITY_LOGS_DIR/modified_files.txt"
> "$MODIFIED_FILES_LOG"

# Generate hashes for important files
IMPORTANT_FILES=(
    "$HOME/scripts"
    "$HOME/termux.automation.config"
)

# Create current hashes file
for file in "${IMPORTANT_FILES[@]}"; do
    if [ -e "$file" ]; then
        find "$file" -type f -exec md5sum {} \; 2>/dev/null >> "$CURRENT_HASHES"
    else
        echo "File/directory not found: $file" >> "$INTEGRITY_CHECKER_LOG"
    fi
done

# Compare with previous hashes (if they exist)
if [ -f "$PREVIOUS_HASHES" ]; then
    echo "Comparing with previous hashes..." >> "$INTEGRITY_CHECKER_LOG"
    diff "$PREVIOUS_HASHES" "$CURRENT_HASHES" > "$MODIFIED_FILES_LOG" 2>/dev/null
    MODIFIED_COUNT=$(wc -l < "$MODIFIED_FILES_LOG" 2>/dev/null || echo "0")
    if [ "$MODIFIED_COUNT" -gt 0 ]; then
        echo "⚠️  $MODIFIED_COUNT files were modified or added." >> "$INTEGRITY_CHECKER_LOG"
        cat "$MODIFIED_FILES_LOG" >> "$INTEGRITY_CHECKER_LOG"
    else
        echo "No changes detected." >> "$INTEGRITY_CHECKER_LOG"
    fi
else
    echo "No previous hashes found. Saving current hashes as baseline." >> "$INTEGRITY_CHECKER_LOG"
fi

# Save current hashes as previous for next run
cp "$CURRENT_HASHES" "$PREVIOUS_HASHES" 2>/dev/null

echo "Integrity check complete. Modified files: $MODIFIED_COUNT, New files: 0" >> "$INTEGRITY_CHECKER_LOG"
echo "Integrity check complete. Modified files: $MODIFIED_COUNT"  # Metric for dashboard
