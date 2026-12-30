# 05: Manage Add-on commissions the same way

**What to build:** the Add-ons side of the switch uses the same three columns: history of the selected Add-on for the selected Member, create with a start date chosen from the Add-on Prices or a custom date, correct, and delete. The old Add-on commissions card is removed.

**Blocked by:** 02, 03, 04. Built against the request in `docs/api/backend-request-commissions.md`; history and delete can only be checked against the real backend once 00 is done.

**Status:** ready-for-agent

- [ ] The Add-on column shows each commission in effect today, read-only; a Member with none earns a flat 0
- [ ] History, Current / Upcoming, create, correct and delete behave as for Packages (01 to 04)
- [ ] The start date dropdown lists the Add-on's prices
- [ ] A failing history call shows an error without breaking the Add-on column or the Package side
- [ ] The old card and its inline editing are removed
- [ ] Tests cover the Add-on history, create, correct and delete
