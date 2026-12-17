#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
rev=5a03e195b8bcd58faefbd62a88be132c6e6547aa
runtime="$PWD/.bankgame"
if [[ -f bankgame/server.py && -f web/index.html ]]; then
  runtime="$PWD"
elif [[ ! -d "$runtime" ]]; then
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT
  git init -q "$tmp/src"
  git -C "$tmp/src" fetch --quiet --depth=1 https://github.com/allpro244/Bank-Game.git "$rev"
  git -C "$tmp/src" checkout --quiet --detach "$rev"
  test -f "$tmp/src/bankgame/server.py"
  test -f "$tmp/src/web/index.html"
  mv "$tmp/src" "$runtime"
fi
cd "$runtime"
if curl -fsS http://127.0.0.1:8321/ >/dev/null 2>&1; then exit 0; fi
nohup env -i PATH="$PATH" HOME="$HOME" LANG=C.UTF-8 python3 -u run.py --no-browser </dev/null >/tmp/bankgame.log 2>&1 &
for i in {1..60}; do
  if curl -fsS http://127.0.0.1:8321/ >/dev/null 2>&1; then
    echo 'Bank Game disponible en Puertos → 8321'
    exit 0
  fi
  sleep 0.5
done
cat /tmp/bankgame.log
exit 1
