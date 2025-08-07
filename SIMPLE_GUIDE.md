# EC2 Scheduler - Simple Bash Solution

## 📁 **What You Have (Clean & Simple):**

### **4 Main Files:**
1. **`ec2_scheduler.sh`** - Main script that starts/stops EC2 instances
2. **`setup_cron_scheduler.sh`** - Sets up automatic scheduling 
3. **`test_bash_scheduler.sh`** - Tests everything safely
4. **`SIMPLE_GUIDE.md`** - This guide

### **2 Auto-Generated Files:**
5. **`cron_wrapper.sh`** - Created automatically by setup script
6. **`.ec2_scheduler_env`** - Environment settings file

---

## 🚀 **How to Use (3 Simple Steps):**

### **Step 1: Create EC2 Instance**
```bash
aws ec2 run-instances \
    --image-id ami-0d53d72369335a9d6 \
    --instance-type t2.micro \
    --min-count 1 --max-count 1 \
    --region us-west-1 \
    --tag-specifications 'ResourceType=instance,Tags=[{Key=AutoSchedule,Value=true},{Key=Name,Value=Test-Instance}]'
```

### **Step 2: Set Up Automation**
```bash
./setup_cron_scheduler.sh
# Choose your schedule (like option 2 for 8 AM-8 PM)
```

### **Step 3: Test It**
```bash
./test_bash_scheduler.sh
```

---

## 📝 **What Each Script Does:**

### **1. `ec2_scheduler.sh` - The Worker**
```bash
# Manual usage:
./ec2_scheduler.sh start    # Start tagged instances
./ec2_scheduler.sh stop     # Stop tagged instances

# Safe testing:
DRY_RUN=true ./ec2_scheduler.sh start  # Shows what would happen
```

**What it does:**
- Finds EC2 instances with `AutoSchedule=true` tag
- Starts stopped instances OR stops running instances
- Logs everything to `/tmp/ec2_scheduler_YYYYMMDD.log`
- Has safety mode (DRY_RUN) for testing

### **2. `setup_cron_scheduler.sh` - The Scheduler**
```bash
./setup_cron_scheduler.sh
```

**What it does:**
- Sets up automatic scheduling using Linux cron
- Gives you schedule options (business hours, extended hours, custom)
- Creates background jobs that run automatically
- No more manual work needed after setup

### **3. `test_bash_scheduler.sh` - The Tester**
```bash
./test_bash_scheduler.sh
```

**What it does:**
- Tests everything safely first (DRY_RUN mode)
- Checks if AWS CLI is working
- Shows what instances would be affected
- Lets you test actual start/stop if you want

---

## 🎯 **Current Status:**
✅ **Automation is set up** - Cron jobs created for 8 AM start, 8 PM stop
✅ **Scripts are working** - All bash scripts are functional
❌ **Need EC2 instance** - Create one with the command in Step 1 above

---

## 🔍 **Check Your Setup:**

### **See Your Cron Jobs:**
```bash
crontab -l
```

### **Test Manually:**
```bash
# Safe test (won't actually do anything)
DRY_RUN=true ./ec2_scheduler.sh start

# Check what instances exist
aws ec2 describe-instances --region us-west-1 --filters "Name=tag:AutoSchedule,Values=true" --output table
```

### **View Logs:**
```bash
# Today's log
cat /tmp/ec2_scheduler_$(date +%Y%m%d).log

# Cron logs
ls -la /var/log/ec2-scheduler/
```

---

## 💡 **Key Points:**
- **Only bash scripts** - No Python confusion
- **Automatic scheduling** - Runs in background via cron
- **Safe testing** - Always test with DRY_RUN first
- **Tag-based** - Only manages instances with `AutoSchedule=true`
- **Logging** - Everything is logged for troubleshooting

---

## 🎓 **For Your Mentor:**
*"I created a complete EC2 automation system using pure bash scripting that automatically starts instances at 8 AM and stops them at 8 PM on weekdays. The solution includes error handling, logging, safety features, and uses Linux cron for scheduling. It demonstrates advanced bash concepts like environment variables, AWS CLI integration, and system automation."*

**That's it! Simple, clean, and working.** 🚀
