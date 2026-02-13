<!-- .github/copilot-instructions.md - concise, repo-specific guidance for AI coding agents -->
# Copilot instructions for contributors and coding agents

Purpose: Help AI coding agents become productive quickly in this Vite+React+TypeScript project.

- **Big picture**: This is a Vite + React + TypeScript single-page app scaffolded with shadcn-ui and Tailwind. UI components live under `src` (alias `@`). The dev server runs on port 8080 and uses `lovable-tagger` in development to annotate components.

- **Key files**:
  - [package.json](package.json): run scripts (`dev`, `build`, `preview`, `lint`).
  - [vite.config.ts](vite.config.ts): dev server config (host `::`, port `8080`), plugin `lovable-tagger` enabled in `development`, and alias `@` -> `./src`.
  - [tailwind.config.ts](tailwind.config.ts): content paths include `./src`, `./pages`, `./components`, and uses `tailwindcss-animate` plugin.

- **How to run / build**:
  - Install: `npm i`
  - Dev (fast feedback): `npm run dev` (dev server on port 8080). Use `http://localhost:8080` or the host network as configured.
  - Build for production: `npm run build`
  - Preview build: `npm run preview`
  - Lint: `npm run lint`

- **Project conventions & patterns**:
  - Imports use alias `@` -> import components as `import X from "@/components/X"` (see [vite.config.ts](vite.config.ts#L12)).
  - UI library patterns: shadcn-ui + Radix primitives are used extensively (look for `@radix-ui/*` in `package.json`). Follow existing component structure under `src/components`.
  - State & data fetching: code uses `@tanstack/react-query`. Prefer using query hooks and follow existing hooks patterns.
  - Forms: `react-hook-form` + `@hookform/resolvers` is used—look for existing validators using `zod`.

- **Integration points & external services**:
  - `@supabase/supabase-js`: Supabase client likely used for backend storage/auth. Search `supabase` or `SUPABASE_` env variables.
  - `langchain` / `@langchain/core`: LLM workflows present; be cautious with secrets and environment variables.
  - `lovable-tagger` plugin: only active in dev mode. Avoid making changes that assume it runs in production.

- **Testing & debug notes**:
  - `playwright` is in `devDependencies` but no test folder is present by default; if adding tests, follow Playwright conventions and add to `package.json`.
  - Dev server binding (`host: '::'`) allows network access—use `localhost:8080` or container host mapping when reproducing issues.

- **What to look out for when editing**:
  - Tailwind content paths include multiple root folders; when adding new TSX locations, ensure `tailwind.config.ts` `content` includes them so styles purge correctly.
  - Keep alias imports (`@/...`) consistent—don't mix relative deep paths across components.
  - When introducing new services, add environment variable names to README or `.env.example` (none currently in repo).

- **Examples**:
  - Dev server command: `npm run dev` (see [package.json](package.json#L9)).
  - Alias import example: `import Button from "@/components/ui/button"` (use `@/` prefix).

If anything in this file seems incomplete or you want examples for a specific area (routes, API clients, or tests), tell me which files to inspect and I will expand the instructions.
