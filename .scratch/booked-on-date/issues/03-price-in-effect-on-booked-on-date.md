# 03: Prefill the package price in effect on the booked-on date

**What to build:** When creating a backdated booking, the price, deposit and remaining amounts come from the Package Price that was in effect on the booked-on date, not the latest one.

**Blocked by:** 01 (Record the booked-on date on a new appointment), and backend request 8 in `../backend-requests.md`.

**Status:** ready-for-agent

- [ ] Picking a Package prefills the amounts from the Package Price in effect on the booked-on date, and sends that price's id
- [ ] A date earlier than the Package's first price uses that first price
- [ ] Changing the booked-on date updates the prefilled amounts and the price id
- [ ] Changing the Package also updates amounts that were prefilled
- [ ] Amounts the user typed stay as they are in both cases
- [ ] A Package Price that takes effect on the booked-on date itself counts as in effect
- [ ] Tests cover the choice of Package Price: between two prices, on an effective date, and before the first one
