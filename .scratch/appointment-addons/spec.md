# Appointment Add-ons

Status: ready-for-agent

Sources: grilling session 2026-10-04. Figma: `docs/figma/Appointment/` (appointment Add-on editor only). API contract: `docs/api/business-addon.md`, `docs/api/appointments.md`, `docs/api/business-member-commission.md`. Terms: `GLOSSARY.md`. Backend gaps: `backend-requests.md` in this folder.

## Problem Statement

The backend now supports Add-ons, but the app has no way to use them. A Business owner cannot define the Add-ons they sell or set their prices, cannot see or set what each Business Member earns on an Add-on, and cannot see or change which Add-ons are on an Appointment. Add-ons that arrive from Jotform submissions and match nothing in the catalogue sit unresolved with no way to fix them.

## Solution

Add Add-ons to the three places they belong:

- Catalog gets an Add-ons tab next to Packages, where an Add-on and its Add-on Prices are created and managed.
- The Team view gets a Packages | Add-ons switch on the selected Business Member, so Add-on Commissions are visible and editable without scrolling past the Package commissions.
- The Appointments list's expanded row shows the Appointment's Add-ons, with an editor to add, change quantity and remove them, and a way to resolve Unresolved Add-ons. The Calendar detail panel shows them read-only.

## User Stories

1. As an owner or admin, I want an Add-ons tab in Catalog next to Packages, so that I can manage everything I sell in one area.
2. As an owner or admin, I want Packages to stay the default Catalog tab, so that my existing workflow doesn't change.
3. As an owner or admin, I want a list of all Add-ons showing name, current price and active state, so that I can see my catalogue at a glance.
4. As an owner or admin, I want a `+` in the list header to create an Add-on, so that creating follows the same pattern as Packages.
5. As an owner or admin, I want to enter name, Jotform alias, whether it has a duration (and the minutes) and whether it has a quantity, so that the Add-on behaves correctly on Appointments.
6. As an owner or admin, I want to enter the first price while creating an Add-on, so that I never leave an Add-on without a current price.
7. As an owner or admin, I want to see an error if creating the price fails after the Add-on was created, so that I can retry the price and not end up with a silent half-created Add-on.
8. As an owner or admin, I want to edit an Add-on's name, alias, duration and quantity settings, so that I can correct or evolve it.
9. As an owner or admin, I want the Add-on's existing category left untouched when I edit it, so that nothing I can't see is changed.
10. As an owner or admin, I want to add a new Add-on Price with an effective date chosen in a date picker (default today), so that price changes apply from the date I mean.
11. As an owner or admin, I want the Add-on Price history shown newest first with the current one marked, so that I can see how the price evolved.
12. As an owner or admin, I want to deactivate an Add-on instead of deleting it, so that past Appointments keep their data.
13. As an owner or admin, I want to reactivate a deactivated Add-on, so that I can bring it back.
14. As an owner or admin, I want inactive Add-ons greyed out in the Catalog list, so that I can tell them apart.
15. As an owner or admin, I want no delete button on Add-ons, so that I can't try something the backend forbids.
16. As an owner or admin, I want a Packages | Add-ons switch in the selected Business Member's panel in Team, so that I can see Add-on Commissions without scrolling.
17. As an owner or admin, I want the switch to default to Packages, so that the existing view is unchanged.
18. As an owner or admin, I want the switch to keep its choice when I select another Business Member, so that I can compare Members on the same side.
19. As an owner or admin, I want to see every active Add-on with the Member's current Add-on Commission, so that I know what they earn on each.
20. As an owner or admin, I want an Add-on with no commission shown as a flat 0, so that nothing looks missing.
21. As an owner or admin, I want to set an Add-on Commission as a percentage or a flat euro amount, so that it works like Package commissions.
22. As an owner or admin, I want saving an Add-on Commission to take effect from now, so that earlier Appointments keep their frozen commission.
23. As an owner or admin, I want a clear error if loading or saving an Add-on Commission fails, so that I don't think a value saved when it didn't.
24. As an owner or admin, I want the Appointments list row to show a "+N add-ons" chip, so that I can see which Appointments have Add-ons.
25. As an owner or admin, I want to see an Appointment's Add-ons with quantity and total in the expanded row, so that I know what the client bought.
26. As an owner or admin, I want an Add-ons header showing how many are selected and the Add-on total, so that I see the money at a glance.
27. As an owner or admin, I want to open an editor with a checkbox for every active Add-on, so that I can add Add-ons to an Appointment.
28. As an owner or admin, I want each Add-on's price (and duration, if it has one) shown on its checkbox, so that I know what I'm adding.
29. As an owner or admin, I want a quantity stepper only for Add-ons that have a quantity, so that single-item Add-ons stay simple.
30. As an owner or admin, I want my changes held as a draft until I press Save, so that I can adjust several Add-ons at once.
31. As an owner or admin, I want Cancel to discard the draft, so that I can back out.
32. As an owner or admin, I want Save to replace the Appointment's Add-ons in one request, so that untouched Add-ons are not changed by me.
33. As an owner or admin, I want a failed Save to apply nothing, show the error and keep my draft open, so that the screen never shows a state the backend doesn't have.
34. As an owner or admin, I want an Add-on that was deactivated after being added to still show on that Appointment, so that history stays truthful.
35. As an owner or admin, I want the editor hidden once an Appointment is completed, canceled or refunded, so that I can't try a change the backend rejects.
36. As a photographer or assistant, I want not to see the Add-on editor, so that I'm not shown an action that would fail with a permission error.
37. As an owner or admin, I want the Add-on total shown on its own line, so that I'm not shown a package price or remaining amount the app made up.
38. As an owner or admin, I want Unresolved Add-ons shown as warning chips with their original label, so that I notice what the system couldn't match.
39. As an owner or admin, I want a Resolve action on each Unresolved Add-on that opens the Add-on picker with a quantity, so that I can fix it.
40. As an owner or admin, I want a resolved Add-on to move from the warning chips to the Appointment's Add-ons, so that the Appointment is complete.
41. As someone viewing the Calendar, I want the Appointment detail panel to list its Add-ons (name, quantity, total) read-only, so that I see them without opening the list.
42. As a developer, I want the Add-on save to be one function the notifier calls, so that how it reaches the backend stays in one place.

