# Ruby + Vue Statusboard

A small, complete status board built with **Rails 8 (API mode)** and **Vue 3** — an educational project meant to be read and run locally, not deployed.

Four demo sources — two sites and two app backends — are polled on a schedule, and one page answers two questions at a glance: _is everything up?_ and _is anyone using it?_

Out of the box the dashboard monitors its **own built-in mock services**, so a fresh clone shows live health checks, growing user counts, and sparklines with zero accounts and zero configuration. One of the mock sites is deliberately flaky, so the DOWN state shows up now and then all by itself.

## Why this exists

This repo is a working end-to-end slice of a monitoring product, kept deliberately small so every piece stays readable:

- **Recurring background jobs** with Solid Queue (`config/recurring.yml`) — no Redis, no cron.
- **An adapter pattern for data sources**: plain-`Net::HTTP` service classes (`HealthProbe`, `AppStatsClient`), so a new kind of source is a new adapter, not new architecture.
- **Graceful degradation as a design rule**: a blank URL, dead endpoint, or malformed response never crashes a job or a card — it degrades to "waiting" / "no data yet".
- **A hand-built JSON API** (no serializer gems) mirrored by TypeScript types on the frontend.
- **A minimal-dependency SPA**: state in composables (no Pinia), sparklines as hand-rolled inline SVG (no chart library), plain `fetch` (no HTTP client), Tailwind CSS v4.
- **Tests that stub the outside world** with Minitest + WebMock.

There is intentionally **no deployment story** — no Docker, no CI/CD, no hosting config. It runs on `localhost` and stores data in SQLite files that stay on your machine.

## Layout

| Directory | What it is                                                                                                                                                                                    |
| --------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `api/`    | Rails 8 API-mode backend — polls the sources on a schedule, stores health checks and metric snapshots in SQLite, serves `/api/overview`. Also hosts the built-in mock services (`/mock/...`). |
| `web/`    | Vue 3 + TypeScript (Vite) frontend, styled with Tailwind CSS — the dashboard page itself.                                                                                                     |
| `docs/`   | The [stats endpoint contract](docs/app-stats-contract.md) an app backend implements to feed a card.                                                                                           |

## Quick start

Prerequisites: Ruby 3.4 and Node 24+. `mise.toml` / `.ruby-version` / `.nvmrc` pin the versions — with [mise](https://mise.jdx.dev) installed, `mise install` in the repo root sets up both.

```sh
npm install                    # root git hooks (commitlint + husky)
cd api && bundle install && bin/rails db:prepare db:seed && cd ..
cd web && npm install && cd ..

npm run dev                    # Rails :3000 + Solid Queue jobs + Vite :5173
```

Open <http://localhost:5173>. No `.env` files and no login needed.

The first health checks land within ~2 minutes and user metrics within ~5 (that's the polling schedule in `api/config/recurring.yml`); sparklines grow a point per poll. To fill the cards immediately, trigger the jobs once while the server is running:

```sh
cd api && bin/rails runner "HealthCheckJob.perform_now; PollMetricsJob.perform_now"
```

## How it works

```text
recurring.yml (Solid Queue)
  ├─ HealthCheckJob  every 2 min ──► HealthProbe ────► GET <health_url>   (any 2xx = up)
  └─ PollMetricsJob  every 5 min ──► AppStatsClient ─► GET <stats_url>    (active/registered users)
                │
                ▼ appends rows
  SQLite: health_checks (7-day retention), metric_snapshots (90-day)
                │
                ▼
  GET /api/overview  →  latest state + short history per source
                │
                ▼
  useOverview() composable (polls every 30s) → SourceCard grid + SVG sparklines
```

A **Source** row describes each monitored thing: its `kind` (website/blog/app), URLs, and an `adapter` — `"none"` means health-only, `"app_endpoint"` means it also serves user stats per the [contract](docs/app-stats-contract.md). Adding a new metrics provider means a new adapter value plus a service class, nothing else.

### The mock services

`MockController` fakes the outside world so the demo works offline:

- `GET /mock/sites/:slug` — a "website" answering health probes. The `blog` one fails ~15% of the time on purpose.
- `GET /mock/apps/:slug/health` — an app backend's health endpoint.
- `GET /mock/apps/:slug/internal/stats` — the stats contract with plausible numbers: a user base that grows a little every day and an active count that follows a day/night curve.

### Monitoring something real

Point any source at a real URL in `api/.env` (copy `api/.env.example`) and re-run `bin/rails db:seed`. Sites only need to answer a GET with a 2xx; apps need the two endpoints described in [`docs/app-stats-contract.md`](docs/app-stats-contract.md). Anything left blank keeps its mock.

## Run modes

| Mode          | How it runs                         | Data                                                  | Stored in                                  |
| ------------- | ----------------------------------- | ----------------------------------------------------- | ------------------------------------------ |
| Development   | `npm run dev`                       | Live polling of the seeded sources (mocks by default) | `api/storage/development.sqlite3`          |
| Frontend mock | `cd web && VITE_MOCK=1 npm run dev` | Vite only, fixture data from `web/src/mock.ts`        | Nothing                                    |
| Tests         | `cd api && bin/rails test`          | WebMock blocks all real HTTP                          | `api/storage/test.sqlite3` (wiped per run) |

The dev database is append-only while the server runs and is gitignored — your local history survives restarts. (`*_queue.sqlite3` files hold only Solid Queue's bookkeeping.)

## Tests & checks

```sh
cd api && bin/rails test        # Minitest, all HTTP stubbed with WebMock
cd web && npm run build         # vue-tsc typecheck + production build
cd web && npm run lint          # ESLint (npm run format for Prettier)
```
