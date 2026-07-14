import type { MetricPoint, Overview } from './types';

// dev-only fixture, enabled with VITE_MOCK=1, covers all card states:
// up with data, up without data, not tracked, and a down source.
function history(base: number, points = 24): MetricPoint[] {
  const now = Date.now();

  return Array.from({ length: points }, (_, index) => ({
    value: Math.max(
      0,
      Math.round(
        base +
          Math.sin(index / 3) * base * 0.4 +
          (Math.random() - 0.5) * base * 0.3
      )
    ),
    captured_at: new Date(
      now - (points - 1 - index) * 5 * 60_000
    ).toISOString(),
  }));
}

export function mockOverview(): Overview {
  const now = new Date().toISOString();
  const appOneHistory = history(14);

  return {
    generated_at: now,
    sources: [
      {
        id: 1,
        slug: 'app-one',
        name: 'App One',
        kind: 'app',
        health: {
          up: true,
          http_status: 200,
          response_time_ms: 84,
          checked_at: now,
        },
        active_users_tracked: true,
        active_users: appOneHistory[appOneHistory.length - 1],
        registered_users: { value: 40, captured_at: now },
        history: appOneHistory,
      },
      {
        id: 2,
        slug: 'app-two',
        name: 'App Two',
        kind: 'app',
        health: {
          up: true,
          http_status: 200,
          response_time_ms: 132,
          checked_at: now,
        },
        active_users_tracked: true,
        active_users: null,
        registered_users: null,
        history: [],
      },
      {
        id: 3,
        slug: 'website',
        name: 'Website',
        kind: 'website',
        health: {
          up: true,
          http_status: 200,
          response_time_ms: 210,
          checked_at: now,
        },
        active_users_tracked: false,
        active_users: null,
        registered_users: null,
        history: [],
      },
      {
        id: 4,
        slug: 'blog',
        name: 'Blog',
        kind: 'blog',
        health: {
          up: false,
          http_status: 503,
          response_time_ms: null,
          checked_at: new Date(Date.now() - 40_000).toISOString(),
        },
        active_users_tracked: false,
        active_users: null,
        registered_users: null,
        history: [],
      },
    ],
  };
}
