# Glossary

**Business**: A photography business; the top-level tenant that owns members, packages, forms and appointments.

**Business Member**: A User's membership in a Business, carrying a Business Role.

**Business Role**: A Member's permission level in a Business: owner, admin, photographer or assistant.

**Appointment**: A client's booked photo session with a Business, with date, location, duration, pricing and a status.

**Booked-on date**: The day the client made the booking of an Appointment; not the day of the session. It can be in the past, never in the future, and it decides which Timeframe the Appointment is booked in.

**Appointment Status**: Where an Appointment stands in its lifecycle: new, needs assignment, pending (assigned, awaiting the photoshoot), pending selection, pending editing, pending review, completed, canceled or refunded.

**Appointment Event**: A named step that moves an Appointment from one Appointment Status to the next (photoshoot, selection, editing, review, cancel, refund, and the "remove" steps that go back). A status is never set directly; only events change it, except that assigning a Business Member to an Appointment needing assignment moves it to pending by itself.

**Workflow Board**: A Kanban view of a Business's open Appointments, one column per Appointment Status from needs assignment to pending review, where moving a card between columns fires the matching Appointment Event (or, out of needs assignment, assigns a Business Member).

**Package**: A service offered by a Business, grouped in a Package Category.

**Package Category**: A grouping of Packages within a Business.

**Package Price**: A price for a Package that applies from an effective date; the one in effect on the Appointment's booked-on date is used at booking (the first one, if the date is earlier than all of them).

**Member Commission**: The amount or percentage a Business Member earns on a Package, effective from a date. It applies to Appointments booked from that date; an Appointment already booked keeps its commission.

**Add-on**: An optional extra a Business sells on top of an Appointment's Package (e.g. extra hour, drone footage). It can carry a duration and a quantity, and is deactivated rather than deleted.

**Add-on Price**: A price for an Add-on that applies from an effective date; the one in effect on the Appointment's session day is used when the Add-on is added to it (the first one, if the day is earlier than all of them).

**Add-on Commission**: The amount or percentage a Business Member earns on an Add-on, effective from a date; a Member with none earns a flat 0. It applies to Add-ons attached from that date; an Appointment Add-on keeps its commission.

**Appointment Add-on**: An Add-on attached to an Appointment with a quantity, whose price, duration and commission are frozen at the moment it is added.

**Unresolved Add-on**: A label on an Appointment (from a Jotform submission) that matches no Add-on; it stays flagged until resolved by picking an Add-on.

**Catalog**: The Packages, Package Categories, Package Prices and Add-ons a Business offers, grouped as one area of the app.

**Team**: The Business Members of the Selected Business, as labelled in the app (not the login User), with the Member Commissions and Add-on Commissions each one earns.

**Dashboard**: The financial view of the Selected Business over a chosen Timeframe: Total income split into Business income and Photographer income, the logged-in Member's My earnings, one Member card per Business Member, and income over time. A photographer sees only their own Member card.

**Timeframe**: The inclusive range of days a Dashboard covers; it opens on the current month.

**Business income**: The part of the income the Business keeps: every Deposit, plus what is left of the Shooting session and Add-ons income after commissions.

**Photographer income**: The commission Business Members earn on Shooting session and Add-ons income. The owner earns none.

**Member card**: One Business Member's results over the Timeframe: Appointments made and booked, and their Business income and Photographer income. Every active photographer has one; anyone else only with activity.

**My earnings**: What the logged-in Business Member earned over the Timeframe, shown to every Member who has a result row. For a photographer or admin it is their commission. For the owner it is what the Business keeps, split into their own shoots (shooting and add-ons income), the Business's share of each other Member's shoots, and the Business's share of deposits.

**Income source**: One of the three parts money is received as: Deposit, Shooting session (the balance paid on the Package) or Add-ons.

**Appointments made**: The Appointments that were shot over the Timeframe.

**Appointments booked**: The Appointments booked over the Timeframe, shot or not yet shot.

**Average appointment value**: The average value of an Appointment over the Timeframe, as the backend computes it; the Dashboard shows the amount it gained or lost versus the previous period.

**Commission rate**: A Member's commission as a share of what they shot over the Timeframe, as the backend computes it; not the configured Member Commission.

**Unassigned**: The Dashboard row of Appointments that have no photographer yet; it has a Member card only when it has activity, shown last, with Business income only.

**Analytics**: Interactive, live, non-financial metrics about a Business's activity, such as Appointments per Appointment Status or load per Business Member. Not built yet.

**Report**: A PDF built from a Business's activity over a period, such as commissions owed per Business Member. Not built yet.

**Selected Business**: The one Business the user is currently working in; every view in the app shows data for it.

**Jotform Credential**: A Business's stored access to its Jotform account.

**Jotform Form**: A Jotform form imported for a Business, whose questions map onto Appointment fields.

**Jotform Assignment**: Links a Jotform Form to a Business Member and Package Category so submissions create Appointments for that member.

**Backend API contract**: The OpenAPI snapshot in `docs/api/`; the only description of the backend this app relies on.
