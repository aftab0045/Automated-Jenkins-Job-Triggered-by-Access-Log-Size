#!/bin/bash

LOG_FILE="/var/log/apache2/access.log"

THRESHOLD=40000000

CURRENT_SIZE=$(stat -c%s "$LOG_FILE")

JENKINS_URL="http://<JENKINS_PUBLIC_IP>:8080/job/log-upload-job/build"

USER="admin"

TOKEN="YOUR_API_TOKEN"

LOGFILE="/home/ubuntu/monitoring/monitor.log"

echo "Checking log size at $(date)" >> $LOGFILE

echo "Current Size: $CURRENT_SIZE" >> $LOGFILE

if [ "$CURRENT_SIZE" -gt "$THRESHOLD" ]; then

    echo "Threshold exceeded" >> $LOGFILE

    curl -X POST "$JENKINS_URL" \
    --user "$USER:$TOKEN" \
    --data-urlencode json='{"parameter": []}'

    echo "Jenkins job triggered" >> $LOGFILE

else

    echo "Size normal" >> $LOGFILE

fi