# 01: See a Package's commission history and add a dated version

**What to build:** on the Team page, for Packages, three columns like Packages & Pricing: Business Members, then Packages (keeping the Packages | Add-ons switch), then the commission history of the selected Package for the selected Member. The owner or admin adds a version by entering an amount, whether it is a percentage, and a start date. This replaces the inline editing for Packages. Add-ons keep their current card until ticket 05.

**Blocked by:** None (can start immediately). Branch from `feature/dashboard`; do not push.

**Status:** ready-for-agent

- [ ] The Package column shows each commission in effect today, read-only, or "none"
- [ ] The inline amount field, % toggle and ✕ are gone for Packages
- [ ] The history lists every version ordered by start date
- [ ] "Current" marks the latest version that has started; later ones are marked "Upcoming"
- [ ] The commission in effect never depends on the order the backend returns versions in
- [ ] A version can be created with a past or future start date
- [ ] A date that already has a version is refused with "edit that one instead"
- [ ] A backend error is shown to the user and nothing changes
- [ ] Tests cover current / upcoming selection and creation
