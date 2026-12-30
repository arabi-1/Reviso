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

## Current Status (Phase 1)

- **Implemented:** Repository foundation, Flutter Android/Web app skeleton with Riverpod & minimal theme, FastAPI backend skeleton with `/api/v1/health`, automated smoke tests, GitHub Actions CI, and core documentation.
- **Planned (Phases 2–6):** Google Stitch UI/UX design, Supabase Auth & RLS, Study Workspace, Flashcards (SRS), AI Study Assistant, Concept Visualization, Quizzes, Focus Mode, Study Planner, and Analytics.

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

## Quick Start

See [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md) for local setup, running tests, and contribution conventions.

## License

This project is licensed under the MIT License — see [LICENSE](LICENSE).
