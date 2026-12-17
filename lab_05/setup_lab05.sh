#!/usr/bin/env bash
# ==============================================================================
# Developer Tools — Lab 05: Bash Shell Scripting & VS Code Remote - SSH
# Workspace generator script (setup_lab05.sh)
# ==============================================================================
set -e

mkdir -p scripts reports backups
rm -rf workspace
mkdir -p workspace/logs

cat << 'EOF' > workspace/logs/app.log
2026-11-20 09:00:01 INFO  [main] Application started on Ubuntu 26.04
2026-11-20 09:04:12 WARN  [cache] Cache miss ratio above 25%
2026-11-20 09:05:33 ERROR [api] Timeout calling payment gateway
2026-11-20 09:08:10 INFO  [api] Request /api/v1/health 200 OK
2026-11-20 09:12:44 ERROR [api] Null pointer in order serializer
2026-11-20 09:15:00 INFO  [main] Periodic cleanup finished
EOF

cat << 'EOF' > workspace/logs/auth.log
2026-11-20 09:01:05 INFO  [auth] User 'alice' logged in from 10.0.0.12
2026-11-20 09:03:20 ERROR [auth] Invalid password for user 'root' from 192.168.1.99
2026-11-20 09:03:22 ERROR [auth] Invalid password for user 'root' from 192.168.1.99
2026-11-20 09:03:25 ERROR [auth] IP 192.168.1.99 temporarily blocked
2026-11-20 09:10:00 INFO  [auth] User 'bob' logged in from 172.16.0.8
EOF

cat << 'EOF' > workspace/logs/db.log
2026-11-20 09:00:02 INFO  [db] Connection pool initialized (size=10)
2026-11-20 09:06:40 WARN  [db] Slow query detected (1420ms)
2026-11-20 09:11:18 ERROR [db] Deadlock detected on table 'orders'
2026-11-20 09:14:55 INFO  [db] Checkpoint completed
EOF

echo "Done! Lab 05 directories (scripts/, reports/, backups/, workspace/logs/) are ready."
echo "Note: Re-running this script refreshes workspace/logs/ without deleting your scripts/."
