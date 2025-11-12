#!/bin/bash

# =============================================================================
# N8N Docker Setup Script - Simplified for Development
# =============================================================================

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
NC='\033[0m' # No Color

# Script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# Print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_header() {
    echo -e "${PURPLE}================================${NC}"
    echo -e "${PURPLE}$1${NC}"
    echo -e "${PURPLE}================================${NC}"
}

# Show help
show_help() {
    print_header "N8N Docker Setup Help - Dev Environment"
    echo "Usage: $0 [COMMAND] [OPTIONS]"
    echo ""
    echo "Commands:"
    echo "  start           Start all services (auto-initializes if needed)"
    echo "  stop            Stop all services"
    echo "  restart         Restart all services"
    echo "  logs [service]  Show logs (optionally for specific service)"
    echo "  ps              Show running containers"
    echo "  status          Show status of all services"
    echo "  backup          Create backup of data"
    echo "  restore         Restore data from backup"
    echo "  update          Update all images"
    echo "  clean           Clean up unused containers and images"
    echo "  health          Check health of all services"
    echo "  setup           Initialize project manually (copy .env, create directories)"
    echo "  reset           Reset all data (WARNING: destructive)"
    echo "  shell [service] Open shell in container"
    echo "  help            Show this help message"
    echo ""
    echo "Services:"
    echo "  - n8n (port 5678) - Always enabled"
    echo "  - postgres (port 5432) - Optional"
    echo "  - redis (port 6379) - Optional"
    echo "  - evolutionapi (port 8080) - Optional"
    echo ""
    echo "Optional Services Management:"
    echo "  $0 config [service]         # Show service configuration"
    echo "  $0 config enable postgres   # Enable PostgreSQL"
    echo "  $0 config enable redis      # Enable Redis"
    echo "  $0 config enable evolutionapi # Enable EvolutionAPI"
    echo "  $0 config disable postgres  # Disable PostgreSQL"
    echo "  $0 config list              # List all services and status"
    echo ""
    echo "Examples:"
    echo "  $0 start                    # Start all services"
    echo "  $0 logs n8n                 # Show n8n logs only"
    echo "  $0 backup                   # Create backup"
    echo "  $0 shell postgres           # Open postgres shell"
    echo ""
}

# Load environment variables
load_env() {
    check_env
    source .env
}

# Show service configuration
show_config() {
    local service=$1
    
    load_env
    
    print_header "N8N Docker Configuration"
    echo "Core Service:"
    echo "  ✓ n8n (port ${N8N_PORT})"
    echo ""
    echo "Optional Services:"
    echo "  $([ "$ENABLE_POSTGRESQL" == "true" ] && echo "✓" || echo "✗") PostgreSQL (port ${POSTGRES_PORT})"
    echo "  $([ "$ENABLE_REDIS" == "true" ] && echo "✓" || echo "✗") Redis (port ${REDIS_PORT})"
    echo "  $([ "$ENABLE_EVOLUTIONAPI" == "true" ] && echo "✓" || echo "✗") EvolutionAPI (port ${EVOLUTION_API_PORT})"
    echo ""
    echo "Primary Database: SQLite (always active for n8n config)"
    echo "Additional PostgreSQL: Available for workflow data sources"
    echo ""
    
    if [ -n "$service" ]; then
        case "$service" in
            postgres)
                echo "PostgreSQL Configuration:"
                echo "  Host: postgres:${POSTGRES_PORT}"
                echo "  Database: ${POSTGRES_DB}"
                echo "  User: ${POSTGRES_USER}"
                echo "  Enabled: ${ENABLE_POSTGRESQL}"
                echo ""
                echo "  📋 Note: SQLite remains n8n's primary database"
                echo "  📋 PostgreSQL serves as additional data source for workflows"
                echo "  📋 Connection string: postgresql://${POSTGRES_USER}:${POSTGRES_PASSWORD}@postgres:5432/${POSTGRES_DB}"
                ;;
            redis)
                echo "Redis Configuration:"
                echo "  Host: redis:${REDIS_PORT}"
                echo "  Database: ${REDIS_DB}"
                echo "  Enabled: ${ENABLE_REDIS}"
                ;;
            evolutionapi)
                echo "EvolutionAPI Configuration:"
                echo "  Host: evolutionapi:${EVOLUTION_API_PORT}"
                echo "  Enabled: ${ENABLE_EVOLUTIONAPI}"
                ;;
            *)
                print_error "Unknown service: $service"
                return 1
                ;;
        esac
    fi
}

