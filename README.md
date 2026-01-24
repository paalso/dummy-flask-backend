# dummy-flask-backend

A Flask web application managed with UV.

## Setup

```bash
# Install dependencies
uv sync

# Run the application
uv run python run.py
```

## Development

```bash
# Install dev dependencies
uv sync --dev

# Run tests
uv run pytest

# Format code
uv run black .

# Lint code
uv run flake8 .
```

## Environment Variables

Copy `.env.example` to `.env` and configure:

```bash
cp .env.example .env
```
