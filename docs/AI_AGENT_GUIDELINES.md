# AI Agent Guidelines

Guidelines for AI coding assistants working on **Reviso**:

1. **Respect Phase Boundaries:** Do not implement future-phase features or polished UI screens unless explicitly instructed.
2. **Keep Secrets on the Backend:** Never place Gemini API keys, Supabase service role keys, or privileged credentials in `app/`.
3. **Feature-First Modularity:** Place new Flutter features under `app/lib/features/<feature>/` and keep `core/` and `shared/` minimal.
4. **Validate Before Committing:** Always run `dart format`, `flutter analyze`, `flutter test` (for `app/`) and `pytest` (for `backend/`) before committing.
5. **Preserve Git History:** Use Conventional Commits, stage only relevant files, and never force-push.
