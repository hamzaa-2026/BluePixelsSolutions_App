# Workflow approvals queue (`POST /api/WorkflowAllocation/pending`)

## Client behavior

[`ApprovalsApi.fetchPendingApprovalsPage`](../lib/src/features/approvals/data/approvals_api.dart) calls **`POST /api/WorkflowAllocation/pending`** on **`AppConfig.apiBaseUrl`** (Customer Finance, default `:9091`). If the response is missing, unparseable, or non-success, the client **falls back** to the legacy client-side merge (`Workflow` + per-`DocumentType` lists) with paging.

## Swagger verification

1. Open [9091 Swagger](http://91.208.122.133:9091/swagger/index.html) and search for **`WorkflowAllocation`**.
2. If **`/api/WorkflowAllocation/pending`** is listed, confirm request body (`CompanyId`, `UserId`, `Skip`, `Take`, optional `BranchId`, `Search`, `DocumentTypes`) and `ResponseObject` shape against [workflow_allocation_pending.openapi.yaml](workflow_allocation_pending.openapi.yaml) or live Swagger.
3. Repo snapshot [`swagger.json`](../swagger.json) may lag production; absence of `pending` there does **not** mean the server lacks it—always trust the **live** Swagger for the environment you ship against.

## Production checklist

- [ ] Live 9091 Swagger shows `pending`.
- [ ] Mobile list uses server paging (`TotalCount` + `Items`) when endpoint returns `fromServerQueue: true`.
- [ ] Approve/reject still uses `POST /api/WorkflowAllocation/add` per Swagger.
