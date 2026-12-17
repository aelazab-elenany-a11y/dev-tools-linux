#!/usr/bin/env bash

SERVICE="$1"

if [ -z "$SERVICE" ]; then
    echo "Usage: $0 <service_name>"
    exit 1

fi

if systemctl is-active --quiet "$SERVICE"; then
   echo "[OK] Service '$SERVICE' is active."
   exit 0
else
   echo "[DOWN] Service '$SERVICE' is inactive or does not exist."
   exit 2
fi
