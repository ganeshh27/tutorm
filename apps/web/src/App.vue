<script setup lang="ts">
import { ref } from 'vue';
import Button from 'primevue/button';
import Card from 'primevue/card';
import Tag from 'primevue/tag';

const apiStatus = ref<'checking' | 'online' | 'offline'>('checking');
const apiBaseUrl = import.meta.env.VITE_API_BASE_URL ?? 'http://localhost:3000/api/v1';

async function checkApi(): Promise<void> {
  apiStatus.value = 'checking';
  try {
    const response = await fetch(`${apiBaseUrl}/health/live`);
    apiStatus.value = response.ok ? 'online' : 'offline';
  } catch {
    apiStatus.value = 'offline';
  }
}

void checkApi();
</script>

<template>
  <main class="min-h-screen bg-slate-50 text-slate-900">
    <header class="border-b border-slate-200 bg-white">
      <div class="mx-auto flex max-w-6xl items-center justify-between px-6 py-4">
        <div class="flex items-center gap-3">
          <div class="grid h-10 w-10 place-items-center rounded-xl bg-indigo-600 text-lg font-bold text-white">T</div>
          <div>
            <p class="text-lg font-semibold tracking-tight">Tutorm</p>
            <p class="text-xs text-slate-500">Institute operating system</p>
          </div>
        </div>
        <Tag value="Foundation build" severity="info" />
      </div>
    </header>

    <section class="mx-auto grid max-w-6xl gap-10 px-6 py-16 lg:grid-cols-[1.2fr_0.8fr] lg:items-center">
      <div>
        <p class="mb-3 text-sm font-semibold uppercase tracking-[0.18em] text-indigo-600">Built for growing institutes</p>
        <h1 class="max-w-2xl text-4xl font-semibold leading-tight tracking-tight sm:text-5xl">
          One platform to run your entire coaching institute.
        </h1>
        <p class="mt-5 max-w-xl text-lg leading-8 text-slate-600">
          Admissions, students, academics, fees and learning will come together in one secure, multi-tenant workspace.
        </p>
        <div class="mt-8 flex flex-wrap items-center gap-3">
          <Button label="Check API connection" icon="pi pi-refresh" @click="checkApi" />
          <span class="text-sm text-slate-500">Foundation milestone</span>
        </div>
      </div>

      <Card class="border border-slate-200 shadow-sm">
        <template #title>Development environment</template>
        <template #subtitle>Local service connectivity</template>
        <template #content>
          <div class="flex items-center justify-between border-b border-slate-100 py-4">
            <span class="text-sm text-slate-600">API liveness</span>
            <Tag
              :value="apiStatus === 'checking' ? 'Checking' : apiStatus === 'online' ? 'Online' : 'Offline'"
              :severity="apiStatus === 'online' ? 'success' : apiStatus === 'offline' ? 'danger' : 'warn'"
            />
          </div>
          <p class="mt-4 text-sm leading-6 text-slate-500">
            This is the application shell. Authentication, institute onboarding and operational modules will be delivered in subsequent milestones.
          </p>
        </template>
      </Card>
    </section>

    <footer class="mx-auto max-w-6xl px-6 pb-8 text-xs text-slate-400">
      Tutorm · SaaS foundation · Do not use with production data yet
    </footer>
  </main>
</template>
