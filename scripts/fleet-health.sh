#!/bin/bash
cd "$(dirname "$0")/.." || exit 1
INV="ansible/inventory.ini"

echo "=== Ping all servers ==="
ansible all -i "$INV" -m ping -o

echo "=== Uptime ==="
ansible all -i "$INV" -a "uptime" -o

echo "=== Disk usage ==="
ansible all -i "$INV" -a "df -h /" -o
