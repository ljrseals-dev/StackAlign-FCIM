#!/usr/bin/env bash
# Build the module as a dynamic module against YOUR nginx source tree.
# Usage: scripts/build.sh /path/to/nginx-<version-matching-your-binary>
set -euo pipefail
SRC="${1:?usage: $0 <nginx-src-root>}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$SRC"
echo "[i] Running binary configure args (compare with this tree's version):"
nginx -V 2>&1 | sed -n 's/^configure arguments: /    /p' || true
./configure --with-compat --with-http_v2_module --add-dynamic-module="$HERE"
make modules
echo "[ok] $SRC/objs/ngx_http_fcim_log_module.so"
echo "     Copy to your modules dir, add load_module, then: nginx -t"
