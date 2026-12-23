#!/usr/bin/env bash
set -euo pipefail
umask 077
export PATH=/usr/sbin:/usr/bin:/sbin:/bin
version=0.6.1
sha=7b7eb028ca93b5ebf40d09fb1b5f733901646ddfa9e7b861eb6099d39cc9999c
url="https://github.com/gmm-projects/gmm-installer/releases/download/$version/gmm"
[[ $(uname -s) == Linux && $(uname -m) == x86_64 && $EUID == 0 ]] || { echo "Ubuntu x86_64: run via sudo bash" >&2; exit 1; }
if systemctl is-active --quiet gmm-install.service; then
  echo "Уже выполняется установка. Подключитесь: sudo gmm"
  exit 1
fi
echo "[1/4] Проверяю системные зависимости"
if ! command -v age >/dev/null || ! command -v dig >/dev/null; then
  apt-get update
  DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends age dnsutils
fi
echo "[2/4] GMM Infrastructure Manager $version · Linux x86_64"
install -d -m 755 /usr/local/bin
tmp=$(mktemp -d /usr/local/bin/.gmm.XXXXXXXX)
trap 'rm -rf -- "$tmp"' EXIT
curl --proto '=https' --proto-redir '=https' --retry 3 -fsSL "$url" -o "$tmp/gmm"
echo "[3/4] SHA-256"
printf '%s  %s\n' "$sha" "$tmp/gmm" | sha256sum -c -
chmod 755 "$tmp/gmm"
[[ $("$tmp/gmm" --version) == "GMM $version" ]]
mv -fT "$tmp/gmm" /usr/local/bin/gmm
echo "[4/4] Готово · sudo gmm"
