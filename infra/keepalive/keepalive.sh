#!/usr/bin/env bash
# External keepalive watchdog — run this OUTSIDE the box (owner PC cron,
# systemd timer, or the GitHub Actions workflow in
# .github/workflows/keepalive.yml) every 25 minutes.
#
# Why outside: a script inside the box cannot run while the box is
# paused. A request to the published URL wakes an idle-paused box and
# counts as "use", which also grows the free-plan run cap toward its
# maximum. It cannot defeat the max-run cap itself (see docs/SYNC.md);
# the app tolerates the gaps because it is offline-first.
#
# Usage: HEALTH_URL=https://<published-url>/healthz ./keepalive.sh
set -u

URL="${HEALTH_URL:?Set HEALTH_URL to the published /healthz URL}"
LOG="${KEEPALIVE_LOG:-$HOME/.courierdesk-keepalive.log}"

ts="$(date -Is)"
if curl -fsS --max-time 90 "$URL" >/dev/null 2>&1; then
  echo "$ts ok" >>"$LOG"
else
  # First attempt may land while the box is waking; retry once after a
  # short pause before recording a failure.
  sleep 20
  if curl -fsS --max-time 90 "$URL" >/dev/null 2>&1; then
    echo "$ts ok-after-retry" >> "$LOG"
  else
    echo "$ts FAILED (box may be in runtime cooldown)" >> "$LOG"
  fi
fi

# Keep the log bounded.
if [ -f "$LOG" ]; then
  tail -n 500 "$LOG" > "$LOG.tmp" && mv "$LOG.tmp" "$LOG"
fi