# Enable or disable a service
configure_service() {
    local action=$1
    local service=$2
    
    if [ -z "$action" ] || [ -z "$service" ]; then
        print_error "Usage: $0 config <enable|disable> <service>"
        print_status "Available services: postgres, redis, evolutionapi"
        return 1
    fi
    
    load_env
    
    case "$service" in
        postgres)
            var_name="ENABLE_POSTGRESQL"
            ;;
        redis)
            var_name="ENABLE_REDIS"
            ;;
        evolutionapi)
            var_name="ENABLE_EVOLUTIONAPI"
            ;;
        *)
            print_error "Unknown service: $service"
            print_status "Available services: postgres, redis, evolutionapi"
            return 1
            ;;
    esac
    
    # Update the .env file
    if [ "$action" == "enable" ]; then
        value="true"
        action_desc="enabled"
    elif [ "$action" == "disable" ]; then
        value="false"
        action_desc="disabled"
    else
        print_error "Invalid action: $action"
        print_status "Use: enable or disable"
        return 1
    fi
    
    # Update the variable in .env
    sed -i "s/^${var_name}=.*/${var_name}=${value}/" .env
    
    print_status "Service $service $action_desc"
    print_warning "You need to restart n8n for changes to take effect:"
    echo "  $0 restart"
}

# List all services and their status
list_services() {
    load_env
    
    print_header "N8N Docker Services Status"
    echo "Core Service:"
    echo "  ✓ n8n (port ${N8N_PORT})"
    echo ""
    echo "Optional Services:"
    echo "  $([ "$ENABLE_POSTGRESQL" == "true" ] && echo "✓" || echo "✗") PostgreSQL (port ${POSTGRES_PORT})"
    echo "  $([ "$ENABLE_REDIS" == "true" ] && echo "✓" || echo "✗") Redis (port ${REDIS_PORT})"
    echo "  $([ "$ENABLE_EVOLUTIONAPI" == "true" ] && echo "✓" || echo "✗") EvolutionAPI (port ${EVOLUTION_API_PORT})"
    echo ""
    echo "Primary Database: SQLite (always active for n8n config)"
    echo "Additional PostgreSQL: Available for workflow data sources"
    echo ""
    echo "Use '$0 config <enable|disable> <service>' to modify services"
}

# Check if .env file exists
check_env() {
    if [ ! -f .env ]; then
        print_error ".env file not found!"
        print_status "Copy .env.example to .env and customize it:"
        echo "  cp .env.example .env"
        exit 1
    fi
}

# Initialize project
setup_project() {
    print_header "Initializing N8N Docker Dev Environment"
    
    # Copy .env if it doesn't exist
    if [ ! -f .env ]; then
        cp .env.example .env
        print_status "Created .env file from template"
        print_warning "Please edit .env file with your configuration!"
    else
        print_warning ".env file already exists"
    fi
    
    # Create necessary directories
    mkdir -p custom-nodes
    mkdir -p backups
    mkdir -p logs
    
    print_status "Project initialization completed!"
    print_status "Services will be available at:"
    echo "  - n8n: http://localhost:5678"
    echo "  - postgres: localhost:5432"
    echo "  - redis: localhost:6379"
    echo "  - evolutionapi: http://localhost:8080"
}

