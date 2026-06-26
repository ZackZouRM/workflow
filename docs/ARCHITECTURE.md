# OMS Architecture

This file describes the active workspace boundaries. Requirement-specific diagrams and impact notes belong in `docs/requirements/<slug>/architecture.md`.

## Active Repositories

```mermaid
flowchart LR
  AdminUser["OMS operator"] --> AdminUI["glb_admin"]
  AdminUI --> OMSAPI["yanfa-oms / oms-api"]
  Visitor["GlobalGPT visitor/user"] --> Site["glb_site"]
  Site --> FeatureAPI["yanfa-feature-api"]
  Site --> OMSPublic["yanfa-oms public config APIs"]
  FeatureAPI --> AIAPI["yanfa-ai-api or provider adapters"]
  OMSAPI --> OMSDB["OMS DB"]
  FeatureAPI --> YanfaDB["yanfa DB"]
```

## Repository Responsibilities

`glb_admin` owns OMS operator UI. It should not store provider keys or directly call AI providers.

`glb_site` owns GlobalGPT public pages, user-facing tools, SEO/SSR behavior, authentication entry points, browser cookie behavior, and static frontend bundle delivery.

`yanfa-oms` owns OMS management APIs, system configuration, menus/permissions, OMS database writes, and public configuration APIs under `/oms-api` when a frontend page needs OMS-managed configuration.

`yanfa-feature-api` owns public feature execution APIs and feature-tool runtime behavior.

`yanfa-ai-api` owns shared AI platform capabilities when a requirement explicitly uses that platform boundary.

## Workspace Policy

The five repositories above are the active shared codebase. New requirements use these repositories by default.

Parallel or experimental code copies are allowed only when requested and should live under `workspaces/<requirement-slug>/`. Completed or old workspaces should be moved under `archive/workspaces/`.

## Environment Boundary

The workspace commonly touches DEV, test, and production environments. Credentials may be stored only in `.local/ENVIRONMENT_ACCESS.md`, which is local-only and must not be committed.

Any shared environment mutation requires explicit confirmation.
