#!/bin/bash
source ~/siem/termux_siem_config

# Create directories if they don't exist
mkdir -p "$THREAT_INTEL_DIR"

# Local hash database
HASH_DB="$THREAT_INTEL_DB"
TEMP_HASH_DB="$THREAT_INTEL_DIR/malicious_hashes_temp.txt"

# Backup old hash DB if it exists
if [ -f "$THREAT_INTEL_DB" ]; then
    cp "$THREAT_INTEL_DB" "$THREAT_INTEL_DB.bak"
fi

# Fetch the latest hashes (with fallback to local cache)
fetch_hashes() {
    if command -v curl &>/dev/null; then
        curl -s -f "$THREAT_INTEL_URL" -o "$TEMP_HASH_DB" 2>/dev/null && return 0
    elif command -v wget &>/dev/null; then
        wget -q -O "$TEMP_HASH_DB" "$THREAT_INTEL_URL" 2>/dev/null && return 0
    fi
    return 1  # Failed to fetch
}

# Update the hash database
update_hash_db() {
    if fetch_hashes; then
        # Process the fetched file (example: extract SHA256 hashes)
        # This depends on the format of the source. For a simple text file with one hash per line:
        grep -E '^[a-f0-9]{64}$' "$TEMP_HASH_DB" > "$HASH_DB" 2>/dev/null
        rm -f "$TEMP_HASH_DB"
        echo "Threat intelligence DB updated from $THREAT_INTEL_URL"
    else
        echo "⚠️ Failed to fetch threat intelligence. Using local cache."
    fi

    # If no hashes were fetched and the local DB doesn't exist, create a minimal one
    if [ ! -f "$HASH_DB" ] || [ ! -s "$HASH_DB" ]; then
        echo "Creating minimal threat intelligence DB..."
        cat > "$HASH_DB" <<EOF
# Minimal threat intelligence DB (fallback)
# Format: SHA256_HASH|Description
EOF
    fi
}

# Check if we need to update (based on interval)
if [ ! -f "$HASH_DB" ] || [ -z "$(find "$HASH_DB" -mtime -$THREAT_INTEL_UPDATE_INTERVAL_DAYS 2>/dev/null)" ]; then
    update_hash_db
else
    echo "Threat intelligence DB is up to date."
fi

echo "Threat intelligence check complete. Hashes loaded: $(wc -l < "$HASH_DB" 2>/dev/null || echo "0")"
