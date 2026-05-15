# Backend: merged pending approvals queue

The Flutter app calls **`POST /api/WorkflowAllocation/pending`** (Finance API, e.g. `:9091`) when implemented. Until then it automatically falls back to the existing client aggregation (`Workflow` + per-`DocumentType` `getbycompanyid`).

## Contract

See [workflow_allocation_pending.openapi.yaml](workflow_allocation_pending.openapi.yaml) for the request/response schema to publish on [Swagger UI](http://91.208.122.133:9091/swagger/index.html).

## Implementation notes

- **Authorization**: enforce the same rules as today’s workflow actions (user/role/branch) server-side.
- **Paging**: return `TotalCount` for the full filtered set; `Items` is the current page.
- **Row shape**: each item must include `DocumentType`, `DocumentId`, current state, and `AvailableActions` so the mobile client can keep using **`POST /api/WorkflowAllocation/add`** without change.
- **Optional**: `TransactionSummary` map for richer list rows without an extra round-trip.

## Smoke checklist (after deploy)

1. Open Approvals in the app; confirm list loads (queue or fallback).
2. Open a row → workflow actions visible → submit approve/reject.
3. Confirm **`POST /api/WorkflowAllocation/add`** succeeds and history refreshes.
4. With queue enabled: change page (scroll load more) and apply a `DocumentTypes` filter.
