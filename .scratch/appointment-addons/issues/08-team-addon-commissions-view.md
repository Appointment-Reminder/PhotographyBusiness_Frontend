# 08: Team: Add-on Commissions (view)

**What to build:** The selected Business Member's panel in Team gets a Packages | Add-ons segmented control in its header. It defaults to Packages. Its choice is held at Team-view level, so it survives selecting another Member. The Add-ons side lists every active Add-on with the Member's current Add-on Commission (value and `%` or `EUR`), showing a flat 0 when the Member has none. Until the backend ships the member-level list, the current commission is read per Add-on, isolated behind the repository so one call can replace it.

**Blocked by:** 01

**Status:** ready-for-agent

- [ ] The control defaults to Packages and the Packages side is unchanged
- [ ] The choice persists when another Member is selected
- [ ] The Add-ons side lists every active Add-on, none inactive
- [ ] A missing commission is shown as a flat 0
- [ ] Loading and error states are shown
- [ ] Notifier tests cover loading with the 0-flat default and failure
