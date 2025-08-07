# EC2 Scheduler - Bash Version (Beginner Friendly!)

This is a **pure bash script** version of the EC2 scheduler that's perfect for beginners who don't know Python. It does the same job as the Lambda version but runs on your local machine or an EC2 instance.

## 🎯 What This Does

- **Starts/stops EC2 instances** based on tags
- **Easy to understand** - pure bash, no Python needed
- **Safe testing** with dry-run mode
- **Automatic scheduling** with cron jobs
- **Detailed logging** with colored output
- **Error handling** and validation

## 📁 Bash Files Overview

| File | Description |
|------|-------------|
| `ec2_scheduler.sh` | Main bash script (replaces Python Lambda) |
| `setup_cron_scheduler.sh` | Sets up automatic scheduling with cron |
| `test_bash_scheduler.sh` | Tests the bash script safely |
| `README_BASH.md` | This documentation file |

## 🚀 Quick Start Guide

### Step 1: Test the Script
```bash
# Navigate to the directory
cd /home/nilesh/shellscript/nilesh/ec2manager/

# Test safely (won't actually start/stop anything)
./test_bash_scheduler.sh
```

### Step 2: Tag Your EC2 Instances
```bash
# Tag instances you want to manage
aws ec2 create-tags \
    --resources i-1234567890abcdef0 \
    --tags Key=AutoSchedule,Value=true
```

### Step 3: Set Up Automatic Scheduling
```bash
# Set up cron jobs for automatic scheduling
./setup_cron_scheduler.sh
```

## 🔧 Manual Usage

### Basic Commands
```bash
# Show help
./ec2_scheduler.sh help

# Start instances (dry run - safe testing)
DRY_RUN=true ./ec2_scheduler.sh start

# Stop instances (dry run - safe testing)
DRY_RUN=true ./ec2_scheduler.sh stop

# Actually start instances
./ec2_scheduler.sh start

# Actually stop instances
./ec2_scheduler.sh stop
```

### With Custom Settings
```bash
# Use different tags
TAG_KEY=Environment TAG_VALUE=dev ./ec2_scheduler.sh start

# Use different region
AWS_DEFAULT_REGION=us-west-2 ./ec2_scheduler.sh stop

# Combine settings
TAG_KEY=Project TAG_VALUE=web AWS_DEFAULT_REGION=eu-west-1 DRY_RUN=true ./ec2_scheduler.sh start
```

## 📖 Understanding the Bash Script

Let me explain the main script (`ec2_scheduler.sh`) in simple terms:

### 1. **Configuration Section**
```bash
TAG_KEY="${TAG_KEY:-AutoSchedule}"
TAG_VALUE="${TAG_VALUE:-true}"
REGION="${AWS_DEFAULT_REGION:-us-east-1}"
DRY_RUN="${DRY_RUN:-false}"
```
**What this does:** Sets up default values. If you don't specify TAG_KEY, it uses "AutoSchedule". The `:-` means "use this default if not set".

### 2. **Logging Functions**
```bash
log_info() {
    log "INFO" "${BLUE}$@${NC}"
}
```
**What this does:** Creates colored log messages. `${BLUE}` makes text blue, `${NC}` resets color.

### 3. **Finding Tagged Instances**
```bash
aws ec2 describe-instances \
    --region "$REGION" \
    --filters \
        "Name=tag:${TAG_KEY},Values=${TAG_VALUE}" \
        "Name=instance-state-name,Values=running,stopped,stopping,pending"
```
**What this does:** 
- Asks AWS: "Show me all instances"
- "But only those with tag AutoSchedule=true"
- "And only if they're running, stopped, stopping, or pending"

### 4. **Starting Instances**
```bash
if [ "$DRY_RUN" = "true" ]; then
    log_warning "DRY RUN MODE: Would start the following instances:"
else
    aws ec2 start-instances --region "$REGION" --instance-ids "$instance_id"
fi
```
**What this does:**
- If DRY_RUN is true: just show what would happen
- Otherwise: actually start the instance

## 🕐 Cron Scheduling Explained

When you run `./setup_cron_scheduler.sh`, it creates cron jobs. Here's what cron format means:

```
* * * * *
│ │ │ │ │
│ │ │ │ └── Day of week (0-7, Sunday=0 or 7)
│ │ │ └──── Month (1-12)
│ │ └────── Day of month (1-31)
│ └──────── Hour (0-23)
└────────── Minute (0-59)
```

### Common Examples:
- `0 9 * * 1-5` = 9:00 AM, Monday to Friday
- `0 18 * * 1-5` = 6:00 PM, Monday to Friday
- `30 8 * * *` = 8:30 AM, every day
- `0 20 * * 6,0` = 8:00 PM, Saturday and Sunday

## 🧪 Testing Guide

### Safe Testing (Recommended First)
```bash
# Test without affecting any instances
DRY_RUN=true ./ec2_scheduler.sh start
DRY_RUN=true ./ec2_scheduler.sh stop
```

### Check What Instances Will Be Affected
```bash
# List instances with your tag
aws ec2 describe-instances \
    --filters "Name=tag:AutoSchedule,Values=true" \
    --query 'Reservations[*].Instances[*].[InstanceId,State.Name,Tags[?Key==`Name`].Value|[0]]' \
    --output table
```

