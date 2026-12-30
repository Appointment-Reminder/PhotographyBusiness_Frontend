# 01: Record the booked-on date on a new appointment

**What to build:** When creating an Appointment by hand, the user sets the booked-on date (the day the client made the booking, separate from the session date). It is saved, and shown in the appointment detail panel as "Booked on 12 Nov 2026".

**Blocked by:** backend requests 1, 2 and 4 in `../backend-requests.md`, plus an updated `openapi.json` and a sync of the API docs. No other ticket.

**Status:** ready-for-agent

- [ ] The create form has a "Booked on" field, separate from "Date & time", that starts at today
- [ ] Any past date can be picked; a future date cannot
- [ ] The date is sent as `booked_on` (date only, no time or timezone shift) when the Appointment is created
- [ ] The appointment detail panel shows the booked-on date in the form "Booked on 12 Nov 2026"
- [ ] The calendar and the appointments list do not show it
