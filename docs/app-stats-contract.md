# App stats contract

The dashboard polls each "app" source's backend over plain HTTP. Implement
these two endpoints in a backend to light up its card. The repo's built-in
mock services (`MockController`, under `/mock`) implement this same contract
with fake data, so you can compare against a working example.

## 1. Health endpoint

```text
GET <health_url>
```

- Any `2xx` response means **up**. Anything else (or a timeout over 5s) means **down**.
- No auth required, but it must not leak internals — an empty `200 OK` is enough.
- If the backend is Rails, the built-in `/up` endpoint works as-is. For other
  stacks, a route that checks the database connection (`SELECT 1`) and returns
  `200 {"status":"ok"}` — or `503` when the database is unreachable — is ideal.
- Note the probe is a plain unauthenticated GET: a GraphQL health *query* does
  **not** satisfy this contract when `/graphql` sits behind user auth (and
  needs a POST anyway).

## 2. Stats endpoint

```text
GET <stats_url>
Authorization: Bearer <token>
```

Response (JSON):

```json
{
  "active_users": 12,
  "registered_users": 40
}
```

- `active_users`: count of distinct users active in the **last 24 hours**
  (whatever "active" means for the app — opened a session, made a request,
  etc.). A cheap implementation: the backend's auth path touches a
  `users.last_seen_at` column (throttled to one write per user per 15
  minutes) and the endpoint counts users seen in the window.
- `registered_users`: total rows in the app's own `users` table (not the auth
  provider's user list). Optional — when omitted the dashboard simply shows
  nothing for it, so older backends keep working.
- Returns `401` without a valid bearer token. Use a dedicated `STATS_TOKEN`
  env var in the app backend, independent of the app's user auth. (The
  built-in mocks skip this check so the repo runs with zero configuration.)
- Extra keys are ignored, so the endpoint can grow (e.g. `new_users`,
  `revenue_cents`) without breaking the dashboard.

## Wiring it up

Set the URLs and token in the dashboard's `api/.env` (see `api/.env.example`),
then re-run `bin/rails db:seed`:

```text
APP_ONE_HEALTH_URL=https://api.example.com/health
APP_ONE_STATS_URL=https://api.example.com/internal/stats
APP_ONE_STATS_TOKEN=<generate a long random token, e.g. `openssl rand -hex 32`>

The same token value goes in the app backend's own env as STATS_TOKEN.
```

Until the stats endpoint exists, the card shows health only and "no data yet"
for active users — nothing breaks.
