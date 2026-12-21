#!/bin/bash

set -euo pipefail

PROJECT_DIR="/home/kiryll/loki-telegram-alerts"
source "$PROJECT_DIR/.env"

LOKI_URL="http://localhost:3100"

# Отримуємо помилки з Loki за останню годину
RESPONSE=$(curl -fsSG "$LOKI_URL/loki/api/v1/query_range" \
    --data-urlencode 'query={job="syslog"} |= "level=error"' \
    --data-urlencode 'since=1h' \
    --data-urlencode 'limit=100')

# Витягуємо текст повідомлень із JSON
ERROR_LOGS=$(printf '%s' "$RESPONSE" | jq -r '.data.result[]?.values[]?[1]')

# Якщо помилок немає — завершуємо роботу
if [[ -z "$ERROR_LOGS" ]]; then
    echo "No errors found in the last hour."
    exit 0
fi

# Формуємо повідомлення для Telegram
ERROR_COUNT=$(printf '%s\n' "$ERROR_LOGS" | wc -l)

MESSAGE="🚨 Loki Alert
Found $ERROR_COUNT error log(s) in the last hour:

$ERROR_LOGS"

# Надсилаємо повідомлення
curl -fsS -X POST "https://api.telegram.org/bot${TELEGRAM_BOT_TOKEN}/sendMessage" \
    --data-urlencode "chat_id=${TELEGRAM_CHAT_ID}" \
    --data-urlencode "text=${MESSAGE}" > /dev/null

echo "Alert sent to Telegram. Errors found: $ERROR_COUNT"
