#!/bin/bash
set -e

echo "Installing Tailscale..."
curl -fsSL https://tailscale.com/install.sh | sh

echo "Starting Tailscale daemon..."
sudo tailscaled > "$LOG_DIR/tailscaled.log" 2>&1 &
sleep 5

echo "================================================================================"
echo "🛑 ACTION REQUIRED: TAILSCALE LOGIN 🛑"
echo "Look below for the Tailscale login URL."
echo "Click the URL to authenticate. The workflow will pause until you log in."
echo "================================================================================"

sudo tailscale up

TS_IP=$(tailscale ip -4)
echo "================================================================================"
echo "✅ Tailscale connected successfully!"
echo "🌐 Your Tailscale IP for this environment is: $TS_IP"
echo "You can now connect to Ollama at: http://$TS_IP:11434"
echo "================================================================================"

# Export the IP to a file so other steps can use it if needed
echo "$TS_IP" > "$TEMP_DIR/tailscale_ip.txt"
