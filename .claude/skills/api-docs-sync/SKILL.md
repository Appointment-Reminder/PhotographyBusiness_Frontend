---
name: api-docs-sync
description: Regenerate docs/api/*.md from the backend OpenAPI snapshot docs/api/openapi.json. Use when the user updates openapi.json or asks to sync/refresh the backend API docs.
---

# API docs sync

The backend OpenAPI JSON is copied by the user into `docs/api/openapi.json`. Run:

```
python .claude/skills/api-docs-sync/generate.py
```

This writes one `docs/api/<tag>.md` per OpenAPI tag plus an index `docs/api/README.md`, removes stale generated files, and skips endpoints matched by `docs/api/ignore.txt` (path globs or tag names, one per line). Do not hand-edit generated files; change the snapshot or `ignore.txt` and re-run.

If `openapi.json` is missing, ask the user to copy it in; don't fetch it from the backend.

## Building a feature against the API

Read `docs/api/README.md`, then only the tag file(s) for the feature. Treat that contract as the boundary: backend internals are out of scope. Follow the existing `data/domain/presentation` layout and `dioProvider` in `lib/core/network/`. Use `GLOSSARY.md` terms.
