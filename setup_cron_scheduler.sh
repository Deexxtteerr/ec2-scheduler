#!/bin/bash

# Setup Cron-based EC2 Scheduler
# This script sets up cron jobs to automatically run the EC2 scheduler

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCHEDULER_SCRIPT="$SCRIPT_DIR/ec2_scheduler.sh"
CRON_LOG_DIR="/var/log/ec2-scheduler"

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${BLUE}================================================${NC}"
echo -e "${BLUE}        EC2 Scheduler - Cron Setup${NC}"
echo -e "${BLUE}================================================${NC}"
echo ""

# Check if script exists
if [ ! -f "$SCHEDULER_SCRIPT" ]; then
    echo -e "${RED}❌ EC2 scheduler script not found: $SCHEDULER_SCRIPT${NC}"
    exit 1
fi

echo -e "${GREEN}✅ Found EC2 scheduler script: $SCHEDULER_SCRIPT${NC}"

# Create log directory
echo -e "${BLUE}📁 Creating log directory...${NC}"
sudo mkdir -p "$CRON_LOG_DIR"
sudo chown $USER:$USER "$CRON_LOG_DIR"
echo -e "${GREEN}✅ Log directory created: $CRON_LOG_DIR${NC}"

# Show current cron jobs
echo ""
echo -e "${BLUE}📋 Current cron jobs for user $USER:${NC}"
crontab -l 2>/dev/null || echo "No cron jobs found"

echo ""
echo -e "${YELLOW}⚙️  Configuration Options:${NC}"
echo "1. Business Hours (9 AM start, 6 PM stop, weekdays only)"
echo "2. Extended Hours (8 AM start, 8 PM stop, weekdays only)"
echo "3. Daily Schedule (9 AM start, 6 PM stop, every day)"
echo "4. Custom Schedule"
echo "5. Remove existing EC2 scheduler cron jobs"

echo ""
read -p "Choose an option (1-5): " choice

case $choice in
    1)
        START_CRON="0 9 * * 1-5"    # 9 AM, Monday-Friday
        STOP_CRON="0 18 * * 1-5"   # 6 PM, Monday-Friday
        DESCRIPTION="Business Hours (9 AM-6 PM, weekdays)"
        ;;
    2)
        START_CRON="0 8 * * 1-5"    # 8 AM, Monday-Friday
        STOP_CRON="0 20 * * 1-5"   # 8 PM, Monday-Friday
        DESCRIPTION="Extended Hours (8 AM-8 PM, weekdays)"
        ;;
    3)
        START_CRON="0 9 * * *"      # 9 AM, every day
        STOP_CRON="0 18 * * *"     # 6 PM, every day
        DESCRIPTION="Daily Schedule (9 AM-6 PM, every day)"
        ;;
    4)
        echo ""
        echo -e "${BLUE}Custom Schedule Setup:${NC}"
        echo "Cron format: minute hour day month day-of-week"
        echo "Examples:"
        echo "  0 9 * * 1-5    = 9 AM, Monday-Friday"
        echo "  30 8 * * *     = 8:30 AM, every day"
        echo "  0 20 * * 1-5   = 8 PM, Monday-Friday"
        echo ""
        read -p "Enter start schedule (e.g., '0 9 * * 1-5'): " START_CRON
        read -p "Enter stop schedule (e.g., '0 18 * * 1-5'): " STOP_CRON
        DESCRIPTION="Custom Schedule"
        ;;
    5)
        echo -e "${YELLOW}🗑️  Removing existing EC2 scheduler cron jobs...${NC}"
        # Remove existing cron jobs
        crontab -l 2>/dev/null | grep -v "ec2_scheduler.sh" | crontab -
        echo -e "${GREEN}✅ Removed existing EC2 scheduler cron jobs${NC}"
        exit 0
        ;;
    *)
        echo -e "${RED}❌ Invalid option${NC}"
        exit 1
        ;;
esac

echo ""
echo -e "${BLUE}📅 Selected Schedule: $DESCRIPTION${NC}"
echo -e "${BLUE}   Start: $START_CRON${NC}"
echo -e "${BLUE}   Stop:  $STOP_CRON${NC}"

