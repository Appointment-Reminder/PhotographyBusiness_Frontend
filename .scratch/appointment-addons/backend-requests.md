# Backend requests: Add-ons

For the backend team. Requests 1 to 5 were delivered (OpenAPI snapshot of 2026-10-04) and the frontend now uses them; only the open questions remain.

## Delivered

1. `PUT .../appointments/{appointment_id}/addons`: atomic replace of an Appointment's Add-ons. Used by the Add-on editor's Save.
2. `GET /business/{business_id}/members/{member_id}/addon-commissions`: used when a Member is selected in Team.
3. `current_price` on `AddonRead`: used by the Catalog list and the Appointment picker.
4. `GET /business/{business_id}/addons` readable by every member: the Appointment Add-on names now resolve for photographers and assistants. The editor stays owner/admin only (see open question below).
5. `PATCH /business/addons/commissions`: a Member's Add-on Commission that already has a stored version is corrected in place; one still on the flat 0 default (null `id`) gets a first version by `POST`.

## Open questions

- Do `price_at_booking`, `deposit_amount` and `remaining_amount` include Appointment Add-ons?
- Does `appointment_duration` include Appointment Add-on durations (`unit_duration` x `quantity`)?
- Are `AddonPriceCreate.price` and `AddonCommissionCreate.commission_amount` whole euros? (Frontend assumes yes, as for packages.)
- Does the atomic `PUT` keep the frozen `addon_price_id` and unit price of Add-ons whose quantity is unchanged, or re-price them? (The editor sends the full set on every Save.)
- Which roles may call the Appointment Add-on endpoints (`POST`, `PATCH`, `PUT`, `DELETE`, `resolve`)? The docs state no rule, so the editor stays owner/admin only.
