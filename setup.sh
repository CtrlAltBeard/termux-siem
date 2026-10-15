#!/bin/bash
# SIEM Setup Script

echo "🛡️ Setting up Termux SIEM..."

# Create directories
echo "📁 Creating directories..."
mkdir -p ~/siem/{scripts,logs,quarantine,intel}

# Check if scripts exist
if [ ! -f ~/siem/scripts/security_dashboard.sh ]; then
    echo "❌ Error: Scripts not found in ~/siem/scripts/"
    echo "   Ensure all scripts are present and try again."
    exit 1
fi

# Check if config exists
if [ ! -f ~/siem/termux_siem_config ]; then
    echo "❌ Error: Config file not found in ~/siem/"
    echo "   Ensure termux_siem_config is present and try again."
    exit 1
fi

# Install dependencies
echo "📦 Installing dependencies (if needed)..."
pkg update -y && pkg upgrade -y
pkg install -y cronie termux-api

# Set up cron
echo "⏰ Setting up cron example..."
CRON_FILE="/tmp/siem_cron"
echo "0 2 * * * ~/siem/scripts/security_dashboard.sh" > "$CRON_FILE"
echo "" >> "$CRON_FILE"
echo "# Add more cron jobs as needed:" >> "$CRON_FILE"
echo "# 0 */6 * * * ~/siem/scripts/update_threat_intel.sh" >> "$CRON_FILE"
crontab "$CRON_FILE"
rm "$CRON_FILE"

# Run initial threat intel update
echo "🌍 Updating threat intelligence DB..."
bash ~/siem/scripts/update_threat_intel.sh

echo "✅ Setup complete!"
echo ""
echo "To run manually:"
echo "  bash ~/siem/scripts/security_dashboard.sh"
echo ""
echo "To schedule automatic runs:"
echo "  crontab -e"
