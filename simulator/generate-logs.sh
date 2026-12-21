#!/bin/bash

while true; do
    logger -t app-simulator "level=info Application is running normally"
    logger -t app-simulator "level=warning High memory usage detected"
    logger -t app-simulator "level=error Database connection failed"

    sleep 30
done
