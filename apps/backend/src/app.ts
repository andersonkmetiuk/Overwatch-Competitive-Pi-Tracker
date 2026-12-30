import express from "express";
import type { HealthResponse } from "@owcpit/shared";

const app = express();

app.use(express.json());

app.get("/api/health", (_request, response) => {
  const health: HealthResponse = { status: "ok" };
  response.json(health);
});

export default app;