# Start services
start_services() {
    print_header "Starting N8N Dev Environment"
    
    # Auto-initialize if .env doesn't exist
    if [ ! -f .env ]; then
        print_warning ".env file not found - initializing project automatically..."
        setup_project
        print_status "Project initialized. Starting services..."
        echo ""
    fi
    
    check_env
    
    # Load environment variables
    source .env
    
    # Apply optional services configuration to docker-compose.yml
    apply_docker_compose_config
    
    docker-compose up -d
    print_status "Services started! Access n8n at http://localhost:5678"
    print_status "Default credentials: admin / admin123"
    print_status "Tip: Run './setup.sh config' to view/enable optional services"
}

# Apply configuration to docker-compose.yml based on enabled services
apply_docker_compose_config() {
    local temp_file="docker-compose.tmp.yml"
    
    # Start with base n8n service
    cat > "$temp_file" << 'EOF'
version: '3.8'

services:
  # n8n service (always enabled)
  n8n:
    image: n8nio/n8n:latest
    container_name: n8n
    restart: unless-stopped
    ports:
      - "${N8N_PORT}:5678"
    environment:
      - N8N_BASIC_AUTH_ACTIVE=${N8N_BASIC_AUTH_ACTIVE}
      - N8N_BASIC_AUTH_USER=${N8N_BASIC_AUTH_USER}
      - N8N_BASIC_AUTH_PASSWORD=${N8N_BASIC_AUTH_PASSWORD}
      - N8N_HOST=${N8N_HOST}
      - N8N_PORT=5678
      - N8N_PROTOCOL=${N8N_PROTOCOL}
      - WEBHOOK_URL=${WEBHOOK_URL}
      - N8N_EDITOR_BASE_URL=${N8N_EDITOR_BASE_URL}
      - N8N_ENCRYPTION_KEY=${N8N_ENCRYPTION_KEY}
      - GENERIC_TIMEZONE=${GENERIC_TIMEZONE}
      - DB_TYPE=${N8N_DB_TYPE:-n8ndb}
EOF

    # PostgreSQL is available as additional data source for workflows

    # Add Redis if enabled
    if [ "$ENABLE_REDIS" == "true" ]; then
        cat >> "$temp_file" << 'EOF'
      - REDIS_HOST=redis
      - REDIS_PORT=6379
      - REDIS_DB=${REDIS_DB}
      - REDIS_PASSWORD=${REDIS_PASSWORD}
EOF
    fi

    # Continue with n8n service
    cat >> "$temp_file" << 'EOF'
    volumes:
      - n8n_data:/home/node/.n8n
      - ./custom-nodes:/home/node/.n8n/custom
    networks:
      - n8n_network
EOF

    # Add depends_on for enabled services
    if [ "$ENABLE_POSTGRESQL" == "true" ] || [ "$ENABLE_REDIS" == "true" ]; then
        echo "    depends_on:" >> "$temp_file"
        [ "$ENABLE_POSTGRESQL" == "true" ] && echo "      - postgres" >> "$temp_file"
        [ "$ENABLE_REDIS" == "true" ] && echo "      - redis" >> "$temp_file"
    fi

    # Add PostgreSQL service if enabled
    if [ "$ENABLE_POSTGRESQL" == "true" ]; then
        cat >> "$temp_file" << 'EOF'

  # PostgreSQL database (optional)
  postgres:
    image: postgres:15-alpine
    container_name: n8n_postgres
    restart: unless-stopped
    environment:
      - POSTGRES_DB=${POSTGRES_DB}
      - POSTGRES_USER=${POSTGRES_USER}
      - POSTGRES_PASSWORD=${POSTGRES_PASSWORD}
      - TZ=America/Manaus
      - PGTZ=America/Manaus
      - PGDATA=/var/lib/postgresql/data/pgdata
    volumes:
      - postgres_data:/var/lib/postgresql/data
      - ./docker/postgres/init.sql:/docker-entrypoint-initdb.d/init.sql:ro
    networks:
      - n8n_network
EOF
    fi

    # Add Redis service if enabled
    if [ "$ENABLE_REDIS" == "true" ]; then
        cat >> "$temp_file" << 'EOF'

  # Redis cache (optional)
  redis:
    image: redis:7-alpine
    container_name: n8n_redis
    restart: unless-stopped
    command: redis-server --requirepass ${REDIS_PASSWORD} --appendonly yes
    volumes:
      - redis_data:/data
    networks:
      - n8n_network
EOF
    fi

    # Add EvolutionAPI if enabled
    if [ "$ENABLE_EVOLUTIONAPI" == "true" ]; then
        cat >> "$temp_file" << 'EOF'

  # EvolutionAPI (WhatsApp Business API) - optional
  evolutionapi:
    image: evolutionapi/evolution:latest
    container_name: n8n_evolution_api
    restart: unless-stopped
    ports:
      - "${EVOLUTION_API_PORT}:8080"
    environment:
      - SERVER_PORT=8080
      - EVOLUTION_API=true
    volumes:
      - evolution_data:/evolution/instance
    networks:
      - n8n_network
EOF
    fi

    # Add volumes section
    cat >> "$temp_file" << 'EOF'

volumes:
  n8n_data:
EOF

    [ "$ENABLE_POSTGRESQL" == "true" ] && echo "  postgres_data:" >> "$temp_file"
    [ "$ENABLE_REDIS" == "true" ] && echo "  redis_data:" >> "$temp_file"
    [ "$ENABLE_EVOLUTIONAPI" == "true" ] && echo "  evolution_data:" >> "$temp_file"

    # Add networks section
    cat >> "$temp_file" << 'EOF'

networks:
  n8n_network:
    driver: bridge
EOF

    # Replace the original docker-compose.yml
    mv "$temp_file" docker-compose.yml
}

