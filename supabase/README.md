# Supabase

The backend is Supabase: Auth (Apple and Google), Postgres with row-level security, Storage for photos, and Edge Functions for the daily schedule and pushes. See `docs/architecture.md` (Data) and ADRs 0002 and 0004.

## Environments

| Project | Used by | Data |
| --- | --- | --- |
| `whims-dev` | Local development and simulator builds | Throwaway, seeded with sample friends |
| `whims-staging` | TestFlight builds | Test accounts only |
| `whims-prod` | App Store builds | Real users. No manual edits. |

Each developer's `Config.xcconfig` points at dev. CI and release builds get staging or prod keys from GitHub Actions secrets. With no keys, the app runs on in-memory fakes and needs none of this.

## Migrations

- Every schema change is a SQL file in `supabase/migrations/`, created with `supabase migration new <name>`. Never change the schema in the dashboard.
- Row-level security is on for every table, and each policy change ships with a test (`supabase test db`).
- Migrations are applied to dev locally, to staging on merge to `main`, and to prod when a release is cut.
- Edge Functions will live in `supabase/functions/`.
