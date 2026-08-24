SHELL := /bin/bash
.DEFAULT_GOAL := help

COMPOSE := docker compose

.PHONY: help up down logs ps migrate seed test test-api test-web lint lint-api lint-web build secrets demo clean

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-14s\033[0m %s\n", $$1, $$2}'

up: ## Start the full stack (postgres, redis, api, worker, beat, web)
	$(COMPOSE) up -d --build
	@echo "Dashboard: http://localhost:3000  API docs: http://localhost:8000/docs"

down: ## Stop the stack
	$(COMPOSE) down

logs: ## Tail all logs
	$(COMPOSE) logs -f --tail=100

ps: ## Show container status
	$(COMPOSE) ps

migrate: ## Apply database migrations
	$(COMPOSE) exec api alembic upgrade head

seed: ## Create bootstrap admin + default detection rules
	$(COMPOSE) exec api python -m app.db.init_db

test: test-api test-web ## Run all tests

test-api: ## Run backend test suite (local venv)
	cd apps/api && uv run pytest -q

test-web: ## Run frontend test suite
	cd apps/web && npm test -- --run

lint-api: ## Ruff + type-oriented checks for backend
	cd apps/api && uv run ruff check app tests

lint-web: ## ESLint for frontend
	cd apps/web && npm run lint

build: ## Build production images
	$(COMPOSE) build

secrets: ## Generate JWT_SECRET / ENCRYPTION_KEY into ./.env.secrets.txt
	python3 scripts/generate_secret.py > /dev/null 2>&1 || true
	@bash scripts/generate_secrets.sh

demo: ## Seed demo data (events/alerts/incidents) for evaluation
	$(COMPOSE) exec api python -m app.db.demo_data

clean: ## Remove local caches
	rm -rf apps/web/.next apps/api/.pytest_cache apps/api/.ruff_cache
