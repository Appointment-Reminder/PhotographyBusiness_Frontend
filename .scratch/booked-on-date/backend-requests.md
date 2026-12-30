# Backend requests: Booked-on date

For the backend team. The **booked-on date** is the day the client made the booking. It is separate from `appointment_date`, the day of the session. Today only the server-set `created_at` exists, so a booking entered after the fact cannot be dated correctly.

## Requests

1. **New field `booked_on`** (date, `YYYY-MM-DD`, no time) on an Appointment, returned by every endpoint that returns `AppointmentRead`, and never null.
2. **`POST /appointments/`** accepts an optional `booked_on`. When it is not sent, use today.
3. **`PATCH /appointments/business/{business_id}/appointments/{appointment_id}`** accepts an optional `booked_on`. Changing it leaves price and commission unchanged.
4. **Validation:** reject a `booked_on` in the future, on create and on update. A `booked_on` later than the session date needs no rule.
5. **Existing Appointments:** fill `booked_on` from `created_at`.
6. **Jotform Appointments:** set `booked_on` to the date the form was submitted.
7. **Overview** (`GET /business/{business_id}/overview`): count `appointments_booked` and `booked_revenue` by `booked_on`, for the Business figures, each Member's figures and the previous period.
8. **Older Package Price:** `POST /appointments/` accepts the `package_price_id` that was in effect on `booked_on`, not only the current one. When `booked_on` is earlier than the Package's first price, the frontend sends that first price.

## Open questions

- Which timezone decides "today", for the default and for the future-date check? A date that is today for the user must not be rejected.
