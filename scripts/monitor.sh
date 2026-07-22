#!/bin/bash
# Periodic health check script that runs in the background.

while true; do
  echo "========================================"
  echo "Health Check at $(date)"
  echo "========================================"
  
  echo "[CPU & Memory Usage]"
  free -m
  echo ""
  uptime
  echo ""
  
  echo "[Disk Usage]"
  df -h
  echo ""
  
  echo "[Network Connectivity (ping google.com)]"
  ping -c 3 google.com || echo "Ping failed"
  echo ""
  
  echo "[Running Processes (top 10 by CPU)]"
  ps -eo pid,ppid,cmd,%mem,%cpu --sort=-%cpu | head -n 11
  echo ""
  
  # Check if Ollama is running
  if pgrep -x "ollama" > /dev/null; then
      echo "[Ollama Status] Running"
  else
      echo "[Ollama Status] Not Running"
  fi
  
  echo "========================================"
  # Sleep for 10 minutes between checks
  sleep 600
done
