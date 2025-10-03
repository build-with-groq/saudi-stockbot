<h2 align="center">
  <br>
  <img src="docs/thumbnail.png" alt="Saudi StockBot" width="400">
  <br><br>
  Saudi StockBot: An AI-driven Tadawul (TASI) dashboard and chatbot, built with Go, Next.js & Groq LLMs. View real-time OHLC/volume charts, track top movers, and ask natural-language questions (“Why did XYZ spike today?”) with instant, context-aware answers.
  <br>
</h2>

<p align="center">
  <a href="#overview">Overview</a> •
  <a href="#key-features">Key Features</a> •
  <a href="#architecture--tech-stack">Architecture & Tech Stack</a> •
  <a href="#quick-start">Quick Start</a> •
  <a href="#customization">Customization</a> •
  <a href="#next-steps">Next Steps</a> •
  <a href="#license">License</a>
</p>

---

## Overview

Saudi StockBot is a full-stack application consisting of:

* **Backend Service** (Go/Gin)
  Fetches live or mock Tadawul data, powers Groq-driven chat completions, and exposes REST endpoints.
* **Frontend App** (Next.js/React)
  Renders interactive charts and dashboards, provides an AI chat UI, and lets you drill into any graph with one click.
> **Note:** Some Saudi market data is currently mocked due to limited publicly maintained feeds. We’ll update this tool as soon as a reliable data source becomes available.

## Key Features

* **Context-Aware Chat**
  Ask “What are detailed prices for ABC?” and get chart-embedded answers via Groq function calls.
* **Live & Mock Data Feeds**
  Toggle between real RapidAPI Tadawul feed and mock fallback for development.
* **OHLC & Volume Charts**
  Detailed endpoints and interactive visuals for any listed company.
* **Top Gainers & Losers**
  Track sector performance and the TASI index at a glance.
* **Drill-In Workflow**
  “Ask about this chart” button attaches current chart context to your AI query.

## Architecture & Tech Stack

```text
[User Browser]
      ⇅  HTTPS
[Next.js Frontend]             — Env ▶︎ NEXT_PUBLIC_API_BASE_URL
      ⇅  HTTP
[Go/Gin Backend Service]       — Env ▶︎ GROQ_API_KEY, RAPID_API_KEYS, MOCK_DATA
      ⇅  RapidAPI / Mock Feed
      ⇅  Groq LLM (chat completion + function calls)
      ⇅  Embedded JSON Mapping
```

**Backend**
• Go 1.20+ & Gin router
• Groq Chat Completion API
• RapidAPI Tadawul feed (+ mock)
• In-memory & JSON-embedded mapping
• Makefile for build, run, dev, test, clean

**Frontend**
• Next.js 13 (App Router) & React
• TypeScript, Tailwind CSS & shadcn/ui
• react-day-picker, vaul drawer/sheets, lucide-react icons
• Makefile for setup, dev, build, lint, test, clean

---

## Quick Start

### Prerequisites

* Go 1.20+
* Node.js 18+ & npm (or yarn/pnpm)
* Docker & Docker Compose (optional for containerized services)
* GNU Make
* **Groq API Key** ([console.groq.com/keys](https://console.groq.com/keys))
* **RapidAPI Credentials** for Tadawul data ([rapidapi.com](https://rapidapi.com))

> **Note:** Don't have these installed? The Makefile can help! Run `make bootstrap` to interactively install missing dependencies.

### 1. Clone the repo

```bash
git clone https://github.com/your-org/saudi-stockbot.git
cd saudi-stockbot
```

### 2. Quick Setup (Automated)

The easiest way to get started is using the comprehensive Makefile:

```bash
# Check system health and installed tools
make doctor

# Install all dependencies (Go, Node, Docker, etc.)
make bootstrap

# Full setup: creates .env from template, installs packages, starts Docker services
make setup

# Start both backend and frontend in development mode
make dev
```

The `make setup` command will:
- ✅ Install backend (Go) and frontend (Node.js) dependencies
- ✅ Create `backend/.env` from `backend/.env.example`
- ✅ Interactively prompt for your Groq API key
- ✅ Validate all required environment variables
- ✅ Start Docker Compose services (if configured)

### 3. Manual Setup (Alternative)

If you prefer manual control:

#### Backend

```bash
# Initialize environment file
make init-env
# Edit backend/.env → Add your API keys:
#   GROQ_API_KEY, LLM_MODEL, RAPID_API_V1_KEY, RAPID_API_V2_KEY, 
#   RAPID_API_HOST, FRONTEND_URL, MOCK_DATA

# Install dependencies
cd backend && go mod download && cd ..

# Build the backend
make build-backend

# Run in development mode (with live reload)
make dev-backend
```

#### Frontend

```bash
# Install dependencies
cd frontend && npm install && cd ..

# Run in development mode
make dev-frontend
```

### 4. Explore

Open **[http://localhost:3000](http://localhost:3000)** in your browser to view live charts, top movers, and ask AI questions about Saudi stocks.

- Backend API: `http://localhost:8080`
- Frontend Dashboard: `http://localhost:3000`

### Useful Makefile Commands

```bash
# Development
make dev              # Start both backend & frontend
make dev-backend      # Start only backend
make dev-frontend     # Start only frontend

# Environment
make init-env         # Create .env from .env.example
make prompt-groq-key  # Interactively set Groq API key
make check-env        # Validate environment variables

# Building
make build            # Build both services
make build-backend    # Build Go backend
make build-frontend   # Build Next.js frontend

# Testing
make test             # Run all tests
make test-backend     # Run backend tests
make test-frontend    # Run frontend tests

# Code Quality
make lint             # Lint all code
make format           # Format all code

# Docker Compose
make compose-up       # Start Docker services
make compose-down     # Stop Docker services
make compose-logs     # Follow service logs
make compose-restart  # Restart services

# Cleanup
make clean            # Clean build artifacts
make clean-all        # Deep clean (includes dependencies)

# Diagnostics
make doctor           # Check system health & tool versions
make help             # Show all available commands
```

## Customization

* **Mock vs Real Data**
  Toggle `MOCK_DATA=true|false` in `backend/.env`.
* **LLM Model**
  Change `LLM_MODEL` in `backend/.env` to any Groq-supported model.
* **API Endpoint**
  Point the frontend at another backend via `NEXT_PUBLIC_API_BASE_URL`.
* **UI & Charts**
  Modify or swap chart components in `frontend/components/`.
* **Add Endpoints**
  Extend `internal/stockclient/` or `cmd/server` in the backend.

## Next Steps

### For Developers
- **Create your free GroqCloud account:** Access official API docs, the playground for experimentation, and more resources via [Groq Console](https://console.groq.com)
- **Build and customize:** Fork this repo and start customizing to build out your own Chrome extension with AI capabilities
- **Explore Chrome Extension APIs:** Learn more about [Chrome Extension development](https://developer.chrome.com/docs/extensions/) to add advanced features
- **Get support:** Connect with other developers building on Groq, chat with our team, and submit feature requests on our [Groq Developer Forum](https://community.groq.com)

### For Founders and Business Leaders
- **See enterprise capabilities:** This template showcases production-ready AI that can handle realtime business workloads in browser extensions
- **Discuss your needs:** [Contact our team](https://groq.com/enterprise-access/) to explore how Groq can accelerate your AI initiatives and browser-based applications

---

## License

Licensed under the MIT License. See the [LICENSE](LICENSE) file for details.

---

*Developed by **Mshari Alaeena** at Groq • [LinkedIn](https://www.linkedin.com/in/malaeena/).*
