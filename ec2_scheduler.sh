#!/bin/bash

# EC2 Scheduler - Bash Version (FIXED)
# This script starts/stops EC2 instances based on tags
# Usage: ./ec2_scheduler_fixed.sh start|stop

set -e  # Exit on any error

# Configuration (you can modify these)
TAG_KEY="${TAG_KEY:-AutoSchedule}"
TAG_VALUE="${TAG_VALUE:-true}"
REGION="${AWS_DEFAULT_REGION:-us-west-1}"  # Changed default to your region
DRY_RUN="${DRY_RUN:-false}"
LOG_FILE="/tmp/ec2_scheduler_$(date +%Y%m%d).log"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logging function
log() {
    local level=$1
    shift
    local message="$@"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    
    echo -e "${timestamp} [${level}] ${message}" | tee -a "$LOG_FILE"
}

log_info() {
    log "INFO" "${BLUE}$@${NC}"
}

log_success() {
    log "SUCCESS" "${GREEN}$@${NC}"
}

log_warning() {
    log "WARNING" "${YELLOW}$@${NC}"
}

log_error() {
    log "ERROR" "${RED}$@${NC}"
}

# Function to check if AWS CLI is configured
check_aws_config() {
    log_info "Checking AWS CLI configuration..."
    
    if ! command -v aws &> /dev/null; then
        log_error "AWS CLI is not installed. Please install it first."
        exit 1
    fi
    
    if ! aws sts get-caller-identity &> /dev/null; then
        log_error "AWS CLI is not configured or credentials are invalid."
        log_error "Please run 'aws configure' first."
        exit 1
    fi
    
    local account_id=$(aws sts get-caller-identity --query Account --output text)
    
    log_success "AWS CLI is configured"
    log_info "Account ID: $account_id"
    log_info "Using Region: $REGION"
}

# Function to find instances with specific tags (FIXED VERSION)
find_tagged_instances() {
    log_info "Searching for instances with tag ${TAG_KEY}=${TAG_VALUE} in region ${REGION}..."
    
    # Get instances with the specified tag - FIXED QUERY
    local instances_json=$(aws ec2 describe-instances \
        --region "$REGION" \
        --filters \
            "Name=tag:${TAG_KEY},Values=${TAG_VALUE}" \
            "Name=instance-state-name,Values=running,stopped,stopping,pending" \
        --query 'Reservations[*].Instances[*].[InstanceId,State.Name,InstanceType,Tags[?Key==`Name`].Value|[0]]' \
        --output json)
    
    # Check if we got any results
    if [ "$instances_json" = "[]" ] || [ -z "$instances_json" ]; then
        log_warning "No instances found with tag ${TAG_KEY}=${TAG_VALUE}"
        return 1
    fi
    
    # Parse JSON and display instances
    log_success "Found instances:"
    echo "$instances_json" | jq -r '.[][] | @tsv' | while IFS=$'\t' read -r instance_id state instance_type name; do
        name=${name:-"No Name"}
        log_info "  Instance: $instance_id ($name) - State: $state, Type: $instance_type"
    done
    
    # Return the raw data for processing
    echo "$instances_json"
}

# Function to start instances (FIXED VERSION)
start_instances() {
    log_info "=== STARTING INSTANCES ==="
    
    local instances_json=$(find_tagged_instances)
    if [ $? -ne 0 ]; then
        return 0
    fi
    
    # Extract stopped instances - FIXED PARSING
    local stopped_instances=$(echo "$instances_json" | jq -r '.[][] | select(.[1] == "stopped") | .[0]')
    local all_instances=$(echo "$instances_json" | jq -r '.[][] | .[0]')
    
    if [ -z "$stopped_instances" ]; then
        log_warning "No stopped instances found to start"
        if [ -n "$all_instances" ]; then
            log_info "All found instances are already running or in transition state"
        fi
        return 0
    fi
    
    local instance_count=$(echo "$stopped_instances" | wc -l)
    log_info "Found $instance_count stopped instances to start"
    
    if [ "$DRY_RUN" = "true" ]; then
        log_warning "DRY RUN MODE: Would start the following instances:"
        echo "$stopped_instances" | while read -r instance_id; do
            log_warning "  - $instance_id"
        done
        return 0
    fi
    
    # Start instances one by one for better error handling
    local success_count=0
    local failed_instances=""
    
    echo "$stopped_instances" | while read -r instance_id; do
        if [ -n "$instance_id" ]; then
            log_info "Starting instance: $instance_id"
            
            if aws ec2 start-instances --region "$REGION" --instance-ids "$instance_id" &> /dev/null; then
                log_success "Successfully initiated start for instance: $instance_id"
                ((success_count++))
            else
                log_error "Failed to start instance: $instance_id"
                failed_instances="$failed_instances $instance_id"
            fi
        fi
    done
    
    log_success "Start operation completed."
    
    if [ -n "$failed_instances" ]; then
        log_error "Failed to start instances:$failed_instances"
    fi
}

