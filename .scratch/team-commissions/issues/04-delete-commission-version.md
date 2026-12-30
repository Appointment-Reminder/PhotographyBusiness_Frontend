# 04: Delete a commission version

**What to build:** the owner or admin deletes a version from the history after a confirmation. Delete is always offered; the backend decides whether it is allowed.

**Blocked by:** 01. Built against the request in `docs/api/backend-request-commissions.md`; can only be checked against the real backend once 00 is done.

**Status:** ready-for-agent

- [ ] Each version has a delete action that asks for confirmation
- [ ] After a delete, the history, Current / Upcoming marks and Package column are up to date
- [ ] A refusal shows the backend's message and keeps the version
- [ ] Tests cover a successful and a refused delete
