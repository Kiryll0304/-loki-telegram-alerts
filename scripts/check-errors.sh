#!/bin/bash
set -euo pipefail

PROJECT_DIR="/home/kiryll/loki-telegram-alerts"
set +x
source "$PROJECT_DIR/.env"

LOKI_URL="http://localhost:3100"

# Get the latest 100 error log entries, newest first.
RESPONSE=$(curl -fsSG "$LOKI_URL/loki/api/v1/query_range" \
    --data-urlencode 'query={job="syslog"} |= "level=error"' \
    --data-urlencode "start=$(date -u -d '1 hour ago' +%s%N)" \
    --data-urlencode "end=$(date -u +%s%N)" \
    --data-urlencode 'direction=backward' \
    --data-urlencode 'limit=100')

# Count ALL matching errors in the last hour, without the 100-entry limit.
COUNT_RESPONSE=$(curl -fsSG "$LOKI_URL/loki/api/v1/query" \
    --data-urlencode 'query=sum(count_over_time({job="syslog"} |= "level=error" [1h]))')

TOTAL_ERROR_COUNT=$(printf '%s' "$COUNT_RESPONSE" | jq -r '.data.result[0].value[1] // "0"')
ALL_ERROR_LOGS=$(printf '%s' "$RESPONSE" | jq -r '.data.result[]?.values[]?[1]')

if [[ "$TOTAL_ERROR_COUNT" == "0" || -z "$ALL_ERROR_LOGS" ]]; then
    echo "No errors found in the last hour."
    exit 0
fi

# Loki returns newest entries first, so head selects the 10 latest.
ERROR_LOGS=$(printf '%s\n' "$ALL_ERROR_LOGS" | head -n 10)

MESSAGE="🚨 Loki Alert
Found $TOTAL_ERROR_COUNT error log(s) in the last hour.
Latest 10 errors:

$ERROR_LOGS"

curl -fsS -X POST \
    "https://api.telegram.org/bot${TELEGRAM_BOT_TOKEN}/sendMessage" \
    --data-urlencode "chat_id=${TELEGRAM_CHAT_ID}" \
    --data-urlencode "text=${MESSAGE}" > /dev/null

echo "Alert sent to Telegram. Total errors: $TOTAL_ERROR_COUNT"
