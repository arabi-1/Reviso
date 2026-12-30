# Reviso — Product Specification

## 1. Vision & Purpose

**Reviso** is an AI-powered study companion designed to help students understand, visualize, revise, and retain concepts through flashcards, quizzes, concept maps, AI explanations, focus sessions, and study planning.

The application aims for a calm, distraction-free, editorial, and academic user experience—combining structured active recall with AI-assisted comprehension.

## 2. Target Platforms & Technology Stack

- **Frontend:** Flutter & Dart (single codebase, Android-first, responsive web)
- **State Management:** Riverpod
- **Backend:** Python & FastAPI
- **Database & Auth:** PostgreSQL & Supabase Auth (with Row-Level Security)
- **AI Integration:** Google Gemini API (exclusively via backend)
- **UI Design:** Google Stitch (Phase 2)
- **CI/CD:** GitHub Actions

## 3. Version 1.0 Planned Scope

> **Note:** Phase 1 establishes the repository foundation only. None of the user-facing features below are implemented in Phase 1.

| # | Feature | Core Responsibilities | Boundaries |
|---|---------|----------------------|------------|
| 1 | **Study Dashboard** | Daily study overview, upcoming revisions, learning progress summary | Read-only aggregation of user study data; no heavy editing |
| 2 | **Study Workspace** | Subjects, topics, notes, and study material organization | Owns content hierarchy; delegates AI processing to AI Assistant |
| 3 | **AI Study Assistant** | Concept explanations, summarization, simplification | Stateless/session-based AI requests routed through FastAPI to Gemini |
| 4 | **Flashcards** | Manual & AI-generated cards, revision sessions, spaced repetition | Owns card decks and SRS scheduling state |
| 5 | **Concept Visualization** | Mind maps, concept graphs, flowcharts, interactive views | Consumes structured topic/concept data; renders visual graphs |
| 6 | **Quizzes** | AI-generated questions, answer evaluation, quiz history | Owns quiz attempts, scoring, and feedback |
| 7 | **Focus Mode** | Pomodoro timer, break sessions, focus history & statistics | Local timer state with backend session logging |
| 8 | **Study Planner** | Tasks, goals, reminders | Scheduling & task tracking; does not own SRS intervals |
| 9 | **Analytics** | Study activity, revision progress, learning performance | Aggregates metrics from Flashcards, Quizzes, Focus, and Planner |
| 10 | **Account & Settings** | Profile, theme (light/dark), preferences, session management | Integrates with Supabase Auth |

## 4. Design Direction

- Warm ivory and off-white surfaces with deep charcoal typography
- Restrained accent colours and accessible contrast
- Strong typographic hierarchy and generous whitespace
- Monochromatic hand-drawn illustrations
- Calm, distraction-free interfaces with subtle, purposeful animations
- Light and dark mode support with responsive layouts
