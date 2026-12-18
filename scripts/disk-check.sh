#!/bin/bash
THRESHOLD=80
USAGE=$(df -P / | awk 'NR==2 {gsub("%",""); print $5}')

if [ "$USAGE" -gt "$THRESHOLD" ]; then
  echo "$(date) WARNING: disk usage on $(hostname) is ${USAGE}%"
else
  echo "$(date) OK: disk usage on $(hostname) is ${USAGE}%"
fi
