.PHONY: help all setup init-env prompt-groq-key check-env build-backend build-frontend build dev test clean \
        bootstrap deps ensure-go ensure-node ensure-npm ensure-docker ensure-compose \
        compose-up compose-down compose-logs compose-restart wait-services doctor \
        dev-backend dev-frontend test-backend test-frontend clean-backend clean-frontend \
        lint lint-backend lint-frontend format format-backend format-frontend \
        clean-all start stop restart logs status

# Environment configuration
# Note: .env.example should be committed to git, but .env should be in .gitignore
ENV_FILE     ?= backend/.env
ENV_EXAMPLE  ?= backend/.env.example

.DEFAULT_GOAL := help
SHELL := /bin/bash

# Docker Compose configuration
COMPOSE := $(shell if docker compose version >/dev/null 2>&1; then echo "docker compose"; \
              elif command -v docker-compose >/dev/null 2>&1; then echo "docker-compose"; else echo "no"; fi)
COMPOSE_PROJECT ?= saudi-stockbot
COMPOSE_SEARCH_DIRS ?= . backend
COMPOSE_FILENAMES  ?= docker-compose.yml docker-compose.yaml compose.yml compose.yaml
WAIT_TIMEOUT ?= 90

.ONESHELL:

# OS detection
IS_DARWIN  := $(shell [ "$$(uname -s)" = "Darwin" ] && echo 1 || echo 0)
IS_DEBIAN  := $(shell [ -f /etc/os-release ] && grep -qiE 'debian|ubuntu' /etc/os-release && echo 1 || echo 0)
IS_REDHAT  := $(shell [ -f /etc/os-release ] && grep -qiE 'rhel|fedora|centos' /etc/os-release && echo 1 || echo 0)

