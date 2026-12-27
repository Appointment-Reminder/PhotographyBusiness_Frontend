## Agent skills

### Issue tracker

Issues and specs live as local markdown files under `.scratch/<feature>/`. See `docs/agents/issue-tracker.md`.

### Triage labels

Default vocabulary: needs-triage, needs-info, ready-for-agent, ready-for-human, wontfix. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: root `GLOSSARY.md` + `docs/adr/`. See `docs/agents/domain.md`.

### Backend API

The backend is consumed through an OpenAPI snapshot. Start at `docs/api/README.md`, then read only the tag file for your feature. Regenerate with the `api-docs-sync` skill after the user updates `docs/api/openapi.json`.
