# 02: Pick the start date from the Package's prices

**What to build:** when adding a commission version, the start date is a dropdown listing each Package Price as "100 EUR · from 01/12/2026", plus "Custom date" which opens a date picker.

**Blocked by:** 01.

**Status:** ready-for-agent

- [ ] Every price of the selected Package is listed with its amount and start date
- [ ] The latest price is preselected, even if it is upcoming
- [ ] Choosing a price gives the version exactly that price's start date
- [ ] A price date that already has a commission version is disabled and marked "already set"
- [ ] "Custom date" is preselected when there is no price or every price date is taken
- [ ] Tests cover the preselection and disabled rules
