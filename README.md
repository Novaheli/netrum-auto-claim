# Netrum Auto Claim

This repository contains:
- `auto-claim.sh`: Script to automatically claim rewards for Netrum Lite Node.
- `netrum-auto-claim.service`: Systemd service file to run the auto-claim script automatically.

## Installation
1. Upload files to your server.
2. Make script executable:
   chmod +x auto-claim.sh
3. Enable and start the service:
   sudo systemctl enable netrum-auto-claim
   sudo systemctl start netrum-auto-claim
