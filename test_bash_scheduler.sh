#!/bin/bash

# Test script for Bash EC2 Scheduler
# This script helps test the bash version of EC2 scheduler

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCHEDULER_SCRIPT="$SCRIPT_DIR/ec2_scheduler.sh"

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${BLUE}================================================${NC}"
echo -e "${BLUE}        EC2 Scheduler - Bash Testing${NC}"
echo -e "${BLUE}================================================${NC}"
echo ""

# Check if scheduler script exists
if [ ! -f "$SCHEDULER_SCRIPT" ]; then
    echo -e "${RED}❌ EC2 scheduler script not found: $SCHEDULER_SCRIPT${NC}"
    exit 1
fi

echo -e "${GREEN}✅ Found EC2 scheduler script${NC}"

# Check AWS CLI
echo -e "${BLUE}🔍 Checking AWS CLI...${NC}"
if ! command -v aws &> /dev/null; then
    echo -e "${RED}❌ AWS CLI not found. Please install it first.${NC}"
    exit 1
fi

if ! aws sts get-caller-identity &> /dev/null; then
    echo -e "${RED}❌ AWS CLI not configured. Please run 'aws configure' first.${NC}"
    exit 1
fi

echo -e "${GREEN}✅ AWS CLI is configured${NC}"

# Show current AWS info
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
REGION=$(aws configure get region || echo "us-east-1")
echo -e "${BLUE}Account ID: $ACCOUNT_ID${NC}"
echo -e "${BLUE}Region: $REGION${NC}"

echo ""
echo -e "${YELLOW}🧪 Starting tests with DRY_RUN mode (safe testing)...${NC}"
echo ""

# Test 1: Show help
echo -e "${BLUE}📋 Test 1: Show help${NC}"
echo "----------------------------------------"
"$SCHEDULER_SCRIPT" help
echo ""

# Test 2: DRY RUN - Start
echo -e "${BLUE}🚀 Test 2: DRY RUN - Start instances${NC}"
echo "----------------------------------------"
DRY_RUN=true "$SCHEDULER_SCRIPT" start
echo ""

# Test 3: DRY RUN - Stop
echo -e "${BLUE}🛑 Test 3: DRY RUN - Stop instances${NC}"
echo "----------------------------------------"
DRY_RUN=true "$SCHEDULER_SCRIPT" stop
echo ""

# Ask if user wants to run actual tests
echo -e "${YELLOW}⚠️  The above tests were in DRY_RUN mode (safe).${NC}"
echo ""
read -p "Do you want to run ACTUAL start/stop tests? This will affect your EC2 instances! (y/N): " -n 1 -r
echo ""

if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo -e "${RED}⚠️  Running ACTUAL tests - this will start/stop your EC2 instances!${NC}"
    echo ""
    
    # Test 4: Actual Start
    echo -e "${BLUE}🚀 Test 4: ACTUAL - Start instances${NC}"
    echo "----------------------------------------"
    "$SCHEDULER_SCRIPT" start
    echo ""
    
    echo -e "${YELLOW}⏳ Waiting 10 seconds before stop test...${NC}"
    sleep 10
    
    # Test 5: Actual Stop
    echo -e "${BLUE}🛑 Test 5: ACTUAL - Stop instances${NC}"
    echo "----------------------------------------"
    "$SCHEDULER_SCRIPT" stop
    echo ""
else
    echo -e "${GREEN}✅ Skipping actual tests (good choice for safety!)${NC}"
fi

# Show log file location
LOG_FILE="/tmp/ec2_scheduler_$(date +%Y%m%d).log"
if [ -f "$LOG_FILE" ]; then
    echo ""
    echo -e "${BLUE}📄 Log file created: $LOG_FILE${NC}"
    echo -e "${BLUE}Last 10 lines of log:${NC}"
    echo "----------------------------------------"
    tail -10 "$LOG_FILE"
fi

echo ""
echo -e "${GREEN}🎉 Testing completed!${NC}"
echo ""
echo -e "${BLUE}💡 Next Steps:${NC}"
echo "1. Make sure your EC2 instances are tagged with 'AutoSchedule=true'"
echo "2. Run the cron setup script to automate scheduling:"
echo "   ./setup_cron_scheduler.sh"
echo "3. Test manually anytime with:"
echo "   ./ec2_scheduler.sh start    # Start instances"
echo "   ./ec2_scheduler.sh stop     # Stop instances"
echo "   DRY_RUN=true ./ec2_scheduler.sh start  # Safe testing"
echo ""
echo -e "${YELLOW}📋 Useful Commands:${NC}"
echo "• List your tagged instances:"
echo "  aws ec2 describe-instances --filters 'Name=tag:AutoSchedule,Values=true' --query 'Reservations[*].Instances[*].[InstanceId,State.Name,Tags[?Key==\`Name\`].Value|[0]]' --output table"
echo ""
echo "• Tag an instance:"
echo "  aws ec2 create-tags --resources i-1234567890abcdef0 --tags Key=AutoSchedule,Value=true"
