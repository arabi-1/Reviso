# Local Development & Contribution Guide

## 1. Prerequisites

- **Flutter:** 3.41+ (stable channel) & Dart 3.11+
- **Python:** 3.13+
- **Git:** 2.x

## 2. Environment Variables

Copy `.env.example` to `.env` in `backend/` (or repo root) when configuring local secrets in later phases. Never commit `.env` files or API keys.

## 3. Running the Flutter App

```bash
cd app
flutter pub get
flutter analyze
flutter test
flutter build web
```

## 4. Running the FastAPI Backend

```bash
cd backend
python -m venv .venv
# Windows PowerShell:
.\.venv\Scripts\Activate.ps1
# macOS/Linux:
# source .venv/bin/activate

pip install -r requirements.txt
pytest -v
uvicorn app.main:app --reload
```

Health check endpoint: `GET http://127.0.0.1:8000/api/v1/health`

## 5. Git & Commit Conventions

We follow **Conventional Commits** (`feat:`, `fix:`, `docs:`, `test:`, `ci:`, `refactor:`).

- Commit after each logically complete, validated milestone.
- Never commit secrets, `.env` files, build artifacts, or `__pycache__`.
- Never force-push to `main`.
