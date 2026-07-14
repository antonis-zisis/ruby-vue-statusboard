<script setup lang="ts">
import { computed } from 'vue';
import SourceCard from './SourceCard.vue';
import { useNow } from '../composables/useNow';
import { useOverview } from '../composables/useOverview';
import { timeAgo } from '../lib/time';
import type { SourceOverview } from '../types';

const { overview, error, loading, lastFetchedAt } = useOverview();
const now = useNow(1000);

const sources = computed(() => overview.value?.sources ?? []);

const siteSources = computed(() =>
  sources.value.filter(
    (source) => source.kind === 'website' || source.kind === 'blog'
  )
);

const appSources = computed(() =>
  sources.value.filter((source) => source.kind === 'app')
);

const orderedSources = computed(() => [
  ...siteSources.value,
  ...appSources.value,
]);

function ledState(source: SourceOverview): 'up' | 'down' | 'unknown' {
  if (!source.health) {
    return 'unknown';
  }

  return source.health.up ? 'up' : 'down';
}

const summary = computed(() => {
  if (!overview.value) {
    return '';
  }

  const up = sources.value.filter((source) => source.health?.up).length;
  const parts = [`${up} of ${sources.value.length} up`];

  if (lastFetchedAt.value) {
    parts.push(
      `updated ${timeAgo(new Date(lastFetchedAt.value).toISOString(), now.value)}`
    );
  }

  return parts.join(' · ');
});
</script>

<template>
  <header
    class="mb-6.5 flex flex-wrap items-baseline justify-between gap-x-4 gap-y-3"
  >
    <h1 class="font-display text-[27px] font-bold tracking-[-0.02em]">
      statusboard
    </h1>

    <div class="flex items-baseline gap-4">
      <div
        v-if="overview"
        class="flex items-center gap-2.5 font-mono text-[13px] text-fog"
      >
        <span class="flex gap-1.25" aria-hidden="true">
          <span
            v-for="source in orderedSources"
            :key="source.id"
            class="h-2 w-2 rounded-full bg-unknown data-[state=down]:animate-blink data-[state=down]:bg-down data-[state=down]:shadow-[0_0_6px_rgba(242,112,138,0.7)] data-[state=up]:bg-up data-[state=up]:shadow-[0_0_6px_rgba(62,207,142,0.6)] motion-reduce:animate-none"
            :data-state="ledState(source)"
          />
        </span>

        <span>{{ summary }}</span>
      </div>
    </div>
  </header>

  <p
    v-if="error"
    class="mb-5 rounded-[10px] border border-down/40 bg-down/8 px-4 py-3 font-mono text-[13px] text-paper"
    role="alert"
  >
    Can't reach the dashboard API ({{ error }}) — retrying every 30 seconds.
  </p>

  <main class="flex flex-col gap-8">
    <div
      v-if="loading && !overview"
      class="grid grid-cols-1 gap-4.5 min-[720px]:grid-cols-2"
    >
      <div
        v-for="index in 4"
        :key="index"
        class="min-h-53.5 animate-breathe rounded-[14px] border border-dashed border-edge motion-reduce:animate-none"
        aria-hidden="true"
      />
    </div>

    <section v-if="siteSources.length" class="flex flex-col gap-4.5">
      <h2
        class="font-mono text-xs font-medium tracking-[0.14em] text-dim uppercase"
      >
        Site
      </h2>

      <div class="grid grid-cols-1 gap-4.5 min-[720px]:grid-cols-2">
        <SourceCard
          v-for="source in siteSources"
          :key="source.id"
          :source="source"
          :now="now"
        />
      </div>
    </section>

    <section v-if="appSources.length" class="flex flex-col gap-4.5">
      <h2
        class="font-mono text-xs font-medium tracking-[0.14em] text-dim uppercase"
      >
        Apps
      </h2>

      <div class="grid grid-cols-1 gap-4.5 min-[720px]:grid-cols-2">
        <SourceCard
          v-for="source in appSources"
          :key="source.id"
          :source="source"
          :now="now"
        />
      </div>
    </section>
  </main>
</template>
