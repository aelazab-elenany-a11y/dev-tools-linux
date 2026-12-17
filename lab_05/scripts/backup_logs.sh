#!/usr/bin/env bash
set -e

SRC_DIR="$1"
DEST_DIR="$2"

if [ -z "$SRC_DIR" ] || [ -z "$DEST_DIR" ] || [ ! -d "$SRC_DIR" ]; then
    echo "Error: Invalid arguments or source directory"
    exit 1
fi

mkdir -p "$DEST_DIR"

TOTAL_ERRORS=0

for file in "$SRC_DIR"/*.log; do
    [ -f "$file" ] || continue
    count=$(grep -c "ERROR" "$file" || true)
    echo "$(basename "$file"): $count errors"
    TOTAL_ERRORS=$((TOTAL_ERRORS + count))
done

TIMESTAMP=$(date +%Y%m%d_%H%M%S)
ARCHIVE="$DEST_DIR/logs_backup_${TIMESTAMP}.tar.gz"

tar -czf "$ARCHIVE" "$SRC_DIR"

echo "Total errors: $TOTAL_ERRORS"
echo "Archive created: $ARCHIVE"

