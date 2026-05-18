#!/bin/bash
set -e

echo "Starting Nextcloud cron..."
while true; do
    php -f /var/www/html/cron.php
    sleep 300  # 5 minutes
done