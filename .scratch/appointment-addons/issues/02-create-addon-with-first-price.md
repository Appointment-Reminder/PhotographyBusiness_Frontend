# 02: Create an Add-on with its first price

**What to build:** A `+` in the Add-on list header opens a create form: name, Jotform alias, has-duration and duration minutes, has-quantity, and the first Add-on Price (euros, effective date from a date picker defaulting to today, sent as midnight). Submitting creates the Add-on, then posts its first price. The category sent is always null. If the price step fails, the Add-on still exists, the error is shown, and the price can be retried.

**Blocked by:** 01

**Status:** ready-for-agent

- [ ] The form validates required fields (name, alias, price)
- [ ] Duration minutes can only be entered when has-duration is on
- [ ] Creating posts the Add-on, then the first price, and the new Add-on appears in the list with its price
- [ ] A price failure after a successful create shows the error and allows retrying only the price
- [ ] Notifier tests cover the happy path and the price-failure path
