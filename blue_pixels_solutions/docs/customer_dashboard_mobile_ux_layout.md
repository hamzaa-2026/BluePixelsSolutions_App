# Customer dashboard — approved mobile UX layout (wireframe)

This is the **engineering-approved** layout pattern for mirroring the dense web Customer dashboard on phones. It trades **one-screen density** for **progressive disclosure** (same information, fewer simultaneous panels).

## Screen: Customer home (`Dashboard` tab)

```
┌─────────────────────────────┐
│ AppBar: title + FY/month ▼  │  ← Opens bottom sheet or full-screen picker
├─────────────────────────────┤
│ ◀  [KPI] [KPI] [KPI] [KPI] ▶│  ← Horizontal PageView or ListView horizontal
├─────────────────────────────┤
│ Monthly trend (compact)     │
│ [ fl_chart ~180dp height ]  │
│ [ Legend: max 3 series ]    │  ← “More series” opens modal checklist
├─────────────────────────────┤
│ Recents                     │
│ [ Invoices | Receipts |     │  ← TabBar (2×2 or scrollable tabs)
│   PR Inv | PR Pay ]         │
├─────────────────────────────┤
│ List (5–10 rows)            │  ← DataTable replacement: ListTile + amount
│ ...                         │
│ [ See all → ]               │  → Full-screen searchable list (same API, paged)
└─────────────────────────────┘
│ BottomNav: Home | …        │
└─────────────────────────────┘
```

## Navigation (replacing web left sidebar)

- **Modules** remain in the **drawer** and **main menu** (existing [`dashboard_drawer.dart`](../lib/src/features/dashboard/presentation/dashboard_drawer.dart) / main menu flow)—**not** duplicated as a second sidebar on this screen.
- Tapping a **KPI card** (optional P2) navigates to a **pre-filtered list** when backend supports it.

## Chart behavior

- Default height **160–220dp**; tap **“Expand”** for full-screen landscape chart (optional).
- If more than **three** series, show top three by magnitude and hide others behind **“Series…”** sheet.

## Tables → lists

- Replace wide HTML tables with **ListTile**: leading icon by doc type, title = code/reference, subtitle = date, trailing = amount.
- **Pull-to-refresh** reloads dashboard payload.

## Empty / error states

- Match existing dashboard patterns: inline error card + retry; empty state explains missing **company** or **token**.

## Relation to v1 scope

P0 implements **AppBar + KPI scroller + first Recents tab**; P1 adds **chart + remaining tabs**; see [customer_dashboard_mobile_v1_scope.md](customer_dashboard_mobile_v1_scope.md).
