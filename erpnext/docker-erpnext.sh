#!/bin/bash

# ERPNext Docker Management Script
# Usage: ./docker-erpnext.sh [command]

set -e

DOCKER_COMPOSE_FILE="docker-compose.yml"
ENV_FILE=".env"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if Docker and Docker Compose are installed
check_dependencies() {
    if ! command -v docker &> /dev/null; then
        print_error "Docker is not installed. Please install Docker first."
        exit 1
    fi

    if ! command -v docker-compose &> /dev/null && ! docker compose version &> /dev/null; then
        print_error "Docker Compose is not installed. Please install Docker Compose first."
        exit 1
    fi
}

# Create required directories
setup_directories() {
    print_status "Setting up directories..."
    mkdir -p sites logs
    print_success "Directories created successfully"
}

# Start the application
start() {
    check_dependencies
    setup_directories
    
    print_status "Starting ERPNext with Docker Compose..."
    docker-compose -f $DOCKER_COMPOSE_FILE --env-file $ENV_FILE up -d
    
    print_success "ERPNext is starting up!"
    print_status "Please wait a few minutes for the initialization to complete."
    print_status "You can check the logs with: ./docker-erpnext.sh logs"
    print_status "Access the application at: http://localhost:8000"
}

# Stop the application
stop() {
    print_status "Stopping ERPNext..."
    docker-compose -f $DOCKER_COMPOSE_FILE down
    print_success "ERPNext stopped successfully"
}

# Restart the application
restart() {
    print_status "Restarting ERPNext..."
    stop
    sleep 2
    start
}

# Show logs
logs() {
    if [ -z "$2" ]; then
        docker-compose -f $DOCKER_COMPOSE_FILE logs -f
    else
        docker-compose -f $DOCKER_COMPOSE_FILE logs -f "$2"
    fi
}

# Show status
status() {
    print_status "ERPNext Docker Containers Status:"
    docker-compose -f $DOCKER_COMPOSE_FILE ps
}

# Build containers
build() {
    print_status "Building ERPNext Docker images..."
    docker-compose -f $DOCKER_COMPOSE_FILE build --no-cache
    print_success "Build completed successfully"
}

# Clean up
cleanup() {
    print_warning "This will remove all containers, volumes, and data. Are you sure? (y/N)"
    read -r response
    if [[ "$response" =~ ^[Yy]$ ]]; then
        print_status "Cleaning up ERPNext Docker environment..."
        docker-compose -f $DOCKER_COMPOSE_FILE down -v --remove-orphans
        docker system prune -f
        print_success "Cleanup completed"
    else
        print_status "Cleanup cancelled"
    fi
}

# Enter container shell
shell() {
    service=${2:-erpnext}
    print_status "Opening shell in $service container..."
    docker-compose -f $DOCKER_COMPOSE_FILE exec $service bash
}

# Backup
backup() {
    timestamp=$(date +%Y%m%d_%H%M%S)
    backup_dir="backups"
    mkdir -p $backup_dir
    
    print_status "Creating backup..."
    docker-compose -f $DOCKER_COMPOSE_FILE exec db mysqldump -u root -p${DB_ROOT_PASSWORD:-admin123} --all-databases > "$backup_dir/erpnext_backup_$timestamp.sql"
    
    print_status "Backing up sites..."
    docker-compose -f $DOCKER_COMPOSE_FILE exec erpnext tar -czf /tmp/sites_backup_$timestamp.tar.gz -C /home/frappe/frappe-bench sites
    docker cp $(docker-compose -f $DOCKER_COMPOSE_FILE ps -q erpnext):/tmp/sites_backup_$timestamp.tar.gz "$backup_dir/"
    
    print_success "Backup created: $backup_dir/"
}

# Restore from backup
restore() {
    backup_file="$2"
    if [ -z "$backup_file" ]; then
        print_error "Please provide backup file path"
        exit 1
    fi
    
    if [ ! -f "$backup_file" ]; then
        print_error "Backup file not found: $backup_file"
        exit 1
    fi
    
    print_warning "This will overwrite existing data. Are you sure? (y/N)"
    read -r response
    if [[ "$response" =~ ^[Yy]$ ]]; then
        print_status "Restoring from backup: $backup_file"
        # Implementation depends on backup format
        print_status "Restore functionality needs to be implemented based on your backup format"
    else
        print_status "Restore cancelled"
    fi
}

# Show help
show_help() {
    echo "ERPNext Docker Management Script"
    echo ""
    echo "Usage: $0 [command]"
    echo ""
    echo "Commands:"
    echo "  start     - Start ERPNext application"
    echo "  stop      - Stop ERPNext application"
    echo "  restart   - Restart ERPNext application"
    echo "  status    - Show container status"
    echo "  logs      - Show application logs (optional: service name)"
    echo "  build     - Build Docker images"
    echo "  shell     - Open shell in container (optional: service name)"
    echo "  backup    - Create backup of database and files"
    echo "  restore   - Restore from backup (requires backup file path)"
    echo "  cleanup   - Remove all containers and data (DESTRUCTIVE)"
    echo "  help      - Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0 start"
    echo "  $0 logs erpnext"
    echo "  $0 shell db"
    echo "  $0 backup"
}

# Main script logic
case "${1:-help}" in
    start)
        start
        ;;
    stop)
        stop
        ;;
    restart)
        restart
        ;;
    status)
        status
        ;;
    logs)
        logs "$@"
        ;;
    build)
        build
        ;;
    shell)
        shell "$@"
        ;;
    backup)
        backup
        ;;
    restore)
        restore "$@"
        ;;
    cleanup)
        cleanup
        ;;
    help|--help|-h)
        show_help
        ;;
    *)
        print_error "Unknown command: $1"
        show_help
        exit 1
        ;;
esac