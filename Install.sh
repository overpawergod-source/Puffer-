#!/usr/bin/env bash
set -e

# 1. Verify root/sudo privileges
if [[ $EUID -ne 0 ]]; then
   echo "Error: This script must be run as root (use sudo ./install.sh)" 
   exit 1
fi

echo "=== Starting PufferPanel Installation ==="

# 2. Update packages & install prerequisites
apt-get update -y
apt-get install -y curl gnupg ca-certificates

# 3. Add official PufferPanel Packagecloud repository
echo "Adding PufferPanel repository..."
curl -s https://packagecloud.io/install/repositories/pufferpanel/pufferpanel/script.deb.sh | bash

# 4. Install PufferPanel
echo "Installing PufferPanel..."
apt-get install -y pufferpanel

# 5. Open firewall ports if UFW is active
if command -v ufw >/dev/null 2>&1 && ufw status | grep -q "Status: active"; then
    echo "Configuring UFW firewall rules..."
    ufw allow 8080/tcp  # Web Panel
    ufw allow 5657/tcp  # SFTP
fi

# 6. Enable and start the PufferPanel service
echo "Enabling and starting PufferPanel service..."
systemctl enable --now pufferpanel

# 7. Create the initial admin account
echo ""
echo "=== Create Your Admin Account ==="
echo "Make sure to enter 'Y' when asked if this user is an admin."
pufferpanel user add

# 8. Output access details
SERVER_IP=$(hostname -I | awk '{print $1}')
echo ""
echo "=== Installation Complete ==="
echo "Access your panel at: http://${SERVER_IP}:8080"
