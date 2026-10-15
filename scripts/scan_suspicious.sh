#!/bin/bash
source ~/siem/termux_siem_config

LOG_FILE="$SUSPICIOUS_SCAN_LOG"
> "$LOG_FILE"

echo "=== Suspicious Files Scan: $(date) ===" >> "$LOG_FILE"
echo "" >> "$LOG_FILE"

SUSPICIOUS_COUNT=0

for dir in "${SCAN_DIRS[@]}"; do
    if [ -d "$dir" ]; then
        echo "Scanning: $dir" >> "$LOG_FILE"
        while IFS= read -r file; do
            [ -z "$file" ] && continue  # Skip empty filenames
            # Skip files larger than 100MB (adjust as needed)
            MAX_FILE_SIZE=$((100 * 1024 * 1024))  # 100MB in bytes
            FILE_SIZE=$(stat -c %s "$file" 2>/dev/null || echo "0")
            if [ "$FILE_SIZE" -gt "$MAX_FILE_SIZE" ]; then
              echo "⏭️  Skipping large file: $file (size: $FILE_SIZE bytes)" >> "$LOG_FILE"
              continue
            fi
            for pattern in "${SUSPICIOUS_PATTERNS[@]}"; do
                if [[ "$file" == *$pattern* ]]; then
                    echo "🚨 Suspicious file: $file" >> "$LOG_FILE"
                    SUSPICIOUS_COUNT=$((SUSPICIOUS_COUNT + 1))
                    # Threat intelligence check
                    if [ -f "$file" ] && [ -f "$THREAT_INTEL_DB" ]; then
                        FILE_HASH=$(sha256sum "$file" | awk '{print $1}')
                        if grep -q "$FILE_HASH" "$THREAT_INTEL_DB"; then
                            echo "🚨 MALICIOUS FILE: $file (hash: $FILE_HASH)" >> "$LOG_FILE"
                            mkdir -p "$QUARANTINE_DIR"
                            mv "$file" "$QUARANTINE_DIR/" 2>/dev/null
                        fi
                    fi
                    break
                fi
            done
        done < <(find "$dir" -type f 2>/dev/null)
    else
        echo "⚠️ Directory not accessible: $dir" >> "$LOG_FILE"
    fi
done

echo "" >> "$LOG_FILE"
echo "Scan complete. Found $SUSPICIOUS_COUNT suspicious files." >> "$LOG_FILE"
echo "Results saved to $LOG_FILE."
echo "Found $SUSPICIOUS_COUNT"  # Metric for dashboard
