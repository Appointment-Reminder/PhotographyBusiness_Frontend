# 06: Edit an Appointment's Add-ons

**What to build:** In the Appointments list's expanded row, owner and admin can open an editor on an Appointment that is not completed, canceled or refunded. It is a checkbox grid of active Add-ons showing price (and duration when it has one), with a quantity stepper only for Add-ons that have a quantity. Changes are a draft (Add-on to quantity, zero meaning not selected) until Save; Cancel discards. Save diffs the draft against the current Appointment Add-ons and applies only what changed: adds, then quantity changes, then removes, behind one repository-level "set Add-ons" operation so the backend's atomic replace can replace it later. Each response replaces the Appointment's state. On the first failure it stops, shows the error and refetches the Appointment. An Add-on already on the Appointment but now inactive stays shown and cannot be newly selected.

**Blocked by:** 05

**Status:** ready-for-agent

- [ ] The editor is hidden for non-owner/admin users and for completed, canceled or refunded Appointments
- [ ] Only active Add-ons are offered, plus inactive ones already on the Appointment, shown but not selectable for new adds
- [ ] The quantity stepper appears only for Add-ons that have a quantity, minimum 1
- [ ] Save sends only added, changed and removed Add-ons, in that order; untouched Add-ons are not re-sent
- [ ] The first failure stops the sequence, shows the error and refetches the Appointment
- [ ] Cancel discards the draft
- [ ] The Add-on header count and total update from the final response
- [ ] Notifier tests over a fake repository cover the diff, ordering, failure and refetch, and the status and role locks
