#!/usr/bin/env bash
set -e

MAINTAINER=Abdelrahman
HOST=$(hostname)
TODAY=$(date +%y-%m-%d)

echo  "welcome to the server"
echo  "maintainer: $MAINTAINER"
echo  "HOST :$HOST"
echo  "TODAY :$TODAY"
echo  "username: $(whoami)"
echo  "server uptime $(uptime -p)"
