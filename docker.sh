#!/bin/bash

# Make script executable with: chmod +x docker.sh

check_ports() {
  echo "Checking if required ports are available..."
  
  # Check if port 8000 is already in use
  if netstat -tuln | grep -q ":8000 "; then
    echo "Warning: Port 8000 is already in use. The Nginx service might not start properly."
  fi
  
  # Check if port 8080 is already in use
  if netstat -tuln | grep -q ":8080 "; then
    echo "Warning: Port 8080 is already in use. The Reverb WebSocket service might not start properly."
  fi
}

case "$1" in
  up)
    check_ports
    docker compose up -d
    echo "Docker containers started"
    ;;
  down)
    docker compose down
    echo "Docker containers stopped"
    ;;
  build)
    docker compose build
    echo "Docker containers built"
    ;;
  logs)
    docker compose logs -f
    ;;
  init)
    # Copy Docker env file if it exists
    if [ -f .env.docker ]; then
      cp .env.docker .env
      echo "Copied .env.docker to .env"
    else
      echo "Warning: .env.docker file not found. Using existing .env file if available."
    fi
    
    # Start containers
    docker compose up -d
    
    # Install dependencies
    docker compose exec app composer install
    
    # Setup application
    docker compose exec app php artisan key:generate
    docker compose exec app php artisan config:cache
    docker compose exec app php artisan route:cache
    
    # Create storage directories and set permissions
    docker compose exec app mkdir -p /var/www/html/storage/framework/views
    docker compose exec app mkdir -p /var/www/html/storage/framework/cache
    docker compose exec app mkdir -p /var/www/html/storage/framework/sessions
    docker compose exec app mkdir -p /var/www/html/bootstrap/cache
    docker compose exec app chown -R www-data:www-data /var/www/html/storage /var/www/html/bootstrap/cache
    docker compose exec app chmod -R 775 /var/www/html/storage /var/www/html/bootstrap/cache
    
    echo "Application initialized"
    ;;
  bash)
    docker compose exec app bash
    ;;
  reverb)
    docker compose exec reverb bash
    ;;
  restart)
    docker compose down
    check_ports
    docker compose up -d
    echo "Docker containers restarted"
    ;;
  fix-permissions)
    echo "Fixing storage directory permissions..."
    docker compose exec app mkdir -p /var/www/html/storage/framework/views
    docker compose exec app mkdir -p /var/www/html/storage/framework/cache
    docker compose exec app mkdir -p /var/www/html/storage/framework/sessions
    docker compose exec app mkdir -p /var/www/html/bootstrap/cache
    docker compose exec app chown -R www-data:www-data /var/www/html/storage /var/www/html/bootstrap/cache
    docker compose exec app chmod -R 775 /var/www/html/storage /var/www/html/bootstrap/cache
    echo "Storage permissions fixed"
    ;;
  check-ports)
    check_ports
    ;;
  *)
    echo "Usage: $0 {up|down|build|logs|init|bash|reverb|restart|check-ports|fix-permissions}"
    exit 1
    ;;
esac

exit 0
