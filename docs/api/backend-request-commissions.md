# Backend request: dated commission history

## Why

The Team page will show, for a Business Member and a Package or Add-on, every commission version ordered by start date. Owners and admins can create a version with a start date, correct its amount and percentage flag, and delete it.

The current API cannot list past Add-on Commissions or delete any commission.

## New endpoints

All are owner and admin only, like the existing commission endpoints.

### 1. Add-on Commission history

`GET /business/addons/{addon_id}/members/{member_id}/commissions`

- `200`: `AddonCommissionRead[]`, every version, newest `effective_from` first (as `GET /business/addons/{addon_id}/prices` does).
- Each item has its `id`.
- A Member with no version gets `[]`, not the flat 0 default.

### 2. Delete a Member Commission

`DELETE /business/members/commissions/{commission_id}`

- `204`: deleted.
- `404`: no such commission.
- `409`: the deletion is not allowed, for example an Appointment already uses this commission. Return a readable `detail`; the app shows it to the user.

### 3. Delete an Add-on Commission

`DELETE /business/addons/commissions/{commission_id}`

Same responses as above; "uses" here means an Appointment Add-on.

## To confirm on existing endpoints

1. `GET /business/{business_id}/commissions` returns **every** version, not only the one in effect. The app builds the Package Commission history from it.
2. `POST /business/members/commissions` and `POST /business/addons/commissions` answer `409` when a version already exists for the same Member, Package or Add-on, and `effective_from`.
3. `effective_from` accepts past and future dates.
4. A Member Commission applies to Appointments **booked** from its `effective_from`. An Add-on Commission applies to Add-ons attached from that date.
5. Creating, correcting or deleting a version never changes the commission of an existing Appointment or Appointment Add-on.

If any of points 1 to 5 is not true today, please change it or tell us.