# Ask for environment variables
echo ""
echo -e "${YELLOW}⚙️  Environment Configuration:${NC}"
read -p "Tag Key (default: AutoSchedule): " TAG_KEY
TAG_KEY=${TAG_KEY:-AutoSchedule}

read -p "Tag Value (default: true): " TAG_VALUE
TAG_VALUE=${TAG_VALUE:-true}

read -p "AWS Region (default: us-east-1): " REGION
REGION=${REGION:-us-east-1}

echo ""
echo -e "${BLUE}📝 Configuration Summary:${NC}"
echo "   Tag Key: $TAG_KEY"
echo "   Tag Value: $TAG_VALUE"
echo "   Region: $REGION"
echo "   Log Directory: $CRON_LOG_DIR"

echo ""
read -p "Do you want to proceed with this configuration? (y/N): " -n 1 -r
echo ""

if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo -e "${YELLOW}⏹️  Setup cancelled${NC}"
    exit 0
fi

# Create environment file for cron
ENV_FILE="$SCRIPT_DIR/.ec2_scheduler_env"
cat > "$ENV_FILE" << EOF
# EC2 Scheduler Environment Variables
export TAG_KEY="$TAG_KEY"
export TAG_VALUE="$TAG_VALUE"
export AWS_DEFAULT_REGION="$REGION"
export PATH="/usr/local/bin:/usr/bin:/bin:\$PATH"
EOF

echo -e "${GREEN}✅ Created environment file: $ENV_FILE${NC}"

# Create wrapper script for cron
WRAPPER_SCRIPT="$SCRIPT_DIR/cron_wrapper.sh"
cat > "$WRAPPER_SCRIPT" << 'EOF'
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
EOF

chmod +x "$WRAPPER_SCRIPT"
echo -e "${GREEN}✅ Created cron wrapper script: $WRAPPER_SCRIPT${NC}"

# Add cron jobs
echo -e "${BLUE}📅 Adding cron jobs...${NC}"

# Remove existing EC2 scheduler cron jobs first
crontab -l 2>/dev/null | grep -v "ec2_scheduler.sh\|cron_wrapper.sh" | crontab -

# Add new cron jobs
(crontab -l 2>/dev/null; echo "# EC2 Scheduler - Start instances") | crontab -
(crontab -l 2>/dev/null; echo "$START_CRON $WRAPPER_SCRIPT start") | crontab -
(crontab -l 2>/dev/null; echo "# EC2 Scheduler - Stop instances") | crontab -
(crontab -l 2>/dev/null; echo "$STOP_CRON $WRAPPER_SCRIPT stop") | crontab -

echo -e "${GREEN}✅ Cron jobs added successfully${NC}"

echo ""
echo -e "${BLUE}📋 Current cron jobs:${NC}"
crontab -l | grep -A1 -B1 "EC2 Scheduler"

echo ""
echo -e "${GREEN}🎉 EC2 Scheduler cron setup completed!${NC}"
echo ""
echo -e "${BLUE}📝 What happens next:${NC}"
echo "   • Instances will start automatically: $START_CRON"
echo "   • Instances will stop automatically: $STOP_CRON"
echo "   • Logs will be saved to: $CRON_LOG_DIR"
echo "   • Only instances tagged with $TAG_KEY=$TAG_VALUE will be managed"
echo ""
echo -e "${YELLOW}💡 Useful commands:${NC}"
echo "   • View cron jobs: crontab -l"
echo "   • Test manually: $SCHEDULER_SCRIPT start"
echo "   • View logs: ls -la $CRON_LOG_DIR"
echo "   • Remove cron jobs: $0 (choose option 5)"
echo ""
echo -e "${YELLOW}⚠️  Important:${NC}"
echo "   • Make sure your EC2 instances are tagged with $TAG_KEY=$TAG_VALUE"
echo "   • Ensure AWS CLI is configured with proper permissions"
echo "   • Test the script manually before relying on cron"
