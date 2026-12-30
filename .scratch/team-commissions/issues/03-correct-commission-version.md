# 03: Correct a commission version

**What to build:** the owner or admin edits any version in the history, changing its amount and percentage flag. The start date cannot be changed.

**Blocked by:** 01.

**Status:** ready-for-agent

- [ ] Each version has an edit action, with the form pre-filled from it
- [ ] Amount and percentage flag are saved in place; the start date is shown but not editable
- [ ] The Package column updates when the corrected version is the current one
- [ ] A backend error is shown and the previous values are kept
- [ ] Tests cover a successful and a failed correction