## Implementation Decisions

- **Navigation.** Catalog gets two sub-views, Packages (default) and Add-ons, using the existing secondary tab mechanism, like Appointments and Settings.
- **Add-on catalog module.** New feature module in the same layered shape as Packages (entities, repository, use cases, notifiers). Master-detail UI: Add-on list on the left, selected Add-on's fields and Add-on Price history on the right. No category column.
- **Create flow.** Create the Add-on, then post its first Add-on Price. The category sent on create is always null. If the price step fails, the Add-on exists and the error is shown so the price can be retried.
- **Update flow.** Update resends the Add-on's existing category untouched. Active/inactive uses deactivate and an update with the active flag.
- **Add-on Price entry.** Date picker defaulting to today, sent as midnight; amount in whole euros.
- **Money.** Add-on prices and commissions are whole euros, as for Packages. Decimal appointment fields (`unit_price`, `price_total`) print without decimals when whole, with two otherwise.
- **Team.** The member detail panel header gets a Packages | Add-ons segmented control. Its state lives at Team-view level, not per Member, default Packages. The Add-ons side lists every active Add-on with the Member's current commission (0 flat if none), edited with the same value + `%`/`EUR` control as Packages. Saving creates a new commission version effective now.
- **Commission loading.** The Member's current commission on every active Add-on is read with one call (`GET .../members/{member_id}/addon-commissions`) when the Member is selected, the flat 0 default already filled in by the backend.
- **Commission saving.** A commission that has a stored version (non-null `id`) is corrected in place with `PATCH /business/addons/commissions`; one on the flat 0 default (null `id`) gets its first version by `POST`, effective now. Either way earlier Appointments keep their frozen commission.
- **Add-on price in the list.** `AddonRead.current_price` feeds the Catalog list and the Appointment picker; there are no per-Add-on price reads. An Add-on with no current price shows "—" in the list and cannot be newly selected in the picker.
- **Appointment Add-ons editor.**
  - Lives in the expanded row of the Appointments list only. Header shows count and Add-on total. Checkbox grid of active Add-ons; quantity stepper only for Add-ons with a quantity; Save and Cancel.
  - Visible only to owner and admin and only while the Appointment is not completed, canceled or refunded.
  - The draft is a map from Add-on to quantity, with zero meaning not selected.
  - Save sends the full draft (Add-ons with quantity above zero) in one atomic `PUT`. The response replaces the Appointment's state. On failure nothing was applied: the error is shown, the Appointment stays as it was and the draft stays open.
  - An Add-on already on the Appointment but now inactive stays displayed and is not offered for new selection.
