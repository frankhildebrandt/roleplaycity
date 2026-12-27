#!/usr/bin/env bash
# Prepare isolated, non-login game accounts on Ubuntu.
set -euo pipefail

if ! getent group rpcity-world >/dev/null; then
    groupadd --system rpcity-world
fi
for user in rpcity-ship rpcity-gate rpcity-play; do
    if ! getent passwd "$user" >/dev/null; then
        useradd --system --no-create-home --gid rpcity-world --home-dir /nonexistent --shell /usr/sbin/nologin "$user"
    fi
    test "$(id -gn "$user")" = rpcity-world
    test "$(getent passwd "$user" | cut -d: -f7)" = /usr/sbin/nologin
done
install -d -m 0755 /usr/local/lib/roleplaycity
install -d -m 0750 -o rpcity-ship -g rpcity-world /srv/roleplaycity
if [ ! -e /srv/roleplaycity/activate ]; then
    install -m 0640 -o rpcity-ship -g rpcity-world /dev/null /srv/roleplaycity/activate
fi
