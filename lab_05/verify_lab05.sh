#!/usr/bin/env bash
# ==============================================================================
# Developer Tools — Lab 05: Self-Verification Script (verify_lab05.sh)
# ==============================================================================

# Detect base lab_05 directory
if [ -d "workspace/logs" ]; then
    BASE_DIR="."
elif [ -d "lab_05/workspace/logs" ]; then
    BASE_DIR="lab_05"
elif [ -d "../workspace/logs" ]; then
    BASE_DIR=".."
else
    echo "[ERROR] Cannot find 'workspace/logs'. Run 'bash setup_lab05.sh' inside lab_05/ first."
    exit 1
fi

SDIR="${BASE_DIR}/scripts"
RDIR="${BASE_DIR}/reports"
BDIR="${BASE_DIR}/backups"

PASS=0
FAIL=0

check() {
    local description="$1"
    local condition="$2"
    if eval "$condition"; then
        echo "  [OK]   $description"
        PASS=$((PASS + 1))
    else
        echo "  [FAIL] $description"
        FAIL=$((FAIL + 1))
    fi
}

check_script_basics() {
    local file="$1"
    [ -f "$file" ] && [ -x "$file" ] && head -n 1 "$file" | grep -q '^#!/' && ! grep -q $'\r' "$file" && bash -n "$file" 2>/dev/null
}

echo "=================================================="
echo " Verifying Lab 05 Tasks (Bash & VS Code Remote)"
echo "=================================================="

echo ""
echo "--- Part 1: hello_server.sh ---"
check "scripts/hello_server.sh exists, is executable, has LF line endings & valid syntax" \
    "check_script_basics \"$SDIR/hello_server.sh\""

check "scripts/hello_server.sh runs cleanly and prints server hostname" \
    "\"$SDIR/hello_server.sh\" 2>/dev/null | grep -q \"\$(hostname)\""

echo ""
echo "--- Part 2: service_check.sh ---"
check "scripts/service_check.sh exists, is executable, has LF line endings & valid syntax" \
    "check_script_basics \"$SDIR/service_check.sh\""

check "scripts/service_check.sh fails (non-zero exit) when called without arguments" \
    "! \"$SDIR/service_check.sh\" >/dev/null 2>&1"

# Pick an active service on this server (prefer ssh, fallback to nginx)
ACTIVE_SVC=""
if systemctl is-active --quiet ssh 2>/dev/null; then
    ACTIVE_SVC="ssh"
elif systemctl is-active --quiet nginx 2>/dev/null; then
    ACTIVE_SVC="nginx"
fi

if [ -n "$ACTIVE_SVC" ]; then
    check "scripts/service_check.sh succeeds (exit 0) for active service '$ACTIVE_SVC'" \
        "\"$SDIR/service_check.sh\" \"$ACTIVE_SVC\" >/dev/null 2>&1"
else
    check "scripts/service_check.sh runs for 'ssh' (no active ssh/nginx detected)" \
        "[ -x \"$SDIR/service_check.sh\" ]"
fi

check "scripts/service_check.sh returns non-zero for a nonexistent service" \
    "! \"$SDIR/service_check.sh\" nonexistent-service-xyz >/dev/null 2>&1"

echo ""
echo "--- Part 3: backup_logs.sh ---"
check "scripts/backup_logs.sh exists, is executable, has LF line endings & valid syntax" \
    "check_script_basics \"$SDIR/backup_logs.sh\""

check "scripts/backup_logs.sh fails (non-zero exit) for missing/invalid source directory" \
    "! \"$SDIR/backup_logs.sh\" /no/such/dir \"$BDIR\" >/dev/null 2>&1"

check "scripts/backup_logs.sh runs on workspace/logs and creates a valid .tar.gz archive" \
    "(cd \"$BASE_DIR\" && ./scripts/backup_logs.sh workspace/logs backups >/dev/null 2>&1) && ls \"$BDIR\"/*.tar.gz >/dev/null 2>&1 && tar -tzf \$(ls -t \"$BDIR\"/*.tar.gz | head -n 1) 2>/dev/null | grep -q 'app.log'"

echo ""
echo "--- Part 4: server_report.sh (VS Code Remote - SSH) ---"
check "scripts/server_report.sh exists, is executable, has LF line endings & valid syntax" \
    "check_script_basics \"$SDIR/server_report.sh\""

check "scripts/server_report.sh runs cleanly and generates reports/server_report.txt" \
    "(cd \"$BASE_DIR\" && ./scripts/server_report.sh >/dev/null 2>&1) && [ -s \"$RDIR/server_report.txt\" ]"

check "reports/server_report.txt contains hostname and disk/memory or service info" \
    "grep -q \"\$(hostname)\" \"$RDIR/server_report.txt\" && grep -Eqi '(ssh|nginx|Mem|Filesystem|active|OK)' \"$RDIR/server_report.txt\""

echo ""
echo "=================================================="
echo " Summary: ${PASS} passed, ${FAIL} failed"
echo "=================================================="

if [ "$FAIL" -eq 0 ]; then
    echo "Congratulations! All checks passed. Commit and push your lab_05/ folder to GitHub!"
    exit 0
else
    echo "Some checks are still failing. Review the items marked [FAIL] above."
    exit 1
fi
