# Alpes Andes - Main Makefile
# Manages the entire application stack (backend + frontend + database)

.PHONY: help dev prod stop clean logs shell test migrate build

# Colors for output
RED := \033[0;31m
GREEN := \033[0;32m
YELLOW := \033[1;33m
NC := \033[0m # No Color

help: ## Show this help message
	@echo "$(GREEN)Alpes Andes - Available Commands$(NC)"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  $(YELLOW)%-20s$(NC) %s\n", $$1, $$2}'

# ==============================================================================
# DEVELOPMENT
# ==============================================================================

dev: ## Start development environment (all services)
	@echo "$(GREEN)Starting development environment...$(NC)"
	cd infra && docker compose -f docker-compose.dev.yml up --build

dev-d: ## Start development environment in detached mode
	@echo "$(GREEN)Starting development environment (detached)...$(NC)"
	cd infra && docker compose -f docker-compose.dev.yml up -d --build

dev-backend: ## Start only backend services (MySQL + Django)
	@echo "$(GREEN)Starting backend services...$(NC)"
	cd infra && docker compose -f docker-compose.dev.yml up mysql backend

dev-frontend: ## Start only frontend service
	@echo "$(GREEN)Starting frontend service...$(NC)"
	cd infra && docker compose -f docker-compose.dev.yml up web

# ==============================================================================
# PRODUCTION
# ==============================================================================

prod: ## Start production environment
	@echo "$(GREEN)Starting production environment...$(NC)"
	cd infra && docker compose -f docker-compose.prod.yml up -d --build

prod-build: ## Build production images without starting
	@echo "$(GREEN)Building production images...$(NC)"
	cd infra && docker compose -f docker-compose.prod.yml build

# ==============================================================================
# CONTROL
# ==============================================================================

stop: ## Stop all running containers
	@echo "$(YELLOW)Stopping all containers...$(NC)"
	cd infra && docker compose -f docker-compose.dev.yml down || true
	cd infra && docker compose -f docker-compose.prod.yml down || true

restart: stop dev-d ## Restart development environment

clean: ## Remove all containers, volumes, and images
	@echo "$(RED)Cleaning all containers, volumes, and images...$(NC)"
	@read -p "Are you sure? [y/N] " -n 1 -r; \
	echo; \
	if [[ $$REPLY =~ ^[Yy]$$ ]]; then \
		cd infra && docker compose -f docker-compose.dev.yml down -v --rmi all || true; \
		cd infra && docker compose -f docker-compose.prod.yml down -v --rmi all || true; \
		docker system prune -af; \
	fi

# ==============================================================================
# LOGS
# ==============================================================================

logs: ## Show logs from all services
	cd infra && docker compose -f docker-compose.dev.yml logs -f

logs-backend: ## Show backend logs
	cd infra && docker compose -f docker-compose.dev.yml logs -f backend

logs-frontend: ## Show frontend logs
	cd infra && docker compose -f docker-compose.dev.yml logs -f web

logs-mysql: ## Show MySQL logs
	cd infra && docker compose -f docker-compose.dev.yml logs -f mysql

logs-nginx: ## Show Nginx logs (production)
	cd infra && docker compose -f docker-compose.prod.yml logs -f nginx

# ==============================================================================
# SHELL ACCESS
# ==============================================================================

shell-backend: ## Access backend container shell
	cd infra && docker compose -f docker-compose.dev.yml exec backend /bin/bash

shell-frontend: ## Access frontend container shell
	cd infra && docker compose -f docker-compose.dev.yml exec web /bin/sh

shell-mysql: ## Access MySQL container shell
	cd infra && docker compose -f docker-compose.dev.yml exec mysql mysql -u root -proot alpes_andes_dev

shell-django: ## Access Django shell
	cd infra && docker compose -f docker-compose.dev.yml exec backend python manage.py shell

# ==============================================================================
# DATABASE
# ==============================================================================

migrate: ## Run Django migrations
	@echo "$(GREEN)Running migrations...$(NC)"
	cd infra && docker compose -f docker-compose.dev.yml exec backend python manage.py migrate

makemigrations: ## Create new migrations
	@echo "$(GREEN)Creating migrations...$(NC)"
	cd infra && docker compose -f docker-compose.dev.yml exec backend python manage.py makemigrations

db-reset: ## Reset database (WARNING: deletes all data)
	@echo "$(RED)Resetting database...$(NC)"
	@read -p "This will delete ALL data. Are you sure? [y/N] " -n 1 -r; \
	echo; \
	if [[ $$REPLY =~ ^[Yy]$$ ]]; then \
		cd infra && docker compose -f docker-compose.dev.yml down -v; \
		cd infra && docker compose -f docker-compose.dev.yml up -d mysql; \
		sleep 10; \
		cd infra && docker compose -f docker-compose.dev.yml up -d backend; \
	fi

db-backup: ## Backup database
	@echo "$(GREEN)Backing up database...$(NC)"
	mkdir -p backups
	cd infra && docker compose -f docker-compose.dev.yml exec -T mysql mysqldump -u root -proot alpes_andes_dev > backups/backup_$$(date +%Y%m%d_%H%M%S).sql
	@echo "$(GREEN)Backup created in backups/$(NC)"

db-restore: ## Restore database from backup (usage: make db-restore FILE=backup.sql)
	@if [ -z "$(FILE)" ]; then \
		echo "$(RED)Please specify FILE=backup.sql$(NC)"; \
		exit 1; \
	fi
	@echo "$(YELLOW)Restoring database from $(FILE)...$(NC)"
	cd infra && docker compose -f docker-compose.dev.yml exec -T mysql mysql -u root -proot alpes_andes_dev < $(FILE)

# ==============================================================================
# TESTING
# ==============================================================================

test: ## Run backend tests
	@echo "$(GREEN)Running tests...$(NC)"
	cd infra && docker compose -f docker-compose.dev.yml exec backend pytest

test-cov: ## Run tests with coverage
	@echo "$(GREEN)Running tests with coverage...$(NC)"
	cd infra && docker compose -f docker-compose.dev.yml exec backend pytest --cov --cov-report=html

test-frontend: ## Run frontend tests
	@echo "$(GREEN)Running frontend tests...$(NC)"
	cd infra && docker compose -f docker-compose.dev.yml exec web npm test

# ==============================================================================
# DJANGO COMMANDS
# ==============================================================================

createsuperuser: ## Create Django superuser
	cd infra && docker compose -f docker-compose.dev.yml exec backend python manage.py createsuperuser

collectstatic: ## Collect static files
	cd infra && docker compose -f docker-compose.dev.yml exec backend python manage.py collectstatic --noinput

startapp: ## Create new Django app (usage: make startapp NAME=myapp)
	@if [ -z "$(NAME)" ]; then \
		echo "$(RED)Please specify NAME=myapp$(NC)"; \
		exit 1; \
	fi
	cd infra && docker compose -f docker-compose.dev.yml exec backend python manage.py startapp $(NAME) apps/

# ==============================================================================
# CODE QUALITY
# ==============================================================================

lint: ## Run linters
	@echo "$(GREEN)Running linters...$(NC)"
	cd backend && black . --check
	cd backend && isort . --check-only
	cd backend && flake8 .

format: ## Format code
	@echo "$(GREEN)Formatting code...$(NC)"
	cd backend && black .
	cd backend && isort .

# ==============================================================================
# UTILITIES
# ==============================================================================

status: ## Show status of all containers
	@echo "$(GREEN)Container Status:$(NC)"
	cd infra && docker compose -f docker-compose.dev.yml ps

ps: status ## Alias for status

build: ## Build all images
	@echo "$(GREEN)Building images...$(NC)"
	cd infra && docker compose -f docker-compose.dev.yml build

rebuild: ## Rebuild all images from scratch
	@echo "$(GREEN)Rebuilding images from scratch...$(NC)"
	cd infra && docker compose -f docker-compose.dev.yml build --no-cache

pull: ## Pull latest images
	cd infra && docker compose -f docker-compose.dev.yml pull

prune: ## Clean up unused Docker resources
	docker system prune -f

install-backend: ## Install backend dependencies
	cd infra && docker compose -f docker-compose.dev.yml exec backend pip install -r requirements/development.txt

install-frontend: ## Install frontend dependencies
	cd infra && docker compose -f docker-compose.dev.yml exec web npm install

# ==============================================================================
# SETUP
# ==============================================================================

init: ## Initial setup for new developers
	@echo "$(GREEN)Initializing project...$(NC)"
	@if [ ! -f backend/.env ]; then cp backend/.env.example backend/.env; fi
	@if [ ! -f infra/.env ]; then cp infra/.env.example infra/.env; fi
	@echo "$(GREEN)Environment files created. Please review and update them.$(NC)"
	@echo "$(YELLOW)Run 'make dev' to start development environment$(NC)"

setup: init dev-d migrate createsuperuser ## Complete setup (init + start + migrate + superuser)
