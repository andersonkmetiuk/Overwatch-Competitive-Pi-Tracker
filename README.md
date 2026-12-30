# Overwatch Competitive Pi Tracker (OWCPiT)

![OWCPiT logo](assets/images/OWCPIT-logo.png)

OWCPiT is a self-hosted web application for recording Overwatch competitive matches, tracking rank progression, and exploring personal performance over time. It is designed for low-resource hardware while remaining portable to other ARM64 and AMD64 systems.

> **Project status:** Early development. The repository currently contains the initial frontend, backend health endpoint, shared TypeScript package, and development tooling. Match tracking, rank history, catalogs, persistent database storage, and production deployment are planned, not implemented yet.

## Planned features

- Manually record competitive matches and browse match history.
- Track rank snapshots and progression.
- Explore win rates and statistics by season, mode, role, hero, map, and time.
- Keep shared game reference catalogs separate from personal match and rank data.
- Export personal data as CSV or JSON.
- Back up and restore the local database.

## Technology stack

The table distinguishes the current scaffold from the planned application stack. Planned packages will be introduced as the related features are implemented.

| Area                          | Technology and packages                                     | Status           |
| ----------------------------- | ----------------------------------------------------------- | ---------------- |
| Frontend                      | Vue 3, TypeScript, Vite                                     | Initial scaffold |
| Frontend state and navigation | Pinia, Vue Router                                           | Planned          |
| Charts                        | Apache ECharts, Vue ECharts                                 | Planned          |
| Backend API                   | Node.js LTS, Express, TypeScript                            | Initial scaffold |
| Validation and logging        | Zod, Pino                                                   | Planned          |
| Database                      | SQLite, Drizzle ORM, `better-sqlite3`                       | Planned          |
| Shared code                   | npm Workspaces, shared TypeScript package                   | Initial scaffold |
| Testing and code quality      | Vitest, Supertest, ESLint, Prettier                         | Initial tooling  |
| Containers and deployment     | Docker, Docker Compose, Caddy                               | Planned          |
| Private access and automation | Tailscale, GitHub Actions, GitHub Container Registry (GHCR) | Planned          |

## Architecture and data

OWCPiT is planned as a **modular monolith**, not a collection of microservices. The Vue frontend will communicate with the Express backend through a REST API; browser code will never connect directly to SQLite.

- **Shared reference data:** version-controlled JSON catalogs for heroes, maps, modes, seasons, ranks, and competitive map pools.
- **Personal data:** match records, rank snapshots, and preferences stored locally in SQLite.
- **Database access:** SQLite stays on the application host and is accessed only by the backend. It is not exposed as a network service.
- **Deployment storage:** the production database and backups will live on persistent host storage outside the application containers, so application updates do not erase user data.

## Repository layout

```text
apps/
  backend/       Express API
  frontend/      Vue web application
packages/
  shared/        Shared TypeScript types
database/        Planned catalogs, schemas, migrations, and seeds
infra/           Planned Docker Compose and Caddy configuration
server-setup/    Orange Pi host setup script
assets/images/   Project artwork
```

## Development

### Requirements

- Node.js 22 or newer
- npm

### Start the applications

From the repository root:

```bash
npm install
npm run dev
```

The frontend is available at `http://localhost:5173` and the backend API at `http://localhost:3000`. Vite proxies frontend `/api` requests to the backend. The initial `GET /api/health` endpoint checks API connectivity.

### Common commands

```bash
npm test
npm run lint
npm run format:check
npm run build
```

Local environment files, SQLite databases, and backups are excluded by `.gitignore`. Do not commit secrets or personal competitive data.

## Deployment target

The first target host is an Orange Pi Zero 3. The application is intended to remain hardware-independent, with container images targeting both `linux/arm64` and `linux/amd64`.

| Component        | Initial target     |
| ---------------- | ------------------ |
| Device           | Orange Pi Zero 3   |
| Operating system | Ubuntu 22.04.5 LTS |
| Architecture     | ARM64 (`aarch64`)  |
| Processor        | Allwinner H618     |
| Memory           | 4 GB LPDDR4        |

The `server-setup/setup-owcpit.sh` script prepares a compatible Orange Pi host. It installs system utilities, Docker Engine and plugins, the SQLite CLI, and Tailscale; it does **not** install the application or its Node.js dependencies. Run it on the target host:

```bash
bash server-setup/setup-owcpit.sh
```

Reconnect after setup so Docker group membership takes effect, then authenticate Tailscale:

```bash
sudo tailscale up
```

Production deployment with Docker Compose and Caddy, persistent database storage, automated backups, and CI/CD is part of the roadmap. Tailscale is intended for private access; do not expose SSH publicly.
