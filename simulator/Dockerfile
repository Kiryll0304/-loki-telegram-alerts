FROM ubuntu:24.04

RUN apt-get update && \
    apt-get install -y rsyslog util-linux && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

COPY generate-logs.sh /usr/local/bin/generate-logs.sh

RUN chmod +x /usr/local/bin/generate-logs.sh

CMD ["sh", "-c", "rsyslogd && exec /usr/local/bin/generate-logs.sh"]