# Stop services
stop_services() {
    print_header "Stopping N8N Services"
    docker-compose down
    print_status "Services stopped"
}

# Restart services
restart_services() {
    print_header "Restarting N8N Services"
    docker-compose restart
    print_status "Services restarted"
}

# Show logs
show_logs() {
    local service=$1
    if [ -z "$service" ]; then
        docker-compose logs -f
    else
        docker-compose logs -f "$service"
    fi
}

# Show containers
show_containers() {
    print_header "Running Containers"
    docker-compose ps
}

# Show status
show_status() {
    print_header "Service Status"
    docker-compose ps
    echo ""
    print_header "Resource Usage"
    docker stats --no-stream --format "table {{.Container}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.NetIO}}\t{{.BlockIO}}"
}

# Create backup
create_backup() {
    print_header "Creating Backup"
    
    local backup_dir="backups/$(date +%Y%m%d_%H%M%S)"
    mkdir -p "$backup_dir"
    
    print_status "Backing up PostgreSQL database..."
    docker-compose exec -T postgres pg_dump -U n8n n8n > "$backup_dir/database.sql"
    
    print_status "Backing up n8n data..."
    docker run --rm -v n8n_data:/data -v "$(pwd)/$backup_dir":/backup alpine tar czf /backup/n8n_data.tar.gz -C /data .
    
    print_status "Backing up Redis data..."
    docker run --rm -v redis_data:/data -v "$(pwd)/$backup_dir":/backup alpine tar czf /backup/redis_data.tar.gz -C /data .
    
    print_status "Backup created in: $backup_dir"
}

# Restore backup
restore_backup() {
    print_header "Available Backups"
    ls -la backups/ || {
        print_error "No backups found!"
        exit 1
    }
    
    echo ""
    echo "Enter backup directory name (from the list above):"
    read -r backup_dir
    
    if [ ! -d "backups/$backup_dir" ]; then
        print_error "Backup directory not found!"
        exit 1
    fi
    
    print_warning "This will restore data from backup: $backup_dir"
    print_warning "Current data will be overwritten!"
    echo ""
    echo "Are you sure? (yes/no)"
    read -r confirm
    
    if [ "$confirm" != "yes" ]; then
        print_status "Restore cancelled"
        exit 0
    fi
    
    print_status "Stopping services..."
    docker-compose down
    
    print_status "Restoring PostgreSQL database..."
    docker-compose up -d postgres
    sleep 5
    docker-compose exec -T postgres psql -U n8n -d n8n < "backups/$backup_dir/database.sql"
    
    print_status "Restoring n8n data..."
    docker run --rm -v n8n_data:/data -v "$(pwd)/backups/$backup_dir":/backup alpine sh -c "rm -rf /data/* && tar xzf /backup/n8n_data.tar.gz -C /"
    
    print_status "Restoring Redis data..."
    docker run --rm -v redis_data:/data -v "$(pwd)/backups/$backup_dir":/backup alpine sh -c "rm -rf /data/* && tar xzf /backup/redis_data.tar.gz -C /"
    
    print_status "Starting all services..."
    docker-compose up -d
    
    print_status "Restore completed!"
}

