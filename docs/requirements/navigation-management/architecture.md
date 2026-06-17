# OMS Workspace Architecture

## High-Level Flow

```mermaid
flowchart LR
  Operator["运营人员"] --> AdminUI["glb_admin<br/>OMS 管理前端"]
  AdminUI --> OMSAPI["yanfa-oms<br/>/oms-api"]
  OMSAPI --> OMSDB["OMS DB<br/>DEV / test / prod"]
  FeatureFrontend["GlobalGPT features 前台"] --> PublicAPI["GET /oms-api/navigation?type=top|bottom"]
  PublicAPI --> OMSAPI
  OMSAPI --> DeepSeek["DeepSeek V4 Flash<br/>AI parse only"]
```

## Boundaries

`glb_admin` provides the management interface. It should call `/oms-api/navigation/...` and display data returned by `yanfa-oms`.

`yanfa-oms` owns navigation configuration storage, public read API, management API, AI parse API, and AI execute API.

GlobalGPT features frontend reads navigation data from the public query API. It should not call management or AI execute APIs.

DeepSeek is used only by `yanfa-oms`. The API key must stay in backend configuration and must not be exposed to frontend code.

## Security Boundary

Public:

- `GET /oms-api/navigation?type=top`
- `GET /oms-api/navigation?type=bottom`

Authenticated OMS operators only:

- Category create, update, delete
- Item create, update, delete
- AI parse
- AI execute

## Data Ownership

Navigation configuration tables live in the OMS database. SQL should be environment-neutral so it can be applied to DEV, test, and production databases without code changes.
