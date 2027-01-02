# Reviso

An AI-powered study companion that helps students understand, visualize, revise, and retain concepts through flashcards, quizzes, concept maps, AI explanations, focus sessions, and study planning.

## Technology Stack

- **Frontend:** Flutter & Dart (Android-first, responsive Web)
- **State Management:** Riverpod
- **Backend:** Python & FastAPI
- **Database & Auth:** PostgreSQL via Supabase, Supabase Auth
- **AI Integration:** Google Gemini API (exclusively via backend)
- **UI Design:** Google Stitch (Phase 2)
- **CI/CD:** GitHub Actions

## Current Status (Phase 3A)

- **Implemented** — Supabase email authentication, account settings, an adaptive Flutter study shell, and the Today, Focus, and Flashcard Review screens. FastAPI provides a public health check and authenticated account endpoint.
- **Planned** — Row-level security for stored study data, saved study content, persistent spaced repetition, AI features, quizzes, planner, and analytics.

## Repository Structure

```text
Reviso/
├── app/            # Flutter application (Android & Web)
├── backend/        # Python FastAPI backend
├── docs/           # Product spec, architecture, roadmap, dev & agent guides
├── .github/        # GitHub Actions CI/CD workflows
├── .env.example    # Environment variable template
├── LICENSE         # MIT License
└── README.md
```

## Documentation

- [Product Specification](docs/PRODUCT_SPEC.md)
- [System Architecture](docs/ARCHITECTURE.md)
- [Development Roadmap](docs/ROADMAP.md)
- [Local Development & Contribution Guide](docs/DEVELOPMENT.md)
- [AI Agent Guidelines](docs/AI_AGENT_GUIDELINES.md)
- [Phase 2 handoff](docs/design/PHASE_2_HANDOFF.md)
- [Authentication and Supabase setup](docs/AUTHENTICATION.md)

## Quick Start

See [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md) for local setup, running tests, and contribution conventions.

## License

This project is licensed under the MIT License — see [LICENSE](LICENSE).
