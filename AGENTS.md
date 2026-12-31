# Reviso

Read [README.md](README.md) and [the agent guidelines](docs/AI_AGENT_GUIDELINES.md).
Check [product scope](docs/PRODUCT_SPEC.md) and [the roadmap](docs/ROADMAP.md)
before starting a feature. Keep the placeholder UI until the user supplies
approved Google Stitch designs and requests implementation.

## Architecture

Follow [the architecture guide](docs/ARCHITECTURE.md).
- Target Android first and responsive web. Keep Riverpod's ProviderScope at
  the root, features in `app/lib/features/<feature>/` and themes in `app/lib/app/theme/`.
- Keep FastAPI routes under `backend/app/api/v1/` and response models in
  `backend/app/schemas/`. Preserve `GET /api/v1/health`.
- Use Supabase Auth and PostgreSQL RLS for user data when implemented.
  Keep Gemini calls and privileged credentials exclusively on the backend.

## Validation and Git

See [local setup](docs/DEVELOPMENT.md). Before committing, run these checks
from the indicated directories.

- `app/` — `flutter pub get`, `dart format --output=none --set-exit-if-changed .`,
  `flutter analyze` and `flutter test`. Verify platform changes with
  `flutter build web` and `flutter build apk --debug`.
- `backend/` — activate the project virtual environment and run `python -m pytest -v`.

Review the staged diff. Exclude secrets, local environment files, caches and
build output. Preserve the Git author and make one Conventional Commit per
validated change. Never force-push. After pushing, verify the remote SHA
and GitHub Actions run for that commit.
