# Ruby + Vue Statusboard

An educational, local-only status board: Rails 8 API + Vue 3 SPA monitoring four demo sources (two sites, two app backends). One glance answers two questions: *is everything up?* and *is anyone using it?* There is deliberately **no deployment story** — no Docker, no CI/CD, no hosting. It runs on `localhost` and keeps data in gitignored SQLite files.

Out of the box the seeds point every source at the repo's own mock services (`MockController`, `/mock/...` routes), so a fresh clone runs with zero config and no accounts; `docs/app-stats-contract.md` describes the contract a real app backend implements instead.

> Rules: [`.claude/rules/general.md`](rules/general.md) (repo-wide) applies always. [`.claude/rules/api.md`](rules/api.md) and [`.claude/rules/web.md`](rules/web.md) are directory-specific — read the one that matches whatever you're touching before making changes.

## Stack

- **`api/`** — Rails 8, API-mode, SQLite, Solid Queue (no Redis; recurring jobs built in). Minitest + WebMock for tests.
- **`web/`** — Vue 3 + Vite + TypeScript SPA, Composition API, Tailwind CSS v4 (`@tailwindcss/vite`). Deliberately minimal deps (no Pinia, no chart library). No auth, no login screen, no `web/.env` — the dashboard is always open; anyone cloning the repo just runs it.
- Ruby is installed via **mise** and may not be activated in the default shell — prefix Ruby/Rails commands with `~/.local/bin/mise exec --` if `bundle`/`rails` aren't found on `PATH` (e.g. `~/.local/bin/mise exec -- bin/rails test`).

## Repo layout

```text
ruby-vue-statusboard/
├── api/    # Rails 8 API-mode app (SQLite, Solid Queue) + built-in mock services
├── web/    # Vue 3 + Vite + TS SPA (dev-proxies /api → :3000)
├── docs/   # the app-stats contract real app backends implement
└── package.json  # tooling-only: commitlint + husky hooks, `npm run dev`
```

## How data flows

- **Website & Blog sources**: health via a plain HTTP GET against the site URL (`adapter: "none"`, no user metrics). The mock blog fails ~15% of the time on purpose so the DOWN state shows up.
- **App sources**: health + user counts via two endpoints per `docs/app-stats-contract.md` (`AppStatsClient`): an unauthenticated `GET /health` and a bearer-token `GET /internal/stats` returning `active_users` and `registered_users`. Missing/blank config degrades to health-only with a graceful "no data" for users.
- Solid Queue recurring jobs (`config/recurring.yml`) poll every source — health every 2 minutes, metrics every 5 minutes — and append rows. `GET /api/overview` serves the latest state plus a short history for sparklines.
- Seeds (`db/seeds.rb`) fall back to the mock URLs for any source without a real URL in `api/.env`; re-run `bin/rails db:seed` after changing `.env` (it's idempotent).

## Commands

```sh
npm run dev                          # everything: Rails :3000, Solid Queue, Vite :5173
cd api && bin/rails test             # Rails test suite (WebMock-stubbed HTTP)
cd web && npm run build              # vue-tsc typecheck + Vite build
cd web && VITE_MOCK=1 npm run dev    # frontend only, fixture data (src/mock.ts)
```

## Conventions

- Commit messages must follow [Conventional Commits](https://www.conventionalcommits.org) — enforced by a husky `commit-msg` hook (`commitlint.config.js`). Run `npm install` at the repo root once to activate it.
- A husky `pre-commit` hook runs ESLint and a Prettier check over `web/` whenever `web/` files are staged (skipped otherwise). Prettier also sorts Tailwind classes (`prettier-plugin-tailwindcss`, configured in `web/.prettierrc.json`) — fix failures with `npm run lint:fix` / `npm run format` in `web/`.
- Keep both sides minimal: no new dependency (gem or npm package) for something a handful of lines already covers. This project intentionally avoids Redis, serializer gems, Pinia, and chart libraries — don't reintroduce that complexity without a real reason. Readability is the product here.
- New "source" types/metrics should extend the existing adapter pattern (a `Source#adapter` + a service in `api/app/services/`), not a one-off special case.
- Don't add a deployment story (Dockerfiles, CI/CD, hosting config) — local-only is a deliberate scope decision for this repo, not a gap.

## Sensitive data

`api/.env` is gitignored and holds whatever real URLs/tokens the user points the dashboard at — treat it as off-limits (see `.claude/settings.json`); use `api/.env.example` as the reference for available keys, and never ask for or echo the contents of the real one.
