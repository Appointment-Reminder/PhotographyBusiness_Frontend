# 02: Correct the booked-on date of an existing appointment

**What to build:** When editing an Appointment, the user can change its booked-on date, for example to fix a typo. The detail panel then shows the new date.

**Blocked by:** 01 (Record the booked-on date on a new appointment), and backend request 3 in `../backend-requests.md`.

**Status:** ready-for-agent

- [ ] The edit form has the "Booked on" field, filled with the Appointment's current booked-on date
- [ ] A future date cannot be picked
- [ ] Saving sends the new date, and the detail panel shows it
- [ ] Changing the date leaves the Appointment's price and commission unchanged
