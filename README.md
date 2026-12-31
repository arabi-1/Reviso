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

## Current Status (Phase 2)

- **Implemented** — Adaptive Flutter navigation, Stitch-based themes, a sample Today dashboard, a local Focus timer, and sample Flashcard Review on Android and web. FastAPI provides `/api/v1/health`.
- **Planned** — Supabase Auth and RLS, saved study content, persistent spaced repetition, AI features, quizzes, planner, and analytics.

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

## Quick Start

See [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md) for local setup, running tests, and contribution conventions.

## License

This project is licensed under the MIT License — see [LICENSE](LICENSE).
