#!/bin/bash

# Cron wrapper for EC2 scheduler
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ENV_FILE="$SCRIPT_DIR/.ec2_scheduler_env"
SCHEDULER_SCRIPT="$SCRIPT_DIR/ec2_scheduler.sh"
LOG_DIR="/var/log/ec2-scheduler"

# Source environment variables
if [ -f "$ENV_FILE" ]; then
    source "$ENV_FILE"
fi

# Create log file with timestamp
LOG_FILE="$LOG_DIR/ec2_scheduler_$(date +%Y%m%d_%H%M%S).log"

# Run the scheduler and log output
echo "=== EC2 Scheduler Cron Job Started at $(date) ===" >> "$LOG_FILE"
"$SCHEDULER_SCRIPT" "$1" >> "$LOG_FILE" 2>&1
echo "=== EC2 Scheduler Cron Job Ended at $(date) ===" >> "$LOG_FILE"
echo "" >> "$LOG_FILE"

# Keep only last 30 log files
find "$LOG_DIR" -name "ec2_scheduler_*.log" -type f | sort | head -n -30 | xargs -r rm
