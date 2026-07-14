import { onMounted, onUnmounted, ref } from 'vue';
import type { Overview } from '../types';
import { mockOverview } from '../mock';

const POLL_MS = 30_000;

export function useOverview() {
  const overview = ref<Overview | null>(null);
  const error = ref<string | null>(null);
  const loading = ref(true);
  const lastFetchedAt = ref<number | null>(null);
  let timer: number | undefined;

  async function refresh() {
    try {
      overview.value =
        import.meta.env.VITE_MOCK === '1'
          ? mockOverview()
          : await fetchOverview();
      error.value = null;
      lastFetchedAt.value = Date.now();
    } catch (err) {
      error.value = err instanceof Error ? err.message : String(err);
    } finally {
      loading.value = false;
    }
  }

  async function fetchOverview(): Promise<Overview> {
    const res = await fetch('/api/overview', {
      headers: { Accept: 'application/json' },
    });

    if (!res.ok) {
      throw new Error(`API responded with ${res.status}`);
    }

    return res.json();
  }

  onMounted(() => {
    refresh();
    timer = window.setInterval(refresh, POLL_MS);
  });
  onUnmounted(() => window.clearInterval(timer));

  return { overview, error, loading, lastFetchedAt, refresh };
}
