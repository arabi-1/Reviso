# Reviso — System Architecture

## 1. Architectural Principles

- **Modular, Feature-First Design:** Code is organized by domain feature rather than technical layer alone, keeping features independently maintainable.
- **Separation of Concerns:** UI, application state/logic, and data access are cleanly separated.
- **Backend-Owned AI & Secrets:** All Gemini API calls, API keys, and privileged credentials live exclusively on the FastAPI backend—never in the Flutter client.
- **Authenticated REST Communication:** The Flutter app communicates with FastAPI over REST/JSON, authenticating via Supabase access tokens (JWT).
- **Database Security:** PostgreSQL via Supabase with Row-Level Security (RLS) policies ensuring users can only access their own data.
- **Pragmatic Simplicity:** No microservices or premature abstractions; structured for a single developer to build, maintain, and defend.

## 2. Repository Structure

```text
Reviso/
├── app/                      # Flutter application (Android & Web)
│   ├── lib/
│   │   ├── app/              # App-level configuration, router, theme
│   │   ├── core/             # Shared utilities, network client, constants
│   │   ├── shared/           # Reusable UI widgets and common models
│   │   └── features/         # Feature-first modules (home, etc.)
│   ├── test/                 # Flutter widget & unit tests
│   ├── android/              # Android platform configuration
│   └── web/                  # Web platform configuration
├── backend/                  # Python FastAPI backend
│   ├── app/
│   │   ├── api/              # Versioned API route handlers (v1)
│   │   ├── core/             # Config, settings, security boundaries
│   │   ├── models/           # Domain / ORM models (future)
│   │   ├── schemas/          # Pydantic request/response schemas
│   │   └── services/         # Business logic & AI/DB integrations
│   └── tests/                # Pytest automated test suite
├── docs/                     # Project documentation
├── .github/
│   └── workflows/            # GitHub Actions CI/CD pipelines
├── README.md
├── LICENSE
├── .gitignore
└── .env.example
```

## 3. Frontend Architecture (Flutter + Riverpod)

- **Entry Point:** `lib/main.dart` wraps `RevisoApp` in `ProviderScope`.
- **Theme Foundation:** `lib/app/theme/app_theme.dart` defines the approved light and dark Stitch palettes and typography.
- **Authentication:** A Riverpod session provider listens to the Supabase authentication repository. Session state selects Welcome, password recovery, or the authenticated shell.
- **Feature Modules:** Each feature under `lib/features/<feature>/` will follow a clean internal split (`presentation/`, `application/`, `data/`) as complexity grows.

## 4. Backend Architecture (FastAPI)

- **Entry Point:** `backend/app/main.py` initializes the FastAPI app, CORS middleware, and versioned API routers (`/api/v1`).
- **Configuration:** `backend/app/core/config.py` uses `pydantic-settings` to load environment variables cleanly.
- **Validation:** Pydantic schemas under `backend/app/schemas/` enforce strict request/response contracts.
- **Health Check:** `GET /api/v1/health` verifies service availability.

## 5. Planned Integration Boundaries (Future Phases)

- **Authentication:** Future Flutter API calls can send the Supabase user access token as a bearer. FastAPI already requires a verified bearer at `GET /api/v1/me` and validates it using the configured project's public JWKS. See the [authentication setup](AUTHENTICATION.md).
- **AI Operations:** Flutter sends study prompts/materials to FastAPI endpoints; FastAPI constructs prompts, calls the Gemini API, and returns structured JSON responses.
