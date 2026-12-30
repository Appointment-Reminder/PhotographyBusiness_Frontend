# 01: Catalog Add-ons tab, read-only list

**What to build:** Catalog shows two tabs, Packages (default, unchanged) and Add-ons. The Add-ons tab lists every Add-on of the Selected Business with its name, current Add-on Price and an active or inactive badge. Selecting an Add-on shows its details (name, Jotform alias, duration, quantity settings) read-only. This ticket also builds the Add-on repository, use cases and notifier behind a fake-repository test seam, which the later tickets reuse.

**Blocked by:** None (can start immediately)

**Status:** ready-for-agent

- [ ] Catalog has Packages and Add-ons tabs, with Packages selected by default
- [ ] The Add-ons tab lists Add-ons with name, current price and active/inactive badge
- [ ] An Add-on with no current price is shown without crashing (the current-price endpoint returns 400)
- [ ] Selecting an Add-on shows its details
- [ ] Loading and error states are shown
- [ ] Notifier tests over a fake repository cover the list and the missing-price case
- [ ] The navigation test covers the new Catalog sub-views and the Packages default
