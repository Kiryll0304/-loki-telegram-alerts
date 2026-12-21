# Loki Telegram Alerts

A Linux log monitoring and alerting system built with Docker Compose, Grafana Loki, Promtail, Bash, and Telegram Bot API.

The project collects system logs from a simulated Linux application, sends them to Loki, searches for error-level events, and automatically delivers notifications to Telegram every 5 minutes using a systemd timer.

## Features

- Centralized log collection with Grafana Loki.
- Log forwarding using Promtail.
- Linux syslog simulation with INFO, WARNING, and ERROR messages.
- Log queries through the Loki HTTP API.
- Automatic detection of error-level log entries.
- Telegram notifications using a Telegram bot.
- Automated execution with systemd service and timer.
- Secure storage of Telegram credentials in `.env`.
- Docker Compose deployment.

## Architecture

```text
Linux Log Simulator
        |
        | syslog
        v
     Promtail
        |
        | HTTP push
        v
      Grafana Loki
        |
        | LogQL query
        v
  check-errors.sh
        |
        | Telegram Bot API
        v
   Telegram Alert
```

A systemd timer executes the monitoring script every 5 minutes.

## Technologies

- Ubuntu Linux
- Docker Engine
- Docker Compose
- Grafana Loki 3.5.0
- Grafana Promtail 3.5.0
- Bash
- curl
- jq
- systemd
- Telegram Bot API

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
├── systemd/
│   ├── loki-telegram-alerts.service
│   └── loki-telegram-alerts.timer
├── .env.example
├── .gitignore
├── docker-compose.yml
└── README.md
```

## How It Works

1. The log simulator generates INFO, WARNING, and ERROR messages.
2. Rsyslog writes the messages to `/var/log/syslog`.
3. Promtail reads the syslog file and forwards entries to Loki.
4. Loki stores and indexes the collected logs.
5. The Bash script queries Loki for `level=error` entries from the last hour.
6. If matching entries are found, the script sends a Telegram notification.
7. systemd automatically executes the script every 5 minutes.

## Installation and Configuration

### 1. Clone the repository

```bash
git clone https://github.com/Kiryll0304/-loki-telegram-alerts.git loki-telegram-alerts
cd loki-telegram-alerts
```

### 2. Configure Telegram credentials

Copy the example environment file:

```bash
cp .env.example .env
```

Edit the configuration:

```bash
nano .env
```

Set your own Telegram bot credentials:

```env
TELEGRAM_BOT_TOKEN=your_bot_token
TELEGRAM_CHAT_ID=your_chat_id
```

Secure the environment file:

```bash
chmod 600 .env
```

**Security:** Never commit `.env` to Git. The real credentials are excluded using `.gitignore`. Only `.env.example` is included in the repository.

### 3. Start the Docker stack

Build and start all containers:

```bash
docker compose up -d --build
```

Check running containers:

```bash
docker ps
```

The stack consists of:

- `loki` — log storage and query engine.
- `promtail` — log collection and forwarding.
- `log-simulator` — generates test syslog messages.

### 4. Verify Loki

Check Loki readiness:

```bash
curl http://localhost:3100/ready
```

Expected response:

```text
ready
```

### 5. Verify log collection

Check logs inside the simulator:

```bash
docker exec log-simulator tail -n 20 /var/log/syslog
```

Query Loki for collected syslog entries:

```bash
curl -G -s "http://localhost:3100/loki/api/v1/query_range" \
  --data-urlencode 'query={job="syslog"}' \
  --data-urlencode 'since=1h' \
  --data-urlencode 'limit=20' | jq
```

The response should contain log streams with labels such as:

- `job="syslog"`
- `service="simulator"`

### 6. Test Telegram notifications

Make the script executable:

```bash
chmod +x scripts/check-errors.sh
```

Run the monitoring script manually:

```bash
./scripts/check-errors.sh
```

If error-level log entries are found, a Telegram alert is sent to the configured chat.

## systemd Automation

The project uses a systemd service and timer to run the monitoring script automatically every 5 minutes.

### 1. Install systemd unit files

Copy the service and timer configurations:

```bash
sudo cp systemd/loki-telegram-alerts.service /etc/systemd/system/
sudo cp systemd/loki-telegram-alerts.timer /etc/systemd/system/
```

**Important:** The provided service configuration uses `/home/kiryll/loki-telegram-alerts`. If the project is installed in another directory or under another username, update the paths and `User` value in the service file. Also update `PROJECT_DIR` in `scripts/check-errors.sh`.

### 2. Enable the timer

Reload systemd:

```bash
sudo systemctl daemon-reload
```

Enable and start the timer:

```bash
sudo systemctl enable --now loki-telegram-alerts.timer
```

### 3. Verify automation

Check timer status:

```bash
systemctl status loki-telegram-alerts.timer
```

View scheduled executions:

```bash
systemctl list-timers --all
```

Run the service manually:

```bash
sudo systemctl start loki-telegram-alerts.service
```

View service logs:

```bash
sudo journalctl -u loki-telegram-alerts.service -n 30 --no-pager
```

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

View simulator logs:

```bash
docker logs log-simulator --tail 30
```

Check Loki readiness:

```bash
curl http://localhost:3100/ready
```

Check the systemd timer:

```bash
systemctl list-timers --all | grep loki
```

## Security

- Telegram credentials are stored in `.env`.
- `.env` is excluded from Git.
- `.env.example` provides a safe configuration template.
- File permissions are restricted using `chmod 600`.
- Docker configuration files are version-controlled without exposing credentials.

## Project Goals

This project demonstrates practical Linux system administration and monitoring skills:

- Docker and Docker Compose management.
- Centralized log collection and monitoring.
- Linux syslog configuration.
- Bash scripting and API integration.
- Log querying with Loki.
- Telegram alert automation.
- systemd service and timer management.
- Basic secrets management and Git workflow.

## Author

**Kiryll Zavatskyi**

GitHub: https://github.com/Kiryll0304


