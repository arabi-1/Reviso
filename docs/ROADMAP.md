# Reviso — Development Roadmap

## Phase 1: Project Foundation & Repository Setup (Complete)
- Repository audit and Git workflow setup
- Product specification, architecture, and development documentation
- Flutter Android & Web application initialization with Riverpod and minimal theme
- FastAPI backend initialization with health check and pytest suite
- GitHub Actions CI/CD pipeline for automated validation

## Phase 2: UI/UX Design & Prototyping
- Design core screens in Google Stitch following the editorial, academic aesthetic
- Finalize typography, warm ivory/charcoal palette, and light/dark tokens
- Review and approve screen flows before frontend implementation
- Implement the adaptive Flutter shell, appearance settings, Today, Focus and Flashcard Review. See the [Phase 2 handoff](design/PHASE_2_HANDOFF.md).

## Phase 3: Authentication & Core Backend
- Integrate Supabase Auth (Flutter + FastAPI JWT verification)
- Design PostgreSQL schema and Row-Level Security (RLS) policies
- Implement core user profile and study workspace CRUD endpoints

## Phase 4: Core Study Features
- Study Workspace (subjects, topics, notes)
- Flashcards & Spaced Repetition (SRS)
- Focus Mode (Pomodoro timer & session logging)

## Phase 5: AI & Visualization
- Gemini API integration on FastAPI backend
- AI Study Assistant, AI-generated flashcards, and Quizzes
- Concept Visualization (mind maps, concept graphs, flowcharts)

## Phase 6: Planner, Analytics & Polish
- Study Planner (tasks, goals, reminders)
- Analytics dashboard
- End-to-end testing, performance tuning, and portfolio release
