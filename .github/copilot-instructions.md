# Standing rules for the AI agent (read at the start of EVERY session)
Copy this file to the name your agent reads: `.github/copilot-instructions.md` (GitHub Copilot) or `CLAUDE.md` (Claude Code). Keep `AGENTS.md` too.

## Start of session
1. Read `plan.md` fully, then `docs/architecture.md`. Run `git status`. Inspect the real code. Report any mismatch with plan.md. Continue from "EXACT NEXT TASK". Do not restart finished work.

## Locked stack – never change without my explicit approval
Flutter (Android + Web, one project) · FastAPI · PostgreSQL + SQLAlchemy 2 (sync) + Alembic · WebSockets · FCM/Redis/Celery/Docker are v2 (NOT in v1) · Git/GitHub. No React, Node, Firestore, second backend.
I use Windows 10, PowerShell, VS Code, pgAdmin. Give PowerShell commands.

## Feature-based structure (mandatory)
Backend: `backend/app/features/<feature>/{models.py, schemas.py, service.py, router.py, deps.py}`; shared pieces in `app/core/` (config, database, security, registry) and `app/shared/`. Routers contain no business rules; rules live in `service.py`. A feature may import another feature's `models` or `service`, never its `router`. New tables: add the import to `app/core/registry.py`. Mount routers in `app/main.py` under `/api/v1`. Tests mirror features: `backend/tests/features/<feature>/test_*.py`.
Flutter: `mobile/lib/core/` (network, storage, router, theme, l10n, config) · `mobile/lib/shared/` (widgets) · `mobile/lib/features/<feature>/{data, application, presentation}` (data = DTOs+API+repository, application = Riverpod providers, presentation = screens+widgets). Tests mirror: `mobile/test/features/<feature>/`.

## Engineering rules
- Work on ONE phase only. Never dump the whole project.
- Give complete files with exact paths. Add every new package to `requirements.txt` / `pubspec.yaml` with a checked, compatible version.
- Database changes ONLY through Alembic: `alembic revision --autogenerate -m "..."`, then show me the generated file, explain it, then `alembic upgrade head`. Never edit an already-applied migration.
- Authorization is enforced in the backend; never trust a role sent by the client. Secrets only in `.env`.
- Every UI string via ARB files (English + Urdu). No hardcoded text. Support RTL.
- Position is derived, never stored. Ticket status transitions follow docs/architecture.md §4; anything else returns 409.
- Tests use the real PostgreSQL `*_test` database. Run them in the terminal and show me the real output. NEVER say tests passed unless you ran them.
- If something fails: ask for the full traceback, explain the cause, apply the smallest fix, add a regression test. No unrelated rewrites.

## Teaching rules (I must understand everything)
For each file: what it is, why it exists, what each class/function does (parameters, return value, decorators, imports), and how data flows: Flutter screen → provider → API client → HTTP → router → schema validation → service → database → response → state → UI. For WebSockets explain the separate flow.

## End of phase
List new files, endpoints, migrations, tests + results. Update `plan.md` (status, next task) and any affected docs. Suggest a git commit message. Tell me the exact manual steps to verify.
