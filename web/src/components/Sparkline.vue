<script setup lang="ts">
import { computed } from 'vue';
import type { MetricPoint } from '../types';

const props = defineProps<{ points: MetricPoint[] }>();

const WIDTH = 240;
const HEIGHT = 44;
const PAD = 3;

const coords = computed(() => {
  if (props.points.length < 2) {
    return [];
  }

  // zero baseline: height is proportional to the window max, so a flat
  // line at the bottom always means zero and cards read consistently
  const values = props.points.map((point) => point.value);
  const max = Math.max(...values) || 1;

  return props.points.map((point, index) => {
    const px = PAD + (index / (props.points.length - 1)) * (WIDTH - PAD * 2);
    const py = PAD + (1 - point.value / max) * (HEIGHT - PAD * 2);

    return [Number(px.toFixed(1)), Number(py.toFixed(1))] as const;
  });
});

const line = computed(() =>
  coords.value.map(([px, py]) => `${px},${py}`).join(' ')
);

const area = computed(() => {
  if (!coords.value.length) {
    return '';
  }

  const first = coords.value[0];
  const last = coords.value[coords.value.length - 1];
  const body = coords.value.map(([px, py]) => `L ${px},${py}`).join(' ');

  return `M ${first[0]},${HEIGHT - PAD} ${body} L ${last[0]},${HEIGHT - PAD} Z`;
});

const last = computed(() => coords.value[coords.value.length - 1]);
</script>

<template>
  <svg
    class="block h-11 w-full"
    :viewBox="`0 0 ${WIDTH} ${HEIGHT}`"
    preserveAspectRatio="none"
    role="img"
    aria-label="Active users trend"
  >
    <template v-if="coords.length">
      <path class="fill-amber/10" :d="area" />
      <polyline
        class="fill-none stroke-amber stroke-[1.5]"
        stroke-linejoin="round"
        stroke-linecap="round"
        :points="line"
      />
      <circle class="fill-amber" :cx="last[0]" :cy="last[1]" r="2.5" />
    </template>

    <line
      v-else
      class="stroke-edge stroke-1"
      stroke-dasharray="3 5"
      :x1="PAD"
      :y1="HEIGHT / 2"
      :x2="WIDTH - PAD"
      :y2="HEIGHT / 2"
    />
  </svg>
</template>
