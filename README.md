# EC2 Scheduler - Automated Instance Management

[![Bash](https://img.shields.io/badge/bash-4.0%2B-green.svg)](https://www.gnu.org/software/bash/)
[![AWS CLI](https://img.shields.io/badge/AWS%20CLI-2.0%2B-orange.svg)](https://aws.amazon.com/cli/)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

A professional bash-based automation system for scheduling EC2 instances to start and stop automatically, helping reduce AWS costs by up to 70% during off-hours.

## 🎯 Features

- **Automatic Scheduling**: Start instances at 8 AM, stop at 8 PM (configurable)
- **Tag-Based Management**: Only manages instances with specific tags
- **Safety First**: Dry-run mode for testing without affecting instances
- **Comprehensive Logging**: Detailed logs for monitoring and troubleshooting
- **Error Handling**: Robust error handling and validation
- **User-Friendly**: Interactive setup with multiple schedule options
- **Cost Savings**: Reduce EC2 costs by automatically stopping unused instances

## 📋 Prerequisites

- AWS CLI configured with appropriate permissions
- Bash 4.0 or higher
- `jq` for JSON parsing (optional but recommended)
- Linux/Unix environment with cron support

## 🚀 Quick Start

### 1. Clone the Repository
```bash
git clone https://github.com/YOUR-USERNAME/ec2-scheduler.git
cd ec2-scheduler
```

### 2. Make Scripts Executable
```bash
chmod +x *.sh
```

### 3. Create and Tag EC2 Instance
```bash
# Create a test instance
aws ec2 run-instances \
    --image-id ami-0d53d72369335a9d6 \
    --instance-type t2.micro \
    --tag-specifications 'ResourceType=instance,Tags=[{Key=AutoSchedule,Value=true},{Key=Name,Value=TestServer}]'
```

### 4. Set Up Automation
```bash
./setup_cron_scheduler.sh
```

### 5. Test the Setup
```bash
./test_bash_scheduler.sh
```

## 📁 Project Structure

```
ec2-scheduler/
├── ec2_scheduler.sh          # Main script for start/stop operations
├── setup_cron_scheduler.sh   # Interactive setup for automation
├── test_bash_scheduler.sh    # Testing and validation script
├── cron_wrapper.sh          # Cron job wrapper (auto-generated)
├── SIMPLE_GUIDE.md          # Beginner-friendly guide
├── README_BASH.md           # Detailed technical documentation
└── .gitignore               # Git ignore file
```

## 🔧 Usage

### Manual Operation
```bash
# Start tagged instances
./ec2_scheduler.sh start

# Stop tagged instances
./ec2_scheduler.sh stop

# Test mode (safe - shows what would happen)
DRY_RUN=true ./ec2_scheduler.sh start
```

### Environment Variables
| Variable | Default | Description |
|----------|---------|-------------|
| `TAG_KEY` | `AutoSchedule` | Tag key to identify instances |
| `TAG_VALUE` | `true` | Tag value to identify instances |
| `AWS_DEFAULT_REGION` | `us-west-1` | AWS region to operate in |
| `DRY_RUN` | `false` | Enable test mode |

### Custom Configuration
```bash
# Use different tags
TAG_KEY=Environment TAG_VALUE=dev ./ec2_scheduler.sh start

# Use different region
AWS_DEFAULT_REGION=us-east-1 ./ec2_scheduler.sh stop
```

## 📅 Scheduling Options

The setup script provides several scheduling options:

1. **Business Hours**: 9 AM - 6 PM, weekdays only
2. **Extended Hours**: 8 AM - 8 PM, weekdays only
3. **Daily Schedule**: 9 AM - 6 PM, every day
4. **Custom Schedule**: Define your own cron expressions

## 📊 Monitoring

### View Logs
```bash
# Daily logs
cat /tmp/ec2_scheduler_$(date +%Y%m%d).log

# Cron execution logs
ls -la /var/log/ec2-scheduler/
```

### Check Cron Jobs
```bash
# List active cron jobs
crontab -l

# View cron service status
sudo systemctl status cron
```

## 🛡️ Security Features

- **Least Privilege**: Only requires necessary EC2 permissions
- **Tag-Based Access**: Only manages specifically tagged instances
- **Dry-Run Mode**: Test operations without affecting resources
- **Comprehensive Logging**: Full audit trail of all operations
- **Input Validation**: Validates all inputs and configurations

## 🎓 Learning Outcomes

This project demonstrates proficiency in:

- **Bash Scripting**: Advanced shell scripting techniques
- **AWS CLI**: EC2 service integration and automation
- **System Administration**: Cron job management and scheduling
- **Error Handling**: Robust error handling and logging
- **User Experience**: Interactive setup and user-friendly interfaces
- **DevOps Practices**: Infrastructure automation and cost optimization

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- AWS CLI documentation and best practices
- Bash scripting community resources
- Cron scheduling standards and conventions

## 📞 Support

If you encounter any issues or have questions:

1. Check the [SIMPLE_GUIDE.md](SIMPLE_GUIDE.md) for basic usage
2. Review [README_BASH.md](README_BASH.md) for technical details
3. Check the logs for error messages
4. Open an issue on GitHub

---

**💡 Pro Tip**: Always test with `DRY_RUN=true` before running in production!

**🎯 Cost Savings**: This automation can reduce your EC2 costs by 60-70% by automatically stopping instances during off-hours.
