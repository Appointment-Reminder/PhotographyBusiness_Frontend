# 10: Adopt the delivered backend endpoints

**What to build:** Replace the frontend fallbacks written for issues 04 to 09 with the backend endpoints that have since shipped (`backend-requests.md`, requests 1 to 5).

**Blocked by:** 09

**Status:** done

- [x] Saving an Appointment's Add-ons is one atomic `PUT`; a failure applies nothing, shows the error and keeps the draft, with no refetch
- [x] The client-side diff and the per-Add-on add/change/remove calls are gone
- [x] Selecting a Member in Team reads their Add-on Commissions with one call
- [x] Saving a commission that has a stored version corrects it in place (`PATCH`); one on the flat 0 default gets a first version (`POST`)
- [x] The Catalog list and the Appointment picker use `current_price` from the list; no per-Add-on price reads
- [x] An Add-on with no current price shows "—" in the list and cannot be newly selected in the picker
- [x] Photographers and assistants load the active Add-ons so names resolve; the editor and Resolve stay owner/admin only
- [x] Notifier and repository tests cover each of the above
