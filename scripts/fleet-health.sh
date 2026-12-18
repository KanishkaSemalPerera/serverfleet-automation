#!/bin/bash
cd "$(dirname "$0")/.." || exit 1
INV="ansible/inventory.ini"
export ANSIBLE_DEPRECATION_WARNINGS=False

echo "=== Ping all servers ==="
ansible all -i "$INV" -m ping

echo
echo "=== Uptime ==="
ansible all -i "$INV" -a "uptime"

echo
echo "=== Disk usage ==="
ansible all -i "$INV" -a "df -h /"