### Actual Testing
```bash
# Only after you're confident with dry-run results
./ec2_scheduler.sh start
./ec2_scheduler.sh stop
```

## 📊 Monitoring and Logs

### Log Files
- **Script logs**: `/tmp/ec2_scheduler_YYYYMMDD.log`
- **Cron logs**: `/var/log/ec2-scheduler/`

### View Recent Logs
```bash
# View today's log
cat /tmp/ec2_scheduler_$(date +%Y%m%d).log

# View cron logs
ls -la /var/log/ec2-scheduler/
tail -f /var/log/ec2-scheduler/ec2_scheduler_*.log
```

### Check Cron Jobs
```bash
# List your cron jobs
crontab -l

# Check if cron service is running
sudo systemctl status cron
```

## 🔍 Troubleshooting

### Common Issues and Solutions

**1. "AWS CLI not configured"**
```bash
# Configure AWS CLI
aws configure
# Enter your Access Key, Secret Key, Region, and output format
```

**2. "No instances found"**
```bash
# Check if instances are tagged correctly
aws ec2 describe-instances \
    --filters "Name=tag:AutoSchedule,Values=true" \
    --query 'Reservations[*].Instances[*].InstanceId'

# If empty, tag your instances:
aws ec2 create-tags \
    --resources i-YOUR-INSTANCE-ID \
    --tags Key=AutoSchedule,Value=true
```

**3. "Permission denied"**
```bash
# Make sure script is executable
chmod +x ec2_scheduler.sh

# Check AWS permissions
aws ec2 describe-instances --max-items 1
```

**4. "Cron jobs not running"**
```bash
# Check cron service
sudo systemctl status cron

# Check cron logs
sudo tail -f /var/log/syslog | grep CRON

# Test cron wrapper manually
./cron_wrapper.sh start
```

## 🆚 Bash vs Python Version Comparison

| Feature | Bash Version | Python/Lambda Version |
|---------|-------------|----------------------|
| **Learning Curve** | Easy for beginners | Requires Python knowledge |
| **Where it runs** | Your computer/EC2 | AWS Lambda (serverless) |
| **Cost** | Free (runs on your machine) | Small Lambda cost |
| **Scheduling** | Cron jobs | EventBridge (AWS) |
| **Maintenance** | You manage the server | AWS manages everything |
| **Reliability** | Depends on your server | High (AWS managed) |
| **Customization** | Easy to modify | Requires Python skills |

## 🎓 Learning Benefits

By using the bash version, you'll learn:
- **Bash scripting** fundamentals
- **AWS CLI** commands and usage
- **Cron scheduling** for automation
- **Linux system administration**
- **Error handling** in scripts
- **Logging** and monitoring

## 🔧 Advanced Usage

### Multiple Environments
```bash
# Development environment
TAG_KEY=Environment TAG_VALUE=dev ./ec2_scheduler.sh start

# Production environment  
TAG_KEY=Environment TAG_VALUE=prod ./ec2_scheduler.sh stop

# Specific project
TAG_KEY=Project TAG_VALUE=website ./ec2_scheduler.sh start
```

### Different Regions
```bash
# US East
AWS_DEFAULT_REGION=us-east-1 ./ec2_scheduler.sh start

# US West
AWS_DEFAULT_REGION=us-west-2 ./ec2_scheduler.sh start

# Europe
AWS_DEFAULT_REGION=eu-west-1 ./ec2_scheduler.sh start
```

### Custom Cron Schedules
```bash
# Edit crontab manually
crontab -e

# Add custom schedule (example: every 2 hours)
0 */2 * * * /path/to/cron_wrapper.sh start

# Add weekend-only schedule
0 10 * * 6,0 /path/to/cron_wrapper.sh start
0 22 * * 6,0 /path/to/cron_wrapper.sh stop
```

## 🧹 Cleanup

### Remove Cron Jobs
```bash
# Use the setup script
./setup_cron_scheduler.sh
# Choose option 5 to remove cron jobs

# Or manually
crontab -e
# Delete the EC2 scheduler lines
```

### Remove Log Files
```bash
# Remove old logs
rm /tmp/ec2_scheduler_*.log
sudo rm -rf /var/log/ec2-scheduler/
```

## 💡 Pro Tips

1. **Always test with DRY_RUN first**
2. **Start with a few test instances**
3. **Check logs regularly** when setting up
4. **Use descriptive instance names** for easier identification
5. **Set up monitoring** for critical instances
6. **Keep backups** of important data before automation

## 🎉 Success Checklist

- [ ] AWS CLI configured and working
- [ ] Script runs successfully in dry-run mode
- [ ] EC2 instances properly tagged
- [ ] Cron jobs set up and running
- [ ] Logs are being created
- [ ] Tested actual start/stop operations
- [ ] Monitoring set up for important instances

---

**🎓 Congratulations!** You now have a fully functional, bash-based EC2 scheduler that you can understand, modify, and maintain yourself. This is a great foundation for learning more advanced AWS automation!
