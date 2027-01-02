# Local Development & Contribution Guide

## 1. Prerequisites

- **Flutter:** 3.41+ (stable channel) & Dart 3.11+
- **Python:** 3.13+
- **Git:** 2.x

## 2. Environment Variables

Copy `app/config/local.example.json` to `app/config/local.json` and enter the
Supabase project URL and publishable key. Flutter embeds these public values
at build time. Keep privileged credentials out of this file.

Copy the root `.env.example` to `backend/.env` and set the same
`SUPABASE_URL`. Git ignores both local files.

## 3. Running the Flutter App

```bash
cd app
flutter pub get
flutter analyze
flutter test
flutter build web
```

Pass the local configuration when running Flutter against Supabase.

```bash
flutter run -d chrome --web-port=8080 --dart-define-from-file=config/local.json
```

See [Authentication and Supabase setup](AUTHENTICATION.md) for redirect URLs and Google OAuth.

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
