# SGFIDM — Agent notes

Sistema de Gestión de Finanzas e Inventario Dirigido a Microempresarios. Status: en desarrollo.

## Repo layout

- `Frontend/PWA` — the only codebase: Angular 22.3 PWA (standalone app, SCSS, component prefix `sgfidm`). **All commands below run in this folder.**
- `Backend/` — empty placeholder (README only). No backend exists to run or connect to yet.
- `Docs/` — mostly empty placeholder folders.

## Setup

- Node 24 (CI uses `actions/setup-node` with `node-version: '24'`). Local verified: v24.22.1 / npm 11.19.1.
- `npm ci` — CI installs with `npm ci` and the committed `package-lock.json`. Prefer `npm ci` over `npm install`.

## Verification commands (run in `Frontend/PWA`)

- `npm start` — dev server (`ng serve`).
- `npm run build` — production build (default config). Output: `dist/sgfidm-pwa/browser/`.
- `npm run build -- --configuration=development` — dev build (source maps, no optimization). This is what CI runs before tests.
- `npm test -- --watch=false` — full suite: 118 files / 591 tests, vitest-based via Angular's unit-test builder. **`--watch=false` is required** — without it `ng test` stays in watch mode and hangs.
- Type checking happens inside `npm run build`; there is no separate `typecheck` script.
- No lint script and no pre-commit hooks. `prettier` is a dev dependency; format manually with `npx prettier --write` if desired.
- Running a single focused test: not supported by `ng test` here; run the whole suite with `npm test -- --watch=false`.

## Conventions

- Branch names CI/CD triggers on: `feature/*`, `fix/*`, `ci/*` (plus `develop`/`main` for PRs). Push to `main` triggers CD: `ng build --configuration=production` deploys to GitHub Pages from `dist/sgfidm-pwa/browser`.
- Data layer: mocks on by default (`environment.useMockData: true`; mock repositories bound in `app.config.ts`). Frontend builds and tests without any backend. To use the real API, change bindings in `app.config.ts` (API base: `http://localhost:3000/api`).
- Environments: `environment.ts` (default/dev with mocks), `environment.prod.ts`, `environment.mock.ts`. The app imports `environment` directly — `angular.json` has no `fileReplacements`.

## What to avoid

- Don't run `npm test` without `--watch=false`.
- Don't add API client code or expect `Backend/` — it is empty.
- Don't commit `MEMORY.md` or `.env` (both are gitignored).
