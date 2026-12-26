---
name: kakeibo-architecture
description: >-
  Project-specific architecture, stack boundaries, database integration, financial
  integrity, and security rules for the Kakeibo Flutter and Supabase app. Use when
  implementing or refactoring features, state management, repositories, routing,
  models, or financial logic in this repository.
---

# Kakeibo Architecture & Domain Rules

Follow these conventions instead of generic `ChangeNotifier`/`provider`/`get_it` MVVM templates.

## 1. Architecture & Folder Structure

Use a feature-first layout combined with the Repository Pattern:

```text
lib/
├── core/
│   ├── config/        # Environment-driven config (e.g., supabase_config.dart)
│   ├── constants/
│   ├── exceptions/
│   ├── extensions/
│   ├── router/
│   ├── theme/
│   └── utils/
├── features/
│   └── <feature>/
│       ├── data/          # Data sources, DTOs, repository implementations
│       ├── domain/        # Domain models, repository interfaces, financial logic
│       └── presentation/  # Screens, widgets, Riverpod controllers/providers
└── main.dart
```

## 2. Stack Boundaries

- **State management & DI:** Use **Riverpod**. Do not introduce `ChangeNotifier`, `provider`, or `get_it`.
- **Navigation:** Use **GoRouter** with `MaterialApp.router`.
- **UI kit:** Use `package:material_ui/material_ui.dart` (consistent with `lib/main.dart`).
- **Data access:** Isolate all Supabase calls inside repositories using `SupabaseConfig.client` (`lib/core/config/supabase_config.dart`). UI widgets must never query Supabase directly.
- **Business logic:** Keep financial calculations and validation out of widgets in testable domain code.

## 3. Database, RPCs & Reporting Views

Consult `docs/database/erd.md` and `PROJECT_CONTEXT.md` before changing models or queries.

- **Schema changes:** Author all changes as SQL migrations under `supabase/migrations/` via the Supabase CLI. Do not mutate the remote schema ad hoc.
- **Atomic RPCs:** Reuse the deployed PostgreSQL functions instead of re-implementing multi-step balance mutations client-side:
  - `get_account_balance(p_account_id)`
  - `create_credit_card(...)`
  - `adjust_account_balance(...)`
- **Reporting views (`security_invoker = true`):** Prefer querying existing views over duplicating aggregation logic on the client:
  - `v_account_balances`
  - `v_credit_card_summaries`
  - `v_budget_progress`
  - `v_monthly_cashflow`
  - `v_category_monthly_spending`
  - `v_investment_portfolio`

## 4. Financial Integrity & Security Rules

- **Numeric precision:** Database columns use exact PostgreSQL `NUMERIC` types—`NUMERIC(20,4)` for money, balances, and stock lots; `NUMERIC(20,10)` for exchange rates; `NUMERIC(24,8)` for investment quantities. Avoid floating-point rounding drift in financial calculations.
- **Transactions:** Keep `amount > 0` for all four transaction types (`income`, `expense`, `transfer`, `adjustment`). Use `adjustment_direction` (`increase` | `decrease`) for adjustments and `transfer_amount` for cross-currency transfers.
- **Credit cards (positive-debt convention):** `opening_balance` and current balance represent outstanding debt owed (`>= 0`). Compute `available_credit = credit_limit - current_outstanding_balance`, and subtract credit card balance when computing net worth.
- **No double counting:** Transfers between accounts and credit card repayments must never be counted as income or expense. Preserve original transaction currency, amount, and historical exchange rates.
- **Credentials & RLS:** Never hardcode credentials or ship `service_role` / `sb_secret_*` keys in Flutter. Run with `--dart-define-from-file=.env.json` using the publishable key (`sb_publishable_*`), and rely on PostgreSQL RLS.
- **MVP constraints:** No direct bank APIs, no local-only storage, no self-hosted Supabase, no investment goals or target allocations, and do not force every category to have a budget (`budget_enabled` controls optional budgeting).

## 5. Verification Workflow

After code changes, run:

```powershell
flutter analyze
flutter test
```

Run the app against Supabase Cloud with:

```powershell
flutter run --dart-define-from-file=.env.json
```
