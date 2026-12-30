<script setup lang="ts">
import { onMounted, ref } from "vue";
import type { HealthResponse } from "@owcpit/shared";
import { getHealth } from "./services/api";
import logoUrl from "../../../assets/images/OWCPIT-logo.png";

const apiStatus = ref<"checking" | "online" | "offline">("checking");
const health = ref<HealthResponse | null>(null);

onMounted(async () => {
  try {
    health.value = await getHealth();
    apiStatus.value = "online";
  } catch (error) {
    console.error("Could not connect to the OWCPiT API.", error);
    apiStatus.value = "offline";
  }
});
</script>

<template>
  <main class="page">
    <section class="card" aria-labelledby="title">
      <img class="logo" :src="logoUrl" alt="OWCPiT" />
      <p class="eyebrow">Overwatch Competitive Pi Tracker</p>
      <h1 id="title">Your competitive journey starts here.</h1>
      <p class="description">
        The OWCPiT base is ready. The next step is to build your match history
        and track your progress.
      </p>
      <p class="api-status" aria-live="polite">
        <span class="status-dot" :class="`status-${apiStatus}`"></span>
        <template v-if="apiStatus === 'checking'">Connecting to API...</template>
        <template v-else-if="apiStatus === 'online'">
          API connected ({{ health?.status }})
        </template>
        <template v-else>API unavailable. Please check the server.</template>
      </p>
    </section>
  </main>
</template>
