#!/usr/bin/env bash
set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'
BOLD='\033[1m'

clear_screen() {
    printf "\033[2J\033[H"
}

draw_line() {
    printf "${BLUE}%.0s─${NC}" {1..60}
    echo ""
}

draw_header() {
    echo ""
    printf "${BOLD}${CYAN}  ContainerOps AI Dashboard${NC}\n"
    printf "${BLUE}  $(date '+%Y-%m-%d %H:%M:%S')${NC}\n"
    draw_line
}

get_container_status() {
    local container=$1
    local status
    status=$(docker inspect --format='{{.State.Status}}' "$container" 2>/dev/null || echo "not found")
    echo "$status"
}

get_health_status() {
    local container=$1
    local health
    health=$(docker inspect --format='{{.State.Health.Status}}' "$container" 2>/dev/null || echo "unknown")
    echo "$health"
}

get_container_uptime() {
    local container=$1
    local started_at
    started_at=$(docker inspect --format='{{.State.StartedAt}}' "$container" 2>/dev/null || echo "unknown")
    if [ "$started_at" != "unknown" ]; then
        local start_epoch
        start_epoch=$(date -j -f "%Y-%m-%dT%H:%M:%S" "${started_at%.*}" "+%s" 2>/dev/null || echo "0")
        local now_epoch
        now_epoch=$(date "+%s")
        local diff=$((now_epoch - start_epoch))
        local hours=$((diff / 3600))
        local minutes=$(( (diff % 3600) / 60 ))
        local seconds=$((diff % 60))
        printf "%02d:%02d:%02d" $hours $minutes $seconds
    else
        echo "N/A"
    fi
}

get_cpu_usage() {
    local container=$1
    docker stats --no-stream --format "{{.CPUCUsage}}" "$container" 2>/dev/null | head -1 || echo "N/A"
}

get_memory_usage() {
    local container=$1
    docker stats --no-stream --format "{{.MemUsage}}" "$container" 2>/dev/null | head -1 || echo "N/A"
}

colorize_status() {
    local status=$1
    case $status in
        running|healthy)
            printf "${GREEN}●${NC} %s" "$status"
            ;;
        unhealthy|exited|dead)
            printf "${RED}●${NC} %s" "$status"
            ;;
        starting|restarting)
            printf "${YELLOW}●${NC} %s" "$status"
            ;;
        *)
            printf "${RED}●${NC} %s" "$status"
            ;;
    esac
}

print_container_info() {
    local name=$1
    local container=$2
    
    local status
    status=$(get_container_status "$container")
    local health
    health=$(get_health_status "$container")
    local uptime
    uptime=$(get_container_uptime "$container")
    
    printf "${BOLD}  %-20s${NC}" "$name"
    colorize_status "$status"
    echo ""
    
    printf "    ${CYAN}Health:${NC}    "
    colorize_status "$health"
    echo ""
    
    printf "    ${CYAN}Uptime:${NC}   %s\n" "$uptime"
    echo ""
}

print_api_health() {
    printf "  ${CYAN}API Health:${NC}  "
    local response
    response=$(curl -s http://localhost:8000/health 2>/dev/null || echo '{"status":"unreachable"}')
    local status
    status=$(echo "$response" | grep -o '"status":"[^"]*"' | cut -d'"' -f4)
    local db
    db=$(echo "$response" | grep -o '"database":"[^"]*"' | cut -d'"' -f4)
    
    case $status in
        healthy)
            printf "${GREEN}%s${NC}" "$status"
            ;;
        *)
            printf "${RED}%s${NC}" "$status"
            ;;
    esac
    echo ""
    
    printf "    ${CYAN}Database:${NC} "
    case $db in
        connected)
            printf "${GREEN}%s${NC}" "$db"
            ;;
        *)
            printf "${RED}%s${NC}" "$db"
            ;;
    esac
    echo ""
    echo ""
}

print_user_count() {
    printf "  ${CYAN}Users:${NC}      "
    local response
    response=$(curl -s http://localhost:8000/users/ 2>/dev/null || echo "[]")
    local count
    count=$(echo "$response" | grep -o '"id"' | wc -l | tr -d ' ')
    printf "%s\n" "$count"
    echo ""
}

print_network_info() {
    printf "  ${CYAN}Network:${NC}    "
    docker network inspect dockers_app_network --format '{{.IPAM.Config}}' 2>/dev/null | grep -o '172\.[0-9]*\.[0-9]*\.[0-9]*' | head -1 || echo "N/A"
    echo ""
}

print_volume_info() {
    printf "  ${CYAN}Volume:${NC}     "
    docker volume inspect dockers_postgres_data --format '{{.Mountpoint}}' 2>/dev/null || echo "N/A"
    echo ""
}

print_recent_logs() {
    printf "  ${CYAN}Recent Logs:${NC}\n"
    docker compose logs --tail=3 2>/dev/null | sed 's/^/    /' || echo "    No logs available"
    echo ""
}

show_dashboard() {
    while true; do
        clear_screen
        draw_header
        
        echo ""
        printf "${BOLD}  Services${NC}\n"
        echo ""
        
        print_container_info "API" "containerops-api"
        print_container_info "PostgreSQL" "containerops-postgres"
        
        draw_line
        echo ""
        printf "${BOLD}  Health${NC}\n"
        echo ""
        
        print_api_health
        print_user_count
        
        draw_line
        echo ""
        printf "${BOLD}  System${NC}\n"
        echo ""
        
        print_network_info
        print_volume_info
        
        draw_line
        echo ""
        printf "${BOLD}  Logs${NC}\n"
        echo ""
        
        print_recent_logs
        
        draw_line
        printf "  ${YELLOW}Press Ctrl+C to exit${NC}\n"
        echo ""
        
        sleep 5
    done
}

show_dashboard
