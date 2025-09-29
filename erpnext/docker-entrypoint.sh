#!/bin/bash
set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log() {
    echo -e "${BLUE}[$(date '+%Y-%m-%d %H:%M:%S')]${NC} $1"
}

error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

wait_for_service() {
    local host=$1
    local port=$2
    local service_name=$3
    
    log "Waiting for $service_name ($host:$port) to be ready..."
    
    while ! nc -z "$host" "$port"; do
        log "Waiting for $service_name..."
        sleep 2
    done
    
    success "$service_name is ready!"
}

# Wait for required services
wait_for_service "${DB_HOST:-db}" "${DB_PORT:-3306}" "MariaDB"

# Initialize bench if not already done
if [ ! -f "common_site_config.json" ]; then
    log "Initializing Frappe bench..."
    
    bench init \
        --skip-redis-config-generation \
        --skip-assets \
        --python "$(which python)" \
        .
    
    success "Bench initialized successfully"
fi

# Get Frappe if not already present
if [ ! -d "apps/frappe" ]; then
    log "Getting Frappe framework..."
    bench get-app --branch version-15 frappe https://github.com/frappe/frappe.git
    success "Frappe framework downloaded"
fi

# Copy ERPNext app if not in apps directory
if [ ! -d "apps/erpnext" ] && [ -d "/home/frappe/erpnext_source" ]; then
    log "Copying ERPNext source code..."
    cp -r /home/frappe/erpnext_source apps/erpnext
    success "ERPNext source copied"
fi

# Create site if it doesn't exist
SITE_NAME=${SITE_NAME:-localhost}
if [ ! -d "sites/$SITE_NAME" ]; then
    log "Creating new site: $SITE_NAME"
    
    # Configure database connection
    bench set-config -g db_host "${DB_HOST:-db}"
    bench set-config -g db_port "${DB_PORT:-3306}"
    
    # Create the site
    bench new-site "$SITE_NAME" \
        --mariadb-root-password "${DB_ROOT_PASSWORD:-admin}" \
        --admin-password "${ADMIN_PASSWORD:-admin}" \
        --no-mariadb-socket \
        --force
    
    success "Site created successfully"
    
    # Install ERPNext app
    log "Installing ERPNext app..."
    bench --site "$SITE_NAME" install-app erpnext
    success "ERPNext app installed"
    
    # Set configuration
    bench --site "$SITE_NAME" set-config developer_mode "${DEVELOPER_MODE:-1}"
    
    # Enable scheduler if not in developer mode
    if [ "${DEVELOPER_MODE:-1}" = "0" ]; then
        bench --site "$SITE_NAME" enable-scheduler
        log "Scheduler enabled for production mode"
    fi
fi

# Configure Redis URLs if provided
if [ -n "$REDIS_CACHE_URL" ]; then
    bench set-config -g redis_cache "$REDIS_CACHE_URL"
fi

if [ -n "$REDIS_QUEUE_URL" ]; then
    bench set-config -g redis_queue "$REDIS_QUEUE_URL"
fi

# Execute the command
case "$1" in
    start)
        log "Starting ERPNext..."
        exec bench start --skip-assets
        ;;
    worker)
        QUEUE_TYPE=${2:-default}
        log "Starting worker for queue: $QUEUE_TYPE"
        exec bench worker --queue "$QUEUE_TYPE"
        ;;
    schedule)
        log "Starting scheduler..."
        exec bench schedule
        ;;
    migrate)
        log "Running migrations..."
        bench --site "$SITE_NAME" migrate
        success "Migrations completed"
        ;;
    bash|shell)
        log "Starting shell..."
        exec /bin/bash
        ;;
    *)
        log "Executing command: $*"
        exec "$@"
        ;;
esac