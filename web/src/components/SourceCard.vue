<script setup lang="ts">
import { computed } from 'vue';
import type { SourceOverview } from '../types';
import { timeAgo } from '../lib/time';
import Sparkline from './Sparkline.vue';

const props = defineProps<{ source: SourceOverview; now: number }>();

const STALE_AFTER_MS = 5 * 60_000;

const state = computed<'up' | 'down' | 'unknown'>(() => {
  if (!props.source.health) {
    return 'unknown';
  }

  return props.source.health.up ? 'up' : 'down';
});

const stale = computed(() => {
  const health = props.source.health;

  return !!health && props.now - Date.parse(health.checked_at) > STALE_AFTER_MS;
});

const statusLabel = computed(() => {
  if (state.value === 'unknown') {
    return 'waiting';
  }

  if (state.value === 'down') {
    const code = props.source.health?.http_status;

    return code ? `down · ${code}` : 'down';
  }

  return 'up';
});

const latency = computed(() => {
  const ms = props.source.health?.response_time_ms;

  return ms == null ? null : `${ms} ms`;
});

const tracksActiveUsers = computed(() => props.source.active_users_tracked);

const users = computed(() => props.source.active_users?.value ?? null);

const registeredUsers = computed(
  () => props.source.registered_users?.value ?? null
);

const usersLabel = computed(() =>
  users.value === 1 ? 'active user' : 'active users'
);

const checked = computed(() => {
  const health = props.source.health;

  if (!health) {
    return 'waiting for first check';
  }

  return `checked ${timeAgo(health.checked_at, props.now)}`;
});
</script>

<template>
  <article
    class="group relative flex flex-col gap-3.25 overflow-hidden rounded border border-edge bg-hull pt-5 pr-5.5 pb-4 pl-6.5 before:absolute before:inset-y-0 before:left-0 before:w-1 before:bg-unknown before:content-[''] data-stale:before:animate-none data-stale:before:opacity-45 data-[state=down]:before:animate-blink data-[state=down]:before:bg-down data-[state=down]:before:shadow-[0_0_14px_1px_rgba(242,112,138,0.6)] data-[state=up]:before:bg-up data-[state=up]:before:shadow-[0_0_14px_1px_rgba(62,207,142,0.55)] motion-reduce:before:animate-none"
    :data-state="state"
    :data-stale="stale || undefined"
  >
    <header class="flex items-baseline justify-between gap-3">
      <h2 class="font-display text-[19px] font-semibold tracking-[-0.01em]">
        {{ source.name }}
      </h2>

      <span
        class="rounded-full border border-edge px-2.25 py-0.5 font-mono text-[11px] tracking-[0.08em] text-dim"
        >{{ source.kind }}</span
      >
    </header>

    <div class="flex items-center gap-2.5 font-mono text-xs">
      <span
        class="rounded-full border px-2.5 py-0.75 font-medium data-[state=down]:border-down/40 data-[state=down]:bg-down/10 data-[state=down]:text-down data-[state=unknown]:border-edge data-[state=unknown]:bg-unknown/12 data-[state=unknown]:text-fog data-[state=up]:border-up/35 data-[state=up]:bg-up/10 data-[state=up]:text-up"
        :data-state="state"
        >{{ statusLabel }}</span
      >

      <span v-if="latency && state === 'up'" class="text-dim">{{
        latency
      }}</span>

      <span v-if="stale" class="text-amber">stale</span>
    </div>

    <template v-if="tracksActiveUsers">
      <div class="flex items-baseline gap-2.5">
        <template v-if="users !== null">
          <span
            class="font-mono text-[40px] leading-none font-semibold tabular-nums"
            >{{ users.toLocaleString() }}</span
          >
          <span class="font-mono text-xs text-fog">{{ usersLabel }}</span>
        </template>

        <template v-else>
          <span
            class="font-mono text-[40px] leading-none font-semibold text-dim tabular-nums"
            >—</span
          >
          <span class="font-mono text-xs text-fog">no data yet</span>
        </template>

        <span v-if="registeredUsers !== null" class="font-mono text-xs text-dim"
          >/ {{ registeredUsers.toLocaleString() }} registered</span
        >
      </div>

      <Sparkline :points="source.history" />
    </template>

    <footer class="font-mono text-xs text-dim group-data-stale:text-amber">
      {{ checked }}
    </footer>
  </article>
</template>
