# Loki Telegram Alerts

A Docker-based log monitoring and alerting system built with Grafana Loki, Promtail, Bash, and Telegram Bot API.

The project collects system logs from a simulated Linux application, stores them in Loki, detects error-level messages, and sends automated notifications to Telegram every 5 minutes using systemd.

## Architecture

```text
+----------------------+
|   Log Simulator      |
|   Ubuntu + rsyslog   |
+----------+-----------+
           |
           v
+----------------------+
|       Promtail       |
|   Log collection     |
+----------+-----------+
           |
           v
+----------------------+
|        Loki          |
|   Log storage        |
|   LogQL queries      |
+----------+-----------+
           |
           v
+----------------------+
|   Bash Alert Script  |
|   Error detection    |
+----------+-----------+
           |
           v
+----------------------+
|    Telegram Bot      |
|   Error notifications|
+----------------------+

       systemd timer
       Every 5 minutes
```

## Technologies

- Ubuntu Linux
- Docker Engine
- Docker Compose
- Grafana Loki 3.5.0
- Grafana Promtail 3.5.0
- Bash scripting
- rsyslog
- LogQL
- jq
- Telegram Bot API
- systemd service and timer

## Project Structure

```text
loki-telegram-alerts/
├── loki/
│   └── config.yml
├── promtail/
│   └── config.yml
├── simulator/
│   ├── Dockerfile
│   └── generate-logs.sh
├── scripts/
│   └── check-errors.sh
├── docker-compose.yml
└── .gitignore
```

## How It Works

1. The log simulator generates INFO, WARNING, and ERROR messages every 30 seconds.
2. rsyslog writes application messages to `/var/log/syslog`.
3. Promtail collects logs from the shared Docker volume.
4. Loki receives and stores the logs.
5. A Bash script queries Loki for ERROR messages from the last hour.
6. jq extracts matching log entries from the JSON response.
7. Telegram Bot API sends an alert containing the detected errors.
8. systemd timer automatically executes the script every 5 minutes.

## Installation

### 1. Clone the repository

```bash
git clone https://github.com/Kiryll0304/-loki-telegram-alerts.git
cd -loki-telegram-alerts
```

### 2. Configure Telegram Bot

Create a Telegram bot using [@BotFather](https://t.me/BotFather).

Obtain your bot token and Telegram chat ID.

Create a `.env` file in the project directory:

```env
TELEGRAM_BOT_TOKEN=your_bot_token
TELEGRAM_CHAT_ID=your_chat_id
```

Secure the file:

```bash
chmod 600 .env
```

The `.env` file is excluded from Git using `.gitignore`.

### 3. Start Docker containers

```bash
docker compose up -d --build
```

Check running containers:

```bash
docker ps
```

### 4. Verify Loki

```bash
curl http://localhost:3100/ready
```

Expected response:

```text
ready
```

### 5. Test log collection

```bash
docker exec log-simulator tail -n 20 /var/log/syslog
```

Query Loki:

```bash
curl -G -s "http://localhost:3100/loki/api/v1/query_range" \
  --data-urlencode 'query={job="syslog"}' \
  --data-urlencode 'since=1h' \
  --data-urlencode 'limit=20'
```

### 6. Test Telegram notifications

Make the script executable:

```bash
chmod +x scripts/check-errors.sh
```

Run it manually:

```bash
./scripts/check-errors.sh
```

If ERROR messages are found, a Telegram notification will be sent.

## systemd Automation

The project uses a systemd service and timer to automate log monitoring.

The service executes:

```text
/home/kiryll/loki-telegram-alerts/scripts/check-errors.sh
```

The timer configuration:

```ini
[Timer]
OnBootSec=1min
OnUnitActiveSec=5min
Unit=loki-telegram-alerts.service
```

Enable the timer:

```bash
sudo systemctl daemon-reload
sudo systemctl enable --now loki-telegram-alerts.timer
```

Check timer status:

```bash
systemctl status loki-telegram-alerts.timer
```

View scheduled executions:

```bash
systemctl list-timers --all
```

View service logs:

```bash
sudo journalctl -u loki-telegram-alerts.service -n 30 --no-pager
```

**Note:** If you install the project under a different user or directory, update the paths in the Bash script and systemd service accordingly.

## Monitoring and Troubleshooting

Check Docker containers:

```bash
docker ps
```

View Loki logs:

```bash
docker logs loki --tail 30
```

View Promtail logs:

```bash
docker logs promtail --tail 30
```

Check Loki readiness:

```bash
curl http://localhost:3100/ready
```

## Security

- Telegram credentials are stored in a local `.env` file.
- `.env` is excluded from Git.
- File permissions are restricted using `chmod 600`.
- Telegram bot tokens must never be committed to a public repository.

## Project Goals

This project was created as a practical Linux System Administration and DevOps learning project.

It demonstrates hands-on experience with:

- Linux log management.
- Docker containerization.
- Centralized log collection and monitoring.
- Bash automation.
- REST API integration.
- Telegram notifications.
- systemd service and timer management.
- Git and GitHub version control.

## Author

**Kiryll Zavatskyi**

GitHub: [Kiryll0304](https://github.com/Kiryll0304)