# Update images
update_images() {
    print_header "Updating Images"
    docker-compose pull
    docker-compose up -d
    print_status "Images updated!"
}

# Clean up
clean_up() {
    print_header "Cleaning Up"
    docker system prune -f
    docker volume prune -f
    print_status "Cleanup completed!"
}

# Health check
health_check() {
    print_header "Health Check"
    
    # Check if containers are running
    local running_containers=$(docker-compose ps -q | wc -l)
    local total_containers=$(docker-compose ps -a -q | wc -l)
    
    echo "Containers: $running_containers/$total_containers running"
    
    # Check each service
    for service in n8n postgres redis evolutionapi; do
        if docker-compose ps | grep -q "$service"; then
            if [ "$(docker-compose ps -q $service | xargs docker inspect -f '{{.State.Health.Status}}' 2>/dev/null || echo 'unknown')" == "healthy" ] || \
               [ "$(docker-compose ps -q $service | xargs docker inspect -f '{{.State.Status}}' 2>/dev/null)" == "running" ]; then
                print_status "$service: Running"
            else
                print_error "$service: Not healthy"
            fi
        else
            print_error "$service: Not found"
        fi
    done
}

# Reset all data
reset_all() {
    print_header "Reset All Data"
    print_warning "This will delete ALL data and containers!"
    echo ""
    echo "Are you absolutely sure? (yes/no)"
    read -r confirm
    
    if [ "$confirm" != "yes" ]; then
        print_status "Reset cancelled"
        exit 0
    fi
    
    print_status "Stopping and removing containers..."
    docker-compose down -v
    
    print_status "Removing volumes..."
    docker volume prune -f
    
    print_status "Reset completed!"
}

# Open shell
open_shell() {
    local service=$1
    if [ -z "$service" ]; then
        print_error "Please specify a service name"
        exit 1
    fi
    
    case $service in
        postgres)
            docker-compose exec postgres psql -U n8n -d n8n
            ;;
        n8n)
            docker-compose exec n8n sh
            ;;
        redis)
            docker-compose exec redis sh
            ;;
        *)
            docker-compose exec "$service" sh
            ;;
    esac
}

# Main script logic
main() {
    case "$1" in
        start)
            start_services
            ;;
        stop)
            stop_services
            ;;
        restart)
            restart_services
            ;;
        logs)
            show_logs "$2"
            ;;
        ps)
            show_containers
            ;;
        status)
            show_status
            ;;
        backup)
            create_backup
            ;;
        restore)
            restore_backup
            ;;
        update)
            update_images
            ;;
        clean)
            clean_up
            ;;
        health)
            health_check
            ;;
        setup)
            setup_project
            ;;
        reset)
            reset_all
            ;;
        shell)
            open_shell "$2"
            ;;
        config)
            if [ -z "$2" ]; then
                list_services
            elif [ "$2" == "list" ]; then
                list_services
            elif [ "$2" == "enable" ]; then
                configure_service "enable" "$3"
            elif [ "$2" == "disable" ]; then
                configure_service "disable" "$3"
            else
                show_config "$2"
            fi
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
}

# Check if docker-compose is available
if ! command -v docker-compose &> /dev/null; then
    print_error "docker-compose not found! Please install it first."
    exit 1
fi

# Run main function with all arguments
main "$@"