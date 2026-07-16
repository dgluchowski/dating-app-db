# Dating-App Relational Database (PostgreSQL + PostGIS)

A normalized relational database for a **Tinder-style dating app** — users,
swipes, matches, messages, subscriptions, and safety reports — with a 20-query
analytical showcase and a small Python CRUD application on top.

> **Context.** This began as my project for **CS 727 – Relational Database
> Implementation and Application** at Illinois Institute of Technology. For this
> portfolio version I consolidated the five course deliverables into one repo,
> moved all database credentials into environment variables, and **adapted the
> application to run against a local PostgreSQL instance** so it can be run
> end-to-end without any cloud account. The schema, seed data, and SQL are my
> original coursework.

## Highlights

- **6-table normalized schema** with enum domains, foreign keys, a check
  constraint enforcing canonical match ordering, indexes (incl. a GIST spatial
  index), and three views.
- **A trigger** that auto-creates a match when a right-swipe is reciprocated.
- **20 analytical queries** demonstrating window functions (`RANK`,
  `PARTITION BY`, running totals), `ROLLUP`, a **recursive CTE**, subqueries,
  set logic, and **PostGIS** proximity search.
- **A Python CRUD app** (CLI and Tkinter GUI) over the `report` table plus six
  one-click analytical queries — credentials read from the environment.

## Schema

```mermaid
erDiagram
    User ||--o{ Subscription : subscribes
    User ||--o{ Swipe : "swipes (swiper/swiped)"
    User ||--o{ Match : "matched (user1/user2)"
    User ||--o{ Message : sends
    Match ||--o{ Message : contains
    User ||--o{ Report : "files/receives"

    User {
        int UserID PK
        varchar Email UK
        varchar Name
        int Age "CHECK >= 18"
        gender_type Gender
        relationship_intent_type RelationshipIntent
        geometry Location "PostGIS point"
    }
    Subscription {
        int SubscriptionID PK
        int UserID FK
        tier_type Tier
        boolean IsActive
    }
    Swipe {
        int SwipeID PK
        int SwiperUserID FK
        int SwipedUserID FK
        direction_type Direction
        timestamp DateTime
    }
    Match {
        int MatchID PK
        int User1ID FK
        int User2ID FK
        timestamp DateTime
    }
    Message {
        int MessageID PK
        int MatchID FK
        int SendUserID FK
        text Content
        timestamp DateTime
    }
    Report {
        int ReportID PK
        int ReporterUserID FK
        int ReportedUserID FK
        varchar Reason
        status_type Status
    }
```

See [`docs/SCHEMA.md`](docs/SCHEMA.md) for a table-by-table walkthrough and design
rationale.

## Query showcase

All 20 queries live in [`sql/queries.sql`](sql/queries.sql), each annotated with
its use case. A few examples:

| # | Technique | Question it answers |
|---|---|---|
| 8 | `RANK() OVER (...)` | Leaderboard of most-matched users |
| 16 | **Recursive CTE** | Chains of matches (A–B, B–C …) up to depth 3 |
| 17 | `RANK() OVER (PARTITION BY gender ...)` | Match leaderboard within each gender |
| 12 | Running total window | Cumulative message volume over time |
| 9, 15 | `ROLLUP` | Swipe/report counts with subtotals and grand totals |
| 18 | PostGIS `ST_Distance` | Users near a location (proximity matching) |
| 20 | Anti-join | Inactive users with no swipes or matches |

## Run it locally

Requires PostgreSQL 13+ with the PostGIS extension.

```bash
# 1. Create the database and load it (order matters — see sql/triggers.sql)
createdb dating_app
psql -d dating_app -f sql/schema.sql
psql -d dating_app -f sql/seed.sql
psql -d dating_app -f sql/triggers.sql

# 2. Explore the analytical queries
psql -d dating_app -f sql/queries.sql

# 3. Run the application
python -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env          # then edit DATABASE_URL
python app/cli.py             # menu-driven CLI (headless)
python app/gui.py             # Tkinter GUI (needs a display)
```

> **Load order matters.** `triggers.sql` is applied *after* `seed.sql`. The
> auto-match trigger fires on swipe inserts, so installing it before seeding would
> duplicate the explicitly-seeded matches (25 rows instead of 15). Loading it last
> keeps the seed exact and still governs matches created afterward.

## Repository layout

```
dating-app-db/
├── sql/
│   ├── schema.sql              # enums, 6 tables, indexes, views
│   ├── seed.sql                # synthetic seed data (20 users, etc.)
│   ├── triggers.sql            # auto-match trigger (apply after seed)
│   ├── queries.sql             # 20 annotated analytical queries + temp-table demos
│   └── supabase_run_query.sql  # optional helper for the original Supabase app
├── app/
│   ├── db.py                   # env-configured psycopg2 data-access layer
│   ├── cli.py                  # menu CLI
│   ├── gui.py                  # Tkinter GUI
│   └── original_supabase/      # original coursework app (Supabase), credentials scrubbed
├── docs/SCHEMA.md
├── .env.example
└── requirements.txt
```

## Security notes

- **No credentials are committed.** The app reads `DATABASE_URL` from the
  environment (`.env`, which is git-ignored). `.env.example` shows the format.
- The original Supabase app used a `run_query(text)` RPC that executes arbitrary
  SQL. That is fine for a controlled class demo but is a SQL-injection surface;
  the local app instead runs **parameterized** SQL. See
  [`sql/supabase_run_query.sql`](sql/supabase_run_query.sql) for the warning.

## Notes & limitations

- The seed data is entirely **synthetic** (fictional names, `@example.com`
  emails, placeholder password strings).
- `Location` uses PostGIS `GEOMETRY` (planar degrees), so query 18's distance
  threshold is in coordinate degrees rather than meters — see
  [`docs/SCHEMA.md`](docs/SCHEMA.md) for how to make it metric with `geography`.
- Password hashing, authentication, and access control are out of scope; this is
  a database-design and SQL project, not a production backend.

## License

Code released under the [MIT License](LICENSE). "Tinder" is a trademark of its
owner and is referenced only to describe the app category; this is an independent
academic project.
