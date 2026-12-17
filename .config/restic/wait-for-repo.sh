#!/bin/bash
# Wait until the repository host accepts SSH connections (e.g. right after
# resume/boot, before Wi-Fi/Tailscale are up). Gives up after ~5 minutes,
# then lets restic run and fail normally so the failure still reaches systemd.
wait_for_repo() {
    local host="${RESTIC_REPOSITORY#sftp://}"
    host="${host%%/*}"
    local i
    for i in $(seq 1 30); do
        if timeout 5 bash -c "</dev/tcp/$host/22" 2>/dev/null; then
            return 0
        fi
        sleep 10
    done
    echo "Repository host $host still unreachable after waiting; trying anyway." >&2
}
