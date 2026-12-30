# 07: Resolve Unresolved Add-ons

**What to build:** Each Unresolved Add-on warning chip gets a Resolve action. It opens the same Add-on picker as the editor (one Add-on plus a quantity). Confirming resolves the Unresolved Add-on against the chosen Add-on, and the Appointment state is replaced by the response, so the chip becomes an Appointment Add-on.

**Blocked by:** 06

**Status:** ready-for-agent

- [ ] Resolve is shown only to users and statuses allowed to edit Add-ons
- [ ] The picker reuses the editor's Add-on choices and quantity rules
- [ ] After resolving, the chip disappears and the Add-on appears in the Appointment's Add-ons, with totals updated
- [ ] Errors are shown and the chip stays
- [ ] Notifier tests cover a successful resolve and a failure
