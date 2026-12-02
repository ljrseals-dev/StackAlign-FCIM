#!/usr/bin/env bash
# Sanity checks after deployment. Does not test any exploit.
set -uo pipefail
nginx -t 2>&1 | tail -2
echo "[version]"; nginx -v 2>&1
echo "[http2 enabled in effective config?]"
nginx -T 2>/dev/null | grep -nE '^\s*(http2\s+on|listen .*http2)' || echo "  none found"
echo "[fcim log lines, last 5]"
grep -h 'fcim:' "${1:-/var/log/nginx/error.log}" 2>/dev/null | tail -5 || echo "  none (log level must be info for INFO lines)"
