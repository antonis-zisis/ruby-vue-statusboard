export type SourceKind = 'app' | 'website' | 'blog';

export interface HealthReading {
  up: boolean;
  http_status: number | null;
  response_time_ms: number | null;
  checked_at: string;
}

export interface MetricPoint {
  value: number;
  captured_at: string;
}

export interface SourceOverview {
  id: number;
  slug: string;
  name: string;
  kind: SourceKind;
  health: HealthReading | null;
  active_users_tracked: boolean;
  active_users: MetricPoint | null;
  registered_users: MetricPoint | null;
  history: MetricPoint[];
}

export interface Overview {
  generated_at: string;
  sources: SourceOverview[];
}
