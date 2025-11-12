# Backend Makefile
# Django-specific commands

.PHONY: help shell migrate test lint format

help: ## Show help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

# Django Management
shell: ## Django shell
	python manage.py shell

dbshell: ## Database shell
	python manage.py dbshell

migrate: ## Run migrations
	python manage.py migrate

makemigrations: ## Create migrations
	python manage.py makemigrations

showmigrations: ## Show migrations
	python manage.py showmigrations

createsuperuser: ## Create superuser
	python manage.py createsuperuser

collectstatic: ## Collect static files
	python manage.py collectstatic --noinput

# Testing
test: ## Run tests
	pytest

test-v: ## Run tests verbose
	pytest -v

test-cov: ## Run tests with coverage
	pytest --cov=apps --cov=common --cov=core --cov-report=html --cov-report=term

test-cov-report: test-cov ## Generate and open coverage report
	@echo "Opening coverage report..."
	xdg-open htmlcov/index.html || open htmlcov/index.html

# Code Quality
lint: ## Run all linters
	flake8 .
	black . --check
	isort . --check-only

format: ## Format code
	black .
	isort .

check: lint test ## Run linters and tests

# Development
runserver: ## Run development server
	python manage.py runserver 0.0.0.0:8000

runserver-plus: ## Run development server with Werkzeug debugger
	python manage.py runserver_plus 0.0.0.0:8000

# App Management
startapp: ## Create new app (usage: make startapp NAME=myapp)
	@if [ -z "$(NAME)" ]; then \
		echo "Usage: make startapp NAME=myapp"; \
		exit 1; \
	fi
	python manage.py startapp $(NAME) apps/

# Database
flush: ## Flush database
	python manage.py flush --noinput

# Dependencies
install: ## Install dependencies
	pip install -r requirements/development.txt

install-prod: ## Install production dependencies
	pip install -r requirements/production.txt

freeze: ## Freeze dependencies
	pip freeze > requirements/freeze.txt

# Utilities
clean: ## Clean pyc files and cache
	find . -type f -name '*.pyc' -delete
	find . -type d -name '__pycache__' -delete
	find . -type d -name '*.egg-info' -exec rm -rf {} + || true
	find . -type f -name '.coverage' -delete
	rm -rf htmlcov/
	rm -rf .pytest_cache/

show-urls: ## Show all URLs
	python manage.py show_urls

graph-models: ## Generate model graphs (requires django-extensions and pygraphviz)
	python manage.py graph_models -a -g -o models.png
