# 05: Appointments show their Add-ons (read-only)

**What to build:** The Appointment entity gains its Appointment Add-ons and Unresolved Add-ons from the existing read endpoints. The Appointments list row shows a "+N add-ons" chip. The expanded row lists each Appointment Add-on with name, quantity and total, an Add-ons header with the count, and the Add-on total on its own line (sum of totals; the package price, deposit, remaining amount and duration are never recomputed). Unresolved Add-ons show as warning chips with their raw label. The Calendar detail panel lists the Add-ons read-only. Add-on names come from the Add-on list; for users who cannot read it (not owner or admin) the row falls back to the raw label, or "Add-on #id".

**Blocked by:** 01

**Status:** ready-for-agent

- [ ] The chip appears only when an Appointment has Add-ons
- [ ] The expanded row lists Add-ons with name, quantity and total
- [ ] The Add-on total is its own line and no other amount changes
- [ ] Unresolved Add-ons show as warning chips with their raw label
- [ ] Amounts print without decimals when whole, with two otherwise
- [ ] The Calendar detail panel lists the Add-ons read-only
- [ ] Name fallback works when the Add-on list is unavailable
- [ ] Appointments with no Add-ons look unchanged
