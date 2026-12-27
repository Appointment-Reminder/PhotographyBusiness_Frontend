# 04: Add-on Price history and new prices

**What to build:** The Add-on detail panel shows the Add-on Price history, newest first, with the current price marked. A `+` adds a new Add-on Price with an effective date (date picker, default today, sent as midnight) and an amount in euros. The list's current price updates afterwards.

**Blocked by:** 02

**Status:** ready-for-agent

- [ ] History shows every version newest first, with the current one marked
- [ ] A price with a future effective date is shown but not marked current
- [ ] Adding a price refreshes the history and the list's current price
- [ ] Errors are shown
- [ ] Notifier tests cover history ordering, current marking and refresh after adding
