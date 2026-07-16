# Schema Design

The database models the core of a swipe-based dating app. It is normalized to
third normal form: each fact lives in one place, relationships are expressed with
foreign keys, and constrained fields use enum domains rather than free text.

## Tables

### User
The central entity. Holds profile fields (name, age, bio, interests, photos) and
preference fields (`InterestedIn`, `SexualOrientation`, `RelationshipIntent`).

- `Age` carries a `CHECK (Age >= 18)` — the platform is adults-only.
- `Email` is `UNIQUE NOT NULL`.
- `Location` is a PostGIS `GEOMETRY(POINT)` for proximity search.
- `Gender` and `RelationshipIntent` use enum types so only valid values are stored.
- The table name is quoted (`"User"`) because `USER` is a SQL reserved word.

### Subscription
One row per subscription, linked to a user. `Tier` is an enum
(`Free`/`Plus`/`Gold`/`Platinum`); `IsActive` plus `StartDate`/`EndDate` track
status. `ON DELETE CASCADE` removes a user's subscriptions if the user is deleted.

### Swipe
Every swipe a user makes: `SwiperUserID`, `SwipedUserID`, and a `Direction` enum
(`Left`/`Right`/`Super`). Two foreign keys point back to `User`. Indexed on
`DateTime` and on `(SwiperUserID, SwipedUserID)`.

### Match
A mutual connection between two users. To store each pair once, a
`CHECK (User1ID < User2ID)` enforces a canonical ordering (smaller id first),
which prevents `(A,B)` and `(B,A)` from both existing.

### Message
Chat messages, each tied to a `Match` (`ON DELETE CASCADE`) and a sender
(`SendUserID`). Indexed on `DateTime` for conversation retrieval.

### Report
Safety/moderation reports: who reported whom (`ReporterUserID`,
`ReportedUserID`), a `Reason`, and a `Status` enum (`Pending`/`Resolved`,
defaulting to `Pending`). This is the table the CRUD app operates on.

## Enum types

`gender_type`, `relationship_intent_type`, `tier_type`, `direction_type`,
`status_type` — using enums keeps invalid values out of the database at write
time and documents the allowed set in the schema itself.

## Views

- `ActiveSubscriptions` — active subscriptions joined to their users.
- `PendingReports` — the open moderation queue.
- `UserMatchCounts` — match count per user (handles the two-sided match join).

## Trigger: `create_match_after_swipe`

After a `Right` swipe is inserted, the trigger checks whether the other user has
already right-swiped and, if so and no match exists yet, inserts a canonical
`Match` row. This models the "it's a match!" moment.

Because the seed file inserts matches explicitly, the trigger is installed
**after** seeding (see `sql/triggers.sql`); otherwise the bulk swipe load would
generate matches that duplicate the seeded ones.

## Design note: spatial distance (query 18)

`Location` is stored as `GEOMETRY`, so `ST_Distance` returns distance in the
coordinate system's units — here, **degrees** of longitude/latitude, not meters.
Query 18's `< 50000` therefore filters in degrees. To make it a true metric
radius, cast to `geography`:

```sql
WHERE ST_Distance(location::geography,
                  ST_GeomFromText('POINT(-74.0060 40.7128)', 4326)::geography) < 50000;  -- 50 km
```

This is left as an annotated note rather than changed in place, since the query
is preserved as originally written.
