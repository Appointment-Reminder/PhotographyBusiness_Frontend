# 09: Team: set an Add-on Commission

**What to build:** On the Add-ons side of a Member's panel, the value and the `%` or `EUR` type can be edited per Add-on, with the same control as Package commissions. Saving posts a new Add-on Commission version effective now, so earlier Appointments keep their frozen commission. Failures are shown and the previous value is kept.

**Blocked by:** 08

**Status:** ready-for-agent

- [ ] Editing the value or type and saving creates a new version effective now
- [ ] The displayed commission updates after saving
- [ ] A failure shows an error and keeps the previous value
- [ ] Non-numeric input is rejected and negative values are not accepted
- [ ] Notifier tests cover save, refresh and failure
