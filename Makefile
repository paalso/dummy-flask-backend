# Makefile for Flask project with UV
# Usage: make [command]

.PHONY: help install install-dev run test lint format clean dev init

# Colors for output
GREEN  := \033[0;32m
YELLOW := \033[0;33m
NC     := \033[0m # No Color

# Show help by default
.DEFAULT_GOAL := help

## help: Show this help message
help:
	@echo "$(GREEN)Available commands:$(NC)"
	@echo ""
	@sed -n 's/^##//p' ${MAKEFILE_LIST} | column -t -s ':' | sed -e 's/^/ /'
	@echo ""

## init: Initialize project (first run)
init:
	@echo "$(GREEN)Initializing project...$(NC)"
	@if [ ! -f .env ]; then \
		cp .env.example .env; \
		echo "$(YELLOW)Created .env file from .env.example$(NC)"; \
		echo "$(YELLOW)Don't forget to configure environment variables!$(NC)"; \
	fi
	@$(MAKE) install-dev
	@echo "$(GREEN)Project is ready to use!$(NC)"

## install: Install main dependencies
install:
	@echo "$(GREEN)Installing dependencies...$(NC)"
	uv sync

## install-dev: Install all dependencies (including dev)
install-dev:
	@echo "$(GREEN)Installing all dependencies...$(NC)"
	uv sync --dev

## run: Run application in development mode
run:
	@echo "$(GREEN)Starting application...$(NC)"
	uv run python run.py

## dev: Run application with auto-reload
dev:
	@echo "$(GREEN)Starting in development mode...$(NC)"
	uv run flask --app run.py run --debug

## test: Run tests
test:
	@echo "$(GREEN)Running tests...$(NC)"
	uv run pytest -v

## test-cov: Run tests with coverage
test-cov:
	@echo "$(GREEN)Running tests with coverage...$(NC)"
	uv run pytest --cov=app --cov-report=html --cov-report=term

code-lint:  ## Lint Python code with Ruff
	@echo "$(GREEN)Lint Python code with ruff...$(NC)"
	uv run ruff check

code-lint-fix:  ## Auto-fix Python code issues
	@echo "$(GREEN)Auto-fixing Python code issues...$(NC)"
	uv run ruff check --fix

format:  ## Format Python code with Ruff
	@echo "$(GREEN)Formatting Python code...$(NC)"
	uv run ruff format

qa:  ## Run all quality checks (lint + tests)
	@echo "$(GREEN)Running quality checks...$(NC)"
	$(MAKE) lint
	$(MAKE) test

fix:  ## Fix and format everything
	@echo "$(GREEN)Fixing and formatting code...$(NC)"
	$(MAKE) lint-fix
	$(MAKE) format

## check: Full check (format-check + lint + test)
check: format-check lint test
	@echo "$(GREEN)All checks passed!$(NC)"

## clean: Remove temporary files and cache
clean:
	@echo "$(GREEN)Cleaning project...$(NC)"
	find . -type d -name "__pycache__" -exec rm -rf {} + 2>/dev/null || true
	find . -type f -name "*.pyc" -delete
	find . -type f -name "*.pyo" -delete
	find . -type d -name "*.egg-info" -exec rm -rf {} + 2>/dev/null || true
	rm -rf .pytest_cache
	rm -rf htmlcov
	rm -rf .coverage
	rm -rf dist
	rm -rf build
	@echo "$(GREEN)Cleaning completed!$(NC)"

## shell: Open Python shell with app context
shell:
	@echo "$(GREEN)Starting Flask shell...$(NC)"
	uv run flask --app run.py shell

## routes: Show all application routes
routes:
	@echo "$(GREEN)Application routes:$(NC)"
	uv run flask --app run.py routes

## add: Add new dependency (usage: make add PKG=package-name)
add:
	@if [ -z "$(PKG)" ]; then \
		echo "$(YELLOW)Usage: make add PKG=package-name$(NC)"; \
	else \
		echo "$(GREEN)Adding package $(PKG)...$(NC)"; \
		uv add $(PKG); \
	fi

## add-dev: Add dev dependency (usage: make add-dev PKG=package-name)
add-dev:
	@if [ -z "$(PKG)" ]; then \
		echo "$(YELLOW)Usage: make add-dev PKG=package-name$(NC)"; \
	else \
		echo "$(GREEN)Adding dev package $(PKG)...$(NC)"; \
		uv add --dev $(PKG); \
	fi

## update: Update all dependencies
update:
	@echo "$(GREEN)Updating dependencies...$(NC)"
	uv sync --upgrade

## freeze: Show installed packages
freeze:
	@echo "$(GREEN)Installed packages:$(NC)"
	uv pip list

## docker-build: Build Docker image
docker-build:
	@echo "$(GREEN)Building Docker image...$(NC)"
	docker build -t flask-app .

## docker-run: Run application in Docker
docker-run:
	@echo "$(GREEN)Starting Docker container...$(NC)"
	docker run -p 5000:5000 --env-file .env flask-app

## migrate: Create new migration (requires Flask-Migrate)
migrate:
	@echo "$(GREEN)Creating migration...$(NC)"
	uv run flask --app run.py db migrate -m "$(MSG)"

## upgrade: Apply migrations (requires Flask-Migrate)
upgrade:
	@echo "$(GREEN)Applying migrations...$(NC)"
	uv run flask --app run.py db upgrade

## downgrade: Rollback last migration (requires Flask-Migrate)
downgrade:
	@echo "$(GREEN)Rolling back migration...$(NC)"
	uv run flask --app run.py db downgrade

## serve: Run production server (requires gunicorn)
serve:
	@echo "$(GREEN)Starting production server...$(NC)"
	uv run gunicorn -w 4 -b 0.0.0.0:5000 "app:create_app()"

## logs: Show application logs (if exists)
logs:
	@if [ -f app.log ]; then \
		tail -f app.log; \
	else \
		echo "$(YELLOW)Log file not found$(NC)"; \
	fi

## env: Show environment variables
env:
	@echo "$(GREEN)Environment variables:$(NC)"
	@cat .env 2>/dev/null || echo "$(YELLOW).env file not found$(NC)"

## info: Show project information
info:
	@echo "$(GREEN)Project information:$(NC)"
	@echo "Python version:"
	@uv run python --version
	@echo ""
	@echo "Flask version:"
	@uv run python -c "import flask; print(flask.__version__)" 2>/dev/null || echo "Flask not installed"
	@echo ""
	@echo "UV version:"
	@uv --version
