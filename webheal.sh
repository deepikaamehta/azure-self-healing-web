#!/usr/bin/env bash
# Checks the local web server and restarts it if it does not answer.
# Run every minute by webheal.timer. Results go to syslog (local0).
set -u

URL="${URL:-http://localhost/}"
SERVICE="${SERVICE:-nginx}"

log() { logger -t webheal -p "local0.$1" "$2"; }
healthy() { curl -fsS -o /dev/null --max-time 5 "$URL" 2>/dev/null; }

healthy && exit 0

log warning "HEAL_START $SERVICE is not answering, restarting it"
systemctl restart "$SERVICE"
sleep 2

if healthy; then
  log notice "HEAL_OK $SERVICE is back"
else
  log err "HEAL_FAILED $SERVICE is still down after a restart"
  exit 1
fi