- **Unresolved Add-ons.** Warning chips in the expanded row; Resolve opens the same picker (single Add-on plus quantity) and calls the resolve operation; the Appointment state is replaced by the response.
- **Totals.** The Add-on total is shown as its own line (sum of Appointment Add-on totals). The frontend never recomputes the package price, deposit, remaining amount or duration.
- **Calendar detail panel.** Lists the Appointment's Add-ons read-only. Workflow cards unchanged.
- **Appointment model.** The Appointment entity gains its Appointment Add-ons and Unresolved Add-ons, populated from the existing read endpoints.
- **Backend dependencies.** Requests 1 to 5 in `backend-requests.md` (atomic replace, member Add-on Commissions list, current price in the list, read access for all members, commission correction) were delivered and are used. Open questions remain on totals/duration/units, on whether the atomic replace keeps frozen prices, and on which roles may write Appointment Add-ons.
- **Read access.** Every member's Appointments and Calendar load the active Add-ons so names resolve; the editor and Resolve stay owner/admin only.

## Testing Decisions

- **What makes a good test.** It drives a notifier through its public methods with a fake repository and asserts observable state and the calls the repository received, never widget structure or private helpers. A test should still pass if the repository's internals change, such as swapping the sequential calls for the atomic one.
- **Seam.** One seam: notifier over a hand-written fake repository, as already done for the Appointment workflow.
- **Modules tested.**
  - Add-on catalog notifier: create (Add-on then first price, including price-step failure), update keeps category, deactivate/reactivate, price history refresh after a new price.
  - Member commission notifier, Add-ons side: loading current commissions in one call with the 0-flat default, saving (first version by create, stored version corrected in place), error states.
  - Appointment Add-on editor notifier: Save sends the draft once and the response replaces the Appointment; a failure leaves it unchanged with no refetch; locked for completed/canceled/refunded and for non-owner/admin; inactive Add-ons not selectable but still shown; resolving an Unresolved Add-on.
  - Navigation: extend the existing section test for the new Catalog sub-views and the Packages default.
- **Prior art.** `test/features/appointment/presentation/appointment_list_notifier_event_test.dart` and `appointment_list_notifier_assign_test.dart` (fake repository with a recorded call log, optimistic state assertions); `test/core/navigation/app_section_test.dart`.
- **Not tested.** Widgets (the repo has none for these views) and datasource/JSON models (no prior art in these features).

## Out of Scope

- Add-on categories (the API field exists but the app ignores it).
- Creating an Appointment with Add-ons selected up front.
- Editing Add-ons on Workflow cards or in the Calendar detail panel.
- Add-on revenue or commission in Analytics or Report.
- A history view of Add-on Commission versions.
- Letting photographers and assistants edit Add-ons (the write roles are undocumented, see `backend-requests.md`).

## Further Notes

- Figma only designs the Appointment Add-on editor; the Catalog/Add-ons page and the Team toggle are specified here from the grilling session, following the Package and Team layouts.
- Backend open questions (do price/remaining/duration include Add-ons; whole-euro units) are still assumed "no" and "yes" respectively; revisit when answered.
