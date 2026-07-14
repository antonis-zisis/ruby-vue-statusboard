---
name: verify
description: Build/launch/drive recipe for verifying statusboard changes end-to-end (web UI via mock-mode Vite + Playwright screenshots, API via curl).
---

# Verifying statusboard changes

## web/ (Vue SPA) — visual verification

1. Launch mock mode (skips the API entirely and exercises all card states — up with data, up without data, down, empty sparkline):
   ```sh
   cd web && VITE_MOCK=1 npm run dev
   ```
   **Port gotcha:** if the user's `npm run dev` is already running, 5173 is taken and Vite silently moves to 5174 — read the server output for the actual port before screenshotting, or you'll capture the wrong (live-API) instance.
2. Screenshot with Playwright headless. `playwright-core` is NOT installed globally — `npm install playwright-core` into the scratchpad first; the chromium binary is already cached at `~/.cache/ms-playwright/` (default `executablePath` resolves it, no download needed):
   ```js
   import { chromium } from 'playwright-core';
   const browser = await chromium.launch();
   const page = await browser.newPage({ viewport: { width: 1280, height: 900 } });
   await page.goto('http://localhost:<PORT>', { waitUntil: 'networkidle' });
   await page.screenshot({ path: 'shot.png', fullPage: true });
   ```
   Also capture a 600px-wide viewport — the grid collapses to one column below 720px.
3. Collect `pageerror` / console-error events in the same script; "errors: none" is part of the evidence.
4. For before/after parity on refactors: `git stash push`, wait ~6s for Vite hot-reload, screenshot, `git stash pop`. Mock data is randomized per load, so sparkline shapes/user counts will differ — compare layout and colors, not data.

## api/ (Rails)

Rails runs on :3000 (`~/.local/bin/mise exec -- bin/rails server` if not already up via `npm run dev` — Bash tool shells need the mise prefix). Drive endpoints with `curl localhost:3000/api/overview` — no auth, always a 200. The built-in mock services are also curl-able directly: `curl localhost:3000/mock/apps/app-one/internal/stats`. Health/metric data appears only after the recurring jobs have run (health every 2 min, metrics every 5) — trigger them immediately with `~/.local/bin/mise exec -- bin/rails runner "HealthCheckJob.perform_now; PollMetricsJob.perform_now"` while the server is up.
