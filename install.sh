#!/usr/bin/env bash
set -euo pipefail
umask 077
version=0.4.0
sha=98b2bb8bcfb612f30e529a765b93c698010ae5fd67c3b28bdea00e87c7aa646e
url="https://github.com/gmm-projects/gmm-installer/releases/download/$version/gmm.pyz"
[[ $(uname -s) == Linux && $EUID == 0 ]] || { echo "Run on Linux via sudo bash" >&2; exit 1; }
export PATH=/usr/sbin:/usr/bin:/sbin:/bin
echo "[1/4] Checking Linux dependencies"
if ! python3 -I -c 'import sys;sys.exit(sys.version_info < (3,11))' 2>/dev/null || ! command -v age >/dev/null || ! command -v dig >/dev/null; then
  command -v apt-get >/dev/null || { echo "Install Python >= 3.11, age and dig"; exit 1; }
  apt-get update
  DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends python3 age dnsutils
fi
python3 -I -c 'import sys;sys.exit(sys.version_info < (3,11))' || { echo "Python >=3.11 needed"; exit 1; }
echo "[2/4] Downloading GMM $version"
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
curl --proto '=https' --proto-redir '=https' --retry 3 -fsSL "$url" -o "$tmp/gmm.pyz"
echo "[3/4] Verifying SHA-256"
printf '%s  %s\n' "$sha" "$tmp/gmm.pyz" | sha256sum -c -
echo "[4/4] Installing GMM CLI"
install -d -m 755 /usr/local/lib/gmm /usr/local/bin
install -m 644 "$tmp/gmm.pyz" /usr/local/lib/gmm/gmm.pyz
printf '%s\n' '#!/bin/sh' 'exec /usr/bin/python3 -IB /usr/local/lib/gmm/gmm.pyz "$@"' > "$tmp/gmm"
install -m 755 "$tmp/gmm" /usr/local/bin/gmm
/usr/local/bin/gmm --version
echo "Run sudo gmm and press Enter for the migration wizard. No services started."