# Color output
RED    := \033[0;31m
GREEN  := \033[0;32m
YELLOW := \033[0;33m
BLUE   := \033[0;34m
NC     := \033[0m # No Color

# Helper: ensure a dependency exists, otherwise prompt to install
# Usage: $(call ensure_dep,Human Name,cmd,brew_pkg,apt_pkg,yum_pkg)
define ensure_dep
	@if ! command -v $(2) >/dev/null 2>&1; then \
		echo -e "$(YELLOW)⚠️  $(1) is not installed.$(NC)"; \
		read -p "Install $(1) now? [y/N] " ans; \
		if [[ $$ans =~ ^[Yy]$$ ]]; then \
			if [ "$(IS_DARWIN)" = "1" ]; then \
				if ! command -v brew >/dev/null 2>&1; then \
					echo "Homebrew is required to install $(1)."; \
					read -p "Install Homebrew now? [y/N] " hb; \
					if [[ $$hb =~ ^[Yy]$$ ]]; then \
						/bin/bash -c "$$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"; \
						echo "Restart your shell if brew isn't in PATH."; \
					else \
						echo -e "$(RED)Cannot install $(1) without Homebrew. Aborting.$(NC)"; exit 1; \
					fi; \
				fi; \
				echo -e "$(BLUE)→ Installing $(1) with Homebrew…$(NC)"; \
				brew install $(3); \
			elif [ "$(IS_DEBIAN)" = "1" ]; then \
				echo -e "$(BLUE)→ Installing $(1) with apt…$(NC)"; \
				sudo apt-get update && sudo apt-get install -y $(4); \
			elif [ "$(IS_REDHAT)" = "1" ]; then \
				echo -e "$(BLUE)→ Installing $(1) with yum/dnf…$(NC)"; \
				if command -v dnf >/dev/null 2>&1; then \
					sudo dnf install -y $(5); \
				else \
					sudo yum install -y $(5); \
				fi; \
			else \
				echo -e "$(RED)Unsupported OS. Please install $(1) manually.$(NC)"; exit 1; \
			fi; \
		else \
			echo -e "$(YELLOW)Skipped installing $(1).$(NC)"; exit 1; \
		fi; \
	else \
		echo -e "$(GREEN)✓ $(1) found: $$(command -v $(2))$(NC)"; \
	fi
endef

## ──────────────────────────────────────────────────────────────────────────────
## Help
## ──────────────────────────────────────────────────────────────────────────────
help: ## Show this help
	@echo -e "$(BLUE)Saudi StockBot - Development Makefile$(NC)"
	@echo -e "$(BLUE)════════════════════════════════════════$(NC)"
	@echo ""
	@echo "Usage: make [target]"
	@echo ""
	@echo "Available targets:"
	@grep -E '^[a-zA-Z0-9_-]+:.*?## ' $(MAKEFILE_LIST) \
	  | sed -e 's/:.*##/:/' -e 's/##//' \
	  | awk 'BEGIN {FS = ":"} {printf "  $(GREEN)%-20s$(NC) %s\n", $$1, $$2}'
	@echo ""
	@echo -e "$(YELLOW)Quick start:$(NC)"
	@echo "  make bootstrap    # Install all dependencies"
	@echo "  make setup        # Setup environment and dependencies"
	@echo "  make dev          # Start development servers"
	@echo ""

## ──────────────────────────────────────────────────────────────────────────────
## Setup & Dependencies
## ──────────────────────────────────────────────────────────────────────────────
bootstrap: ensure-go ensure-node ensure-npm ensure-docker ensure-compose ## Interactively install required deps
	@echo -e "$(GREEN)✓ All dependencies installed!$(NC)"

deps: bootstrap ## Alias for bootstrap

ensure-go:
	$(call ensure_dep,Go,go,go,golang-go,golang)

ensure-node:
	$(call ensure_dep,Node.js,node,node,nodejs,nodejs)

ensure-npm:
	$(call ensure_dep,npm,npm,npm,npm,npm)

ensure-docker:
	@if ! command -v docker >/dev/null 2>&1; then \
		echo -e "$(YELLOW)⚠️  Docker is not installed.$(NC)"; \
		read -p "Install Docker now? [y/N] " ans; \
		if [[ $$ans =~ ^[Yy]$$ ]]; then \
			if [ "$(IS_DARWIN)" = "1" ]; then \
				echo "On macOS, please install Docker Desktop from:"; \
				echo "  https://www.docker.com/products/docker-desktop"; \
				echo ""; \
				echo "After installation, start Docker Desktop and re-run this command."; \
				exit 1; \
			elif [ "$(IS_DEBIAN)" = "1" ]; then \
				echo -e "$(BLUE)→ Installing Docker (apt)…$(NC)"; \
				curl -fsSL https://get.docker.com | sudo sh; \
				sudo usermod -aG docker $$USER || true; \
				echo -e "$(YELLOW)You may need to log out/in for docker group changes to apply.$(NC)"; \
			elif [ "$(IS_REDHAT)" = "1" ]; then \
				echo -e "$(BLUE)→ Installing Docker (yum/dnf)…$(NC)"; \
				sudo yum install -y docker || sudo dnf install -y docker; \
				sudo systemctl start docker; \
				sudo systemctl enable docker; \
				sudo usermod -aG docker $$USER || true; \
				echo -e "$(YELLOW)You may need to log out/in for docker group changes to apply.$(NC)"; \
			else \
				echo -e "$(RED)Unsupported OS. Please install Docker manually.$(NC)"; exit 1; \
			fi; \
		else \
			echo -e "$(YELLOW)Skipped installing Docker.$(NC)"; exit 1; \
		fi; \
	else \
		echo -e "$(GREEN)✓ Docker found: $$(command -v docker)$(NC)"; \
	fi

ensure-compose:
	@if docker compose version >/dev/null 2>&1; then \
		echo -e "$(GREEN)✓ Docker Compose plugin found$(NC)"; \
	elif command -v docker-compose >/dev/null 2>&1; then \
		echo -e "$(GREEN)✓ Legacy docker-compose found$(NC)"; \
	else \
		echo -e "$(YELLOW)⚠️  Docker Compose not found.$(NC)"; \
		read -p "Install Docker Compose now? [y/N] " ans; \
		if [[ $$ans =~ ^[Yy]$$ ]]; then \
			if [ "$(IS_DARWIN)" = "1" ]; then \
				if ! command -v brew >/dev/null 2>&1; then \
					echo "Homebrew is required to install Docker Compose."; \
					read -p "Install Homebrew now? [y/N] " hb; \
					if [[ $$hb =~ ^[Yy]$$ ]]; then \
						/bin/bash -c "$$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"; \
						echo "Restart your shell if brew isn't in PATH."; \
					else \
						echo -e "$(RED)Cannot install Docker Compose without Homebrew. Aborting.$(NC)"; exit 1; \
					fi; \
				fi; \
				echo -e "$(BLUE)→ Installing Docker Compose with Homebrew…$(NC)"; \
				brew install docker-compose; \
			elif [ "$(IS_DEBIAN)" = "1" ]; then \
				echo -e "$(BLUE)→ Installing Docker Compose (apt)…$(NC)"; \
				sudo apt-get update && sudo apt-get install -y docker-compose-plugin; \
			elif [ "$(IS_REDHAT)" = "1" ]; then \
				echo -e "$(BLUE)→ Installing Docker Compose (yum/dnf)…$(NC)"; \
				sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$$(uname -s)-$$(uname -m)" -o /usr/local/bin/docker-compose; \
				sudo chmod +x /usr/local/bin/docker-compose; \
			else \
				echo -e "$(RED)Unsupported OS. Please install Docker Compose manually.$(NC)"; exit 1; \
			fi; \
		else \
			echo -e "$(YELLOW)Skipped installing Docker Compose.$(NC)"; exit 1; \
		fi; \
	fi

init-env: ## Initialize environment file from template
	@if [ ! -f "$(ENV_FILE)" ]; then \
		if [ ! -f "$(ENV_EXAMPLE)" ]; then \
			echo -e "$(RED)Template $(ENV_EXAMPLE) not found.$(NC)"; \
			exit 1; \
		fi; \
		cp "$(ENV_EXAMPLE)" "$(ENV_FILE)"; \
		echo -e "$(GREEN)✓ Created $(ENV_FILE) from template.$(NC)"; \
	else \
		echo -e "$(GREEN)✓ $(ENV_FILE) already exists$(NC)"; \
	fi
	@$(MAKE) prompt-groq-key
	@$(MAKE) check-env

prompt-groq-key: ## Interactively prompt for Groq API key
	@if [ -f "$(ENV_FILE)" ] && grep -q "GROQ_API_KEY=your_groq_api_key" "$(ENV_FILE)" 2>/dev/null; then \
		echo ""; \
		echo -e "$(BLUE)🔑 Groq API Key Setup$(NC)"; \
		echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"; \
		echo "You need a Groq API key to use the AI features."; \
		echo -e "Get yours free at: $(YELLOW)https://console.groq.com/keys$(NC)"; \
		echo ""; \
		while true; do \
			read -p "Please enter your Groq API key (or press Enter to skip): " groq_key; \
			if [ -z "$$groq_key" ]; then \
				echo -e "$(YELLOW)⚠️  Skipped. You can manually edit $(ENV_FILE) later.$(NC)"; \
				break; \
			elif [ "$$groq_key" != "your_groq_api_key" ]; then \
				if echo "$$groq_key" | grep -qE '^gsk_[a-zA-Z0-9_-]+$$'; then \
					sed -i.bak "s/GROQ_API_KEY=your_groq_api_key/GROQ_API_KEY=$$groq_key/" "$(ENV_FILE)" && rm -f "$(ENV_FILE).bak"; \
					echo -e "$(GREEN)✓ Groq API key saved successfully!$(NC)"; \
					break; \
				else \
					echo -e "$(YELLOW)⚠️  That doesn't look like a valid Groq API key (should start with 'gsk_')$(NC)"; \
					echo "   Please try again or press Enter to skip."; \
				fi; \
			else \
				echo -e "$(YELLOW)⚠️  Please enter a valid API key or press Enter to skip.$(NC)"; \
			fi; \
		done; \
		echo ""; \
	fi

check-env: ## Check if environment variables are properly set
	@set -e; \
	if [ ! -f "$(ENV_FILE)" ]; then \
		echo -e "$(RED)✗ Missing $(ENV_FILE). Run 'make init-env' first.$(NC)"; \
		exit 1; \
	fi; \
	echo -e "$(BLUE)Checking environment configuration…$(NC)"; \
	missing=0; \
	warnings=0; \
	for v in GROQ_API_KEY LLM_MODEL RAPID_API_V1_KEY RAPID_API_V2_KEY RAPID_API_HOST FRONTEND_URL; do \
		val=$$(grep -E "^$$v=" "$(ENV_FILE)" 2>/dev/null | cut -d= -f2- | sed 's/"//g' || true); \
		if [ -z "$$val" ]; then \
			echo -e "$(RED)✗ $$v is missing in $(ENV_FILE)$(NC)"; \
			missing=1; \
		elif echo "$$val" | grep -qE 'your_|CHANGEME'; then \
			echo -e "$(YELLOW)⚠️  $$v needs to be updated (currently: $$val)$(NC)"; \
			warnings=1; \
		else \
			echo -e "$(GREEN)✓ $$v is set$(NC)"; \
		fi; \
	done; \
	if [ $$missing -eq 1 ]; then \
		echo ""; \
		echo -e "$(RED)✗ Missing required environment variables. Fix the above and re-run.$(NC)"; \
		exit 1; \
	fi; \
	if [ $$warnings -eq 1 ]; then \
		echo ""; \
		echo -e "$(YELLOW)⚠️  Some environment variables need to be updated:$(NC)"; \
		echo -e "   - Groq API: $(YELLOW)https://console.groq.com/keys$(NC)"; \
		echo -e "   - RapidAPI: $(YELLOW)https://rapidapi.com$(NC)"; \
		echo ""; \
		echo -e "You can run '$(GREEN)make prompt-groq-key$(NC)' to set the Groq API key interactively."; \
	fi

setup: bootstrap init-env prompt-groq-key ## Full setup: install deps, init env, and install packages
	@echo -e "$(BLUE)→ Setting up Saudi StockBot…$(NC)"
	@echo -e "$(BLUE)→ Installing backend dependencies…$(NC)"
	@if [ -f "backend/go.mod" ]; then \
		cd backend && go mod download && go mod tidy; \
		echo -e "$(GREEN)✓ Backend dependencies installed$(NC)"; \
	else \
		echo -e "$(YELLOW)⚠️  No backend/go.mod found$(NC)"; \
	fi
	@echo -e "$(BLUE)→ Installing frontend dependencies…$(NC)"
	@if [ -f "frontend/package.json" ]; then \
		cd frontend && npm ci || npm install; \
		echo -e "$(GREEN)✓ Frontend dependencies installed$(NC)"; \
	else \
		echo -e "$(YELLOW)⚠️  No frontend/package.json found$(NC)"; \
	fi
	@if [ -n "$$(find . -name 'docker-compose*.y*ml' -o -name 'compose*.y*ml' | head -1)" ]; then \
		$(MAKE) compose-up; \
	fi
	@echo ""
	@echo -e "$(GREEN)✓ Setup complete!$(NC)"
	@echo -e "$(BLUE)Next steps:$(NC)"
	@echo -e "  1. Update API keys in $(ENV_FILE) if not done yet"
	@echo -e "  2. Run '$(GREEN)make check-env$(NC)' to verify configuration"
	@echo -e "  3. Run '$(GREEN)make dev$(NC)' to start development servers"
	@echo ""

## ──────────────────────────────────────────────────────────────────────────────
## Docker Compose Management
## ──────────────────────────────────────────────────────────────────────────────
compose-up: ## Start Docker Compose services
	@if [ "$(COMPOSE)" = "no" ]; then \
		echo -e "$(RED)Docker Compose not found. Install it first with 'make ensure-compose'.$(NC)"; \
		exit 1; \
	fi
	@found=""; found_dir=""; \
	for d in $(COMPOSE_SEARCH_DIRS); do \
		for f in $(COMPOSE_FILENAMES); do \
			if [ -f "$$d/$$f" ]; then \
				found="$$d/$$f"; found_dir="$$d"; \
				break; \
			fi; \
		done; \
		[ -n "$$found" ] && break; \
	done; \
	if [ -z "$$found" ]; then \
		echo -e "$(YELLOW)ℹ️  No docker-compose file found. Skipping...$(NC)"; \
	else \
		file=$$(basename "$$found"); \
		echo -e "$(BLUE)→ Starting services with $(COMPOSE) in $$found_dir…$(NC)"; \
		( cd "$$found_dir" && $(COMPOSE) -p $(COMPOSE_PROJECT) -f "$$file" up -d ); \
		echo -e "$(GREEN)✓ Services started$(NC)"; \
	fi

compose-down: ## Stop and remove Docker Compose services
	@if [ "$(COMPOSE)" = "no" ]; then \
		echo -e "$(RED)Docker Compose not found.$(NC)"; \
		exit 1; \
	fi
	@found=""; found_dir=""; \
	for d in $(COMPOSE_SEARCH_DIRS); do \
		for f in $(COMPOSE_FILENAMES); do \
			if [ -f "$$d/$$f" ]; then \
				found="$$d/$$f"; found_dir="$$d"; \
				break; \
			fi; \
		done; \
		[ -n "$$found" ] && break; \
	done; \
	if [ -n "$$found" ]; then \
		file=$$(basename "$$found"); \
		echo -e "$(BLUE)→ Stopping services…$(NC)"; \
		( cd "$$found_dir" && $(COMPOSE) -p $(COMPOSE_PROJECT) -f "$$file" down ); \
		echo -e "$(GREEN)✓ Services stopped$(NC)"; \
	fi

compose-logs: ## Follow Docker Compose logs
	@if [ "$(COMPOSE)" = "no" ]; then \
		echo -e "$(RED)Docker Compose not found.$(NC)"; \
		exit 1; \
	fi
	@found=""; found_dir=""; \
	for d in $(COMPOSE_SEARCH_DIRS); do \
		for f in $(COMPOSE_FILENAMES); do \
			if [ -f "$$d/$$f" ]; then \
				found="$$d/$$f"; found_dir="$$d"; \
				break; \
			fi; \
		done; \
		[ -n "$$found" ] && break; \
	done; \
	if [ -n "$$found" ]; then \
		file=$$(basename "$$found"); \
		( cd "$$found_dir" && $(COMPOSE) -p $(COMPOSE_PROJECT) -f "$$file" logs -f ); \
	fi

compose-restart: ## Restart Docker Compose services
	@$(MAKE) compose-down
	@$(MAKE) compose-up

wait-services: ## Wait for services to be ready
	@echo -e "$(BLUE)→ Waiting for services to be ready…$(NC)"
	@timeout=$(WAIT_TIMEOUT); \
	while [ $$timeout -gt 0 ]; do \
		if [ -f "$(ENV_FILE)" ]; then \
			db_port=$$(grep -E "^DB_PORT=" "$(ENV_FILE)" 2>/dev/null | cut -d= -f2- || echo "5432"); \
			redis_port=$$(grep -E "^REDIS_PORT=" "$(ENV_FILE)" 2>/dev/null | cut -d= -f2- || echo "6379"); \
			if nc -z localhost $$db_port 2>/dev/null; then \
				echo -e "$(GREEN)✓ Database is ready$(NC)"; \
				break; \
			fi; \
		fi; \
		echo "Waiting... ($$timeout seconds remaining)"; \
		sleep 1; \
		timeout=$$((timeout - 1)); \
	done; \
	if [ $$timeout -eq 0 ]; then \
		echo -e "$(YELLOW)⚠️  Services may not be ready yet$(NC)"; \
	fi

## ──────────────────────────────────────────────────────────────────────────────
## Build
## ──────────────────────────────────────────────────────────────────────────────
build-backend: ## Build the Go backend binary
	@echo -e "$(BLUE)→ Building backend…$(NC)"
	@if [ -f "backend/Makefile" ]; then \
		cd backend && make build; \
	elif [ -f "backend/go.mod" ]; then \
		cd backend && go build -o bin/stockbot ./cmd/...; \
		echo -e "$(GREEN)✓ Backend built: backend/bin/stockbot$(NC)"; \
	else \
		echo -e "$(YELLOW)⚠️  No backend found to build$(NC)"; \
	fi

build-frontend: ## Build the Next.js frontend
	@echo -e "$(BLUE)→ Building frontend…$(NC)"
	@if [ -f "frontend/Makefile" ]; then \
		cd frontend && make build; \
	elif [ -f "frontend/package.json" ]; then \
		cd frontend && npm run build; \
		echo -e "$(GREEN)✓ Frontend built$(NC)"; \
	else \
		echo -e "$(YELLOW)⚠️  No frontend found to build$(NC)"; \
	fi

build: build-backend build-frontend ## Build both services

## ──────────────────────────────────────────────────────────────────────────────
## Development
## ──────────────────────────────────────────────────────────────────────────────
dev-backend: ## Run backend in development mode
	@echo -e "$(BLUE)→ Starting backend in development mode…$(NC)"
	@if [ -f "backend/Makefile" ]; then \
		cd backend && make dev; \
	elif [ -f "backend/go.mod" ]; then \
		cd backend && go run ./cmd/main.go; \
	else \
		echo -e "$(RED)✗ No backend found$(NC)"; \
		exit 1; \
	fi

dev-frontend: ## Run frontend in development mode
	@echo -e "$(BLUE)→ Starting frontend in development mode…$(NC)"
	@if [ -f "frontend/Makefile" ]; then \
		cd frontend && make dev; \
	elif [ -f "frontend/package.json" ]; then \
		cd frontend && npm run dev; \
	else \
		echo -e "$(RED)✗ No frontend found$(NC)"; \
		exit 1; \
	fi

dev: ## Start both backend and frontend in development mode
	@echo -e "$(BLUE)→ Starting Saudi StockBot in development mode…$(NC)"
	@echo -e "$(YELLOW)Backend will run on: http://localhost:8080$(NC)"
	@echo -e "$(YELLOW)Frontend will run on: http://localhost:3000$(NC)"
	@echo ""
	@$(MAKE) dev-backend &
	@$(MAKE) dev-frontend &
	@wait

## ──────────────────────────────────────────────────────────────────────────────
## Testing
## ──────────────────────────────────────────────────────────────────────────────
test-backend: ## Run backend tests
	@echo -e "$(BLUE)→ Testing backend…$(NC)"
	@if [ -f "backend/Makefile" ]; then \
		cd backend && make test; \
	elif [ -f "backend/go.mod" ]; then \
		cd backend && go test -v ./...; \
	else \
		echo -e "$(YELLOW)⚠️  No backend tests found$(NC)"; \
	fi

test-frontend: ## Run frontend tests
	@echo -e "$(BLUE)→ Testing frontend…$(NC)"
	@if [ -f "frontend/Makefile" ]; then \
		cd frontend && make test; \
	elif [ -f "frontend/package.json" ]; then \
		cd frontend && npm test; \
	else \
		echo -e "$(YELLOW)⚠️  No frontend tests found$(NC)"; \
	fi

test: test-backend test-frontend ## Run all tests

## ──────────────────────────────────────────────────────────────────────────────
## Code Quality
## ──────────────────────────────────────────────────────────────────────────────
lint-backend: ## Lint backend code
	@echo -e "$(BLUE)→ Linting backend…$(NC)"
	@if command -v golangci-lint >/dev/null 2>&1; then \
		cd backend && golangci-lint run; \
	elif [ -f "backend/go.mod" ]; then \
		cd backend && go vet ./...; \
	else \
		echo -e "$(YELLOW)⚠️  No backend to lint$(NC)"; \
	fi

lint-frontend: ## Lint frontend code
	@echo -e "$(BLUE)→ Linting frontend…$(NC)"
	@if [ -f "frontend/package.json" ]; then \
		cd frontend && npm run lint 2>/dev/null || npx next lint; \
	else \
		echo -e "$(YELLOW)⚠️  No frontend to lint$(NC)"; \
	fi

lint: lint-backend lint-frontend ## Lint all code

format-backend: ## Format backend code
	@echo -e "$(BLUE)→ Formatting backend…$(NC)"
	@if [ -f "backend/go.mod" ]; then \
		cd backend && go fmt ./...; \
		echo -e "$(GREEN)✓ Backend formatted$(NC)"; \
	fi

format-frontend: ## Format frontend code
	@echo -e "$(BLUE)→ Formatting frontend…$(NC)"
	@if [ -f "frontend/package.json" ]; then \
		cd frontend && npx prettier --write "**/*.{js,jsx,ts,tsx,json,css,md}" 2>/dev/null || true; \
		echo -e "$(GREEN)✓ Frontend formatted$(NC)"; \
	fi

format: format-backend format-frontend ## Format all code

## ──────────────────────────────────────────────────────────────────────────────
## Cleanup
## ──────────────────────────────────────────────────────────────────────────────
clean-backend: ## Clean backend build artifacts
	@echo -e "$(BLUE)→ Cleaning backend…$(NC)"
	@if [ -f "backend/Makefile" ]; then \
		cd backend && make clean; \
	else \
		rm -rf backend/bin backend/tmp backend/*.exe backend/*.test; \
	fi
	@echo -e "$(GREEN)✓ Backend cleaned$(NC)"

clean-frontend: ## Clean frontend build artifacts
	@echo -e "$(BLUE)→ Cleaning frontend…$(NC)"
	@if [ -f "frontend/Makefile" ]; then \
		cd frontend && make clean; \
	else \
		rm -rf frontend/.next frontend/out frontend/node_modules/.cache; \
	fi
	@echo -e "$(GREEN)✓ Frontend cleaned$(NC)"

clean: clean-backend clean-frontend ## Clean all build artifacts
	@echo -e "$(GREEN)✓ All artifacts cleaned$(NC)"

clean-all: clean ## Deep clean including dependencies
	@echo -e "$(BLUE)→ Deep cleaning…$(NC)"
	@rm -rf backend/vendor frontend/node_modules
	@echo -e "$(GREEN)✓ Deep clean complete$(NC)"

## ──────────────────────────────────────────────────────────────────────────────
## Diagnostics
## ──────────────────────────────────────────────────────────────────────────────
doctor: ## Check system health and tool versions
	@echo -e "$(BLUE)Saudi StockBot - System Diagnostics$(NC)"
	@echo -e "$(BLUE)════════════════════════════════════════$(NC)"
	@echo ""
	@echo -e "$(YELLOW)System Information:$(NC)"
	@echo "  OS:      $$(uname -s) $$(uname -r)"
	@echo "  Arch:    $$(uname -m)"
	@echo "  Shell:   $$SHELL"
	@echo ""
	@echo -e "$(YELLOW)Development Tools:$(NC)"
	@echo "  Go:      $$(go version 2>/dev/null | cut -d' ' -f3 || echo 'not installed')"
	@echo "  Node:    $$(node -v 2>/dev/null || echo 'not installed')"
	@echo "  npm:     $$(npm -v 2>/dev/null || echo 'not installed')"
	@echo "  Docker:  $$(docker --version 2>/dev/null | cut -d' ' -f3 | tr -d ',' || echo 'not installed')"
	@echo "  Compose: $$(docker compose version 2>/dev/null | cut -d' ' -f4 || docker-compose -v 2>/dev/null | cut -d' ' -f3 | tr -d ',' || echo 'not installed')"
	@echo ""
	@echo -e "$(YELLOW)Project Status:$(NC)"
	@if [ -f "backend/go.mod" ]; then \
		echo -e "  Backend:  $(GREEN)✓ Found$(NC)"; \
	else \
		echo -e "  Backend:  $(YELLOW)⚠️  Not found$(NC)"; \
	fi
	@if [ -f "frontend/package.json" ]; then \
		echo -e "  Frontend: $(GREEN)✓ Found$(NC)"; \
	else \
		echo -e "  Frontend: $(YELLOW)⚠️  Not found$(NC)"; \
	fi
	@if [ -f "$(ENV_FILE)" ]; then \
		echo -e "  Env File: $(GREEN)✓ Found$(NC)"; \
	else \
		echo -e "  Env File: $(YELLOW)⚠️  Not found (run 'make init-env')$(NC)"; \
	fi
	@echo ""
	@echo -e "$(YELLOW)Docker Status:$(NC)"
	@if docker info >/dev/null 2>&1; then \
		echo -e "  Docker:   $(GREEN)✓ Running$(NC)"; \
		containers=$$(docker ps -q | wc -l | tr -d ' '); \
		echo "  Containers: $$containers running"; \
	else \
		echo -e "  Docker:   $(RED)✗ Not running or not accessible$(NC)"; \
	fi
	@echo ""
	@echo -e "$(GREEN)Run 'make help' for available commands$(NC)"

## ──────────────────────────────────────────────────────────────────────────────
## Shortcuts & Aliases
## ──────────────────────────────────────────────────────────────────────────────
all: setup build test ## Run full setup, build, and test
start: dev ## Alias for 'make dev'
stop: compose-down ## Stop all services
restart: compose-restart dev ## Restart everything
logs: compose-logs ## Show logs (alias)
status: doctor ## Show system status (alias)

.PHONY: all start stop restart logs status