# Function to stop instances (FIXED VERSION)
stop_instances() {
    log_info "=== STOPPING INSTANCES ==="
    
    local instances_json=$(find_tagged_instances)
    if [ $? -ne 0 ]; then
        return 0
    fi
    
    # Extract running instances - FIXED PARSING
    local running_instances=$(echo "$instances_json" | jq -r '.[][] | select(.[1] == "running") | .[0]')
    local all_instances=$(echo "$instances_json" | jq -r '.[][] | .[0]')
    
    if [ -z "$running_instances" ]; then
        log_warning "No running instances found to stop"
        if [ -n "$all_instances" ]; then
            log_info "All found instances are already stopped or in transition state"
        fi
        return 0
    fi
    
    local instance_count=$(echo "$running_instances" | wc -l)
    log_info "Found $instance_count running instances to stop"
    
    if [ "$DRY_RUN" = "true" ]; then
        log_warning "DRY RUN MODE: Would stop the following instances:"
        echo "$running_instances" | while read -r instance_id; do
            log_warning "  - $instance_id"
        done
        return 0
    fi
    
    # Stop instances one by one for better error handling
    local success_count=0
    local failed_instances=""
    
    echo "$running_instances" | while read -r instance_id; do
        if [ -n "$instance_id" ]; then
            log_info "Stopping instance: $instance_id"
            
            if aws ec2 stop-instances --region "$REGION" --instance-ids "$instance_id" &> /dev/null; then
                log_success "Successfully initiated stop for instance: $instance_id"
                ((success_count++))
            else
                log_error "Failed to stop instance: $instance_id"
                failed_instances="$failed_instances $instance_id"
            fi
        fi
    done
    
    log_success "Stop operation completed."
    
    if [ -n "$failed_instances" ]; then
        log_error "Failed to stop instances:$failed_instances"
    fi
}

# Function to show usage
show_usage() {
    echo "Usage: $0 [start|stop] [options]"
    echo ""
    echo "Actions:"
    echo "  start    Start stopped EC2 instances with the specified tag"
    echo "  stop     Stop running EC2 instances with the specified tag"
    echo ""
    echo "Environment Variables:"
    echo "  TAG_KEY              Tag key to identify instances (default: AutoSchedule)"
    echo "  TAG_VALUE            Tag value to identify instances (default: true)"
    echo "  AWS_DEFAULT_REGION   AWS region (default: us-west-1)"
    echo "  DRY_RUN              Set to 'true' for testing (default: false)"
    echo ""
    echo "Examples:"
    echo "  $0 start                           # Start instances"
    echo "  $0 stop                            # Stop instances"
    echo "  DRY_RUN=true $0 start              # Test start without actually doing it"
    echo "  TAG_KEY=Environment TAG_VALUE=dev $0 stop  # Stop dev environment instances"
    echo ""
}

# Function to show current configuration
show_config() {
    log_info "=== CURRENT CONFIGURATION ==="
    log_info "Tag Key: $TAG_KEY"
    log_info "Tag Value: $TAG_VALUE"
    log_info "Region: $REGION"
    log_info "Dry Run: $DRY_RUN"
    log_info "Log File: $LOG_FILE"
    log_info "=============================="
}

# Main function
main() {
    local action="$1"
    
    # Show header
    echo "================================================"
    echo "      EC2 Scheduler - Bash Version (FIXED)"
    echo "================================================"
    echo ""
    
    # Check if action is provided
    if [ -z "$action" ]; then
        log_error "No action specified"
        show_usage
        exit 1
    fi
    
    # Show current configuration
    show_config
    echo ""
    
    # Check AWS configuration
    check_aws_config
    echo ""
    
    # Execute based on action
    case "$action" in
        "start")
            start_instances
            ;;
        "stop")
            stop_instances
            ;;
        "help"|"-h"|"--help")
            show_usage
            ;;
        *)
            log_error "Invalid action: $action"
            show_usage
            exit 1
            ;;
    esac
    
    echo ""
    log_success "Script execution completed. Check log file: $LOG_FILE"
}

# Run main function with all arguments
main "$@"
