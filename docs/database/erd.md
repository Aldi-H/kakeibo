# Kakeibo Database ERD & Architecture Guide

**Backend:** Supabase Cloud (`kakeibo_db`, PostgreSQL 17)  
**Spec Source:** `PROJECT_CONTEXT.md` Section 10 (`## 10 Database`)  
**Migrations:** [`supabase/migrations/`](../../supabase/migrations/)

## Entity-Relationship Diagram

```mermaid
erDiagram
    AUTH_USERS ||--|| PROFILES : "1:1 profile"
    CURRENCIES ||--o{ PROFILES : "base_currency"
    CURRENCIES ||--o{ EXCHANGE_RATES : "base/quote currency"

    PROFILES ||--o{ ACCOUNTS : "owns"
    CURRENCIES ||--o{ ACCOUNTS : "currency_code"
    ACCOUNTS ||--o| CREDIT_CARDS : "1:0..1 if credit_card"

    PROFILES ||--o{ CATEGORIES : "owns"
    CATEGORIES ||--o{ CATEGORIES : "parent_id (hierarchy)"
    PROFILES ||--o{ BUDGETS : "owns"
    CATEGORIES ||--o{ BUDGETS : "budget_enabled expense"
    CURRENCIES ||--o{ BUDGETS : "currency_code"

    PROFILES ||--o{ TRANSACTIONS : "owns"
    ACCOUNTS ||--o{ TRANSACTIONS : "account_id (primary)"
    ACCOUNTS ||--o{ TRANSACTIONS : "transfer_account_id"
    CATEGORIES ||--o{ TRANSACTIONS : "income/expense only"
    CURRENCIES ||--o{ TRANSACTIONS : "currency_code"

    TRANSACTIONS ||--o| CREDIT_CARD_TRANSACTIONS : "1:0..1 CC purchase metadata"
    CREDIT_CARDS ||--o{ CREDIT_CARD_TRANSACTIONS : "credit_card_id"

    PROFILES ||--o{ INVESTMENTS : "owns"
    INVESTMENTS ||--o{ INVESTMENT_HOLDINGS : "1:N holdings"
    CURRENCIES ||--o{ INVESTMENT_HOLDINGS : "currency_code"

    PROFILES {
        uuid id PK "FK -> auth.users.id"
        varchar full_name "NULL"
        varchar base_currency FK "default IDR"
        timestamptz created_at
        timestamptz updated_at
    }

    CURRENCIES {
        varchar code PK "IDR, JPY, USD, SGD, MYR"
        varchar name
        varchar symbol
        smallint decimal_places
    }

    EXCHANGE_RATES {
        uuid id PK
        varchar base_currency FK
        varchar quote_currency FK "default IDR"
        numeric rate "NUMERIC(20,10) > 0"
        timestamptz effective_at
        timestamptz created_at
    }

    ACCOUNTS {
        uuid id PK
        uuid user_id FK "-> profiles.id"
        varchar name "unique per user"
        varchar account_type "bank | cash | credit_card"
        varchar currency_code FK
        numeric opening_balance "NUMERIC(20,4)"
        boolean is_active
        timestamptz created_at
        timestamptz updated_at
    }

    CREDIT_CARDS {
        uuid id PK
        uuid account_id FK "UNIQUE -> accounts.id"
        numeric credit_limit "NUMERIC(20,4) >= 0"
        smallint billing_day "1..31"
        smallint due_day "1..31"
        timestamptz created_at
        timestamptz updated_at
    }

    CATEGORIES {
        uuid id PK
        uuid user_id FK "-> profiles.id"
        uuid parent_id FK "NULL -> categories.id"
        varchar name
        varchar category_type "income | expense"
        boolean budget_enabled
        timestamptz created_at
        timestamptz updated_at
    }

    TRANSACTIONS {
        uuid id PK
        uuid user_id FK "-> profiles.id"
        uuid account_id FK
        uuid category_id FK "income/expense only"
        uuid transfer_account_id FK "transfer only"
        varchar type "income | expense | transfer | adjustment"
        numeric amount "NUMERIC(20,4) > 0"
        numeric transfer_amount "addition: destination amount"
        varchar adjustment_direction "addition: increase | decrease"
        varchar currency_code FK
        numeric exchange_rate "NUMERIC(20,10)"
        numeric base_amount "NUMERIC(20,4)"
        date transaction_date
        text description
        text notes
        timestamptz created_at
        timestamptz updated_at
    }

    CREDIT_CARD_TRANSACTIONS {
        uuid id PK
        uuid transaction_id FK "UNIQUE -> transactions.id"
        uuid credit_card_id FK "-> credit_cards.id"
        smallint installment_count ">= 1"
        timestamptz created_at
    }

    BUDGETS {
        uuid id PK
        uuid user_id FK "-> profiles.id"
        uuid category_id FK "expense & budget_enabled"
        numeric amount "NUMERIC(20,4) > 0"
        varchar currency_code FK "default IDR"
        date period_start
        date period_end
        timestamptz created_at
        timestamptz updated_at
    }

    INVESTMENTS {
        uuid id PK
        uuid user_id FK "-> profiles.id"
        varchar name
        varchar asset_type "stock | mutual_fund | bond | other"
        varchar ticker "NULL"
        timestamptz created_at
        timestamptz updated_at
    }

    INVESTMENT_HOLDINGS {
        uuid id PK
        uuid investment_id FK "-> investments.id"
        numeric quantity "NUMERIC(24,8)"
        numeric lots "NUMERIC(20,4)"
        numeric current_value "NUMERIC(20,4)"
        varchar currency_code FK "default IDR"
        timestamptz updated_at
    }
```

## Approved Schema Adjustments vs. Base Section 10 Spec

Two targeted columns were added to `public.transactions` while preserving positive `amount > 0` and the exact 4 transaction types (`income`, `expense`, `transfer`, `adjustment`):

1. **`adjustment_direction VARCHAR(10)`** (`'increase' | 'decrease'`, required iff `type = 'adjustment'`) — lets balance adjustments keep strictly positive `amount` while clearly distinguishing upward vs. downward adjustments.
2. **`transfer_amount NUMERIC(20, 4)`** (`> 0`, required iff `type = 'transfer'`) — auto-defaults to `amount` for same-currency transfers and stores the exact destination-currency amount for cross-currency transfers (e.g., IDR → USD/JPY).

Optional future tables listed in Section 10.6 (`transaction_attachments`, `transaction_imports`, `account_balance_snapshots`, `investment_transactions`, `audit_logs`) are intentionally **not** created in the MVP schema.

## Numeric Precision & Balance Conventions

All financial values use exact PostgreSQL `NUMERIC` types — never floating-point:

| Data Type | PostgreSQL Type | Usage |
|---|---|---|
| Monetary amounts & balances | `NUMERIC(20, 4)` | Account balances, transactions, budgets, credit limits, investment values, lots |
| Exchange rates | `NUMERIC(20, 10)` | Historical FX rates and transaction conversion rates |
| Investment unit quantities | `NUMERIC(24, 8)` | Shares/units without forced rounding |

### Credit Card Sign Convention (Positive Debt)

- **Bank & Cash accounts:** Positive balance represents assets (e.g., `10000000.0000` = Rp 10,000,000).
- **Credit Card accounts:** Positive balance represents **outstanding liability owed** (e.g., `1500000.0000` = Rp 1,500,000 owed).
  - `opening_balance` = initial outstanding debt
  - `current_outstanding_balance` = `opening_balance + expenses + transfers_out - transfers_in(repayments) - income(refunds) + adjustment_increase - adjustment_decrease`
  - `available_credit` = `credit_limit - current_outstanding_balance`
  - Net worth contribution = `+current_balance` for `bank`/`cash`, `-current_balance` for `credit_card`

Balances are computed deterministically from `opening_balance + transactions` via `get_account_balance()` and `v_account_balances` so edits and deletions never leave stale balances.

## Tables Overview

| # | Table | Purpose |
|---|---|---|
| 1 | `currencies` | Master currencies (`IDR`, `JPY`, `USD`, `SGD`, `MYR`) |
| 2 | `profiles` | User profile & base currency (`1:1` with `auth.users`) |
| 3 | `exchange_rates` | Historical FX rates (`SELECT`-only for authenticated users; writes via `service_role`/jobs) |
| 4 | `accounts` | Bank, cash, and credit card accounts |
| 5 | `credit_cards` | Credit limit, billing day, due day (`1:0..1` with `accounts`) |
| 6 | `categories` | Income/expense categories with optional hierarchy (`parent_id`) and `budget_enabled` flag |
| 7 | `transactions` | Core ledger (`income`, `expense`, `transfer`, `adjustment`) |
| 8 | `credit_card_transactions` | Optional installment metadata for credit card `expense` transactions |
| 9 | `budgets` | Optional, non-overlapping budgets (`EXCLUDE USING gist`) for `budget_enabled` expense categories |
| 10 | `investments` | Manually tracked investment instruments (`stock`, `mutual_fund`, `bond`, `other`) |
| 11 | `investment_holdings` | Quantities, stock lots, and current manual valuation |

## Integrity Triggers & Helper RPCs

### Triggers (`20261225183100_create_integrity_functions_and_triggers.sql`)

- **`on_auth_user_created` → `handle_new_user()`**: Auto-creates `profiles` (`base_currency = 'IDR'`) and seeds 17 default categories (`Public Transportation`, `Parking`, `Gundam / Gunpla`, `Books`, and all income categories default to `budget_enabled = false`).
- **`trg_credit_cards_validate_account`**: Ensures `credit_cards.account_id` has `account_type = 'credit_card'`.
- **`trg_categories_validate_hierarchy`**: Ensures `parent_id` belongs to the same user, matches `category_type`, and cannot create a cycle.
- **`trg_budgets_validate_category`**: Ensures budgeted category belongs to the user, is `'expense'`, and has `budget_enabled = true`.
- **`trg_transactions_validate_integrity`**:
  - Enforces transaction currency matches source account currency.
  - Defaults base-currency `exchange_rate = 1` and `base_amount = amount`; auto-looks up latest `exchange_rates` row for foreign currency when `exchange_rate` is omitted.
  - Enforces `category.category_type = transaction.type` for `income`/`expense`.
  - Enforces transfer destination ownership and `transfer_amount` rules (auto-defaults for same-currency; required for cross-currency).
- **`trg_credit_card_transactions_validate`**: Ensures `credit_card_transactions` attaches only to an `'expense'` transaction on the matching user's credit card account.

### Atomic Helper RPCs

| Function | Behavior |
|---|---|
| `get_account_balance(p_account_id)` | Returns current asset balance (`bank`/`cash`) or positive outstanding debt (`credit_card`) |
| `create_credit_card(...)` | Atomically creates `accounts` (`account_type = 'credit_card'`, positive `opening_balance`) and `credit_cards`; returns `credit_cards.id` |
| `adjust_account_balance(...)` | Locks account row, computes delta against target balance, and inserts a positive-amount `'adjustment'` transaction with `adjustment_direction` |

## Row Level Security (RLS) & Reporting Views

- RLS is enabled on **all 11 tables**; `PUBLIC` and `anon` have zero privileges.
- All policies target `TO authenticated` with InitPlan-optimized `(select auth.uid())`.
- `currencies` and `exchange_rates` are `SELECT`-only for `authenticated`.
- Indirect ownership is enforced via `EXISTS` policies on `credit_cards` (via `accounts.user_id`), `credit_card_transactions` (via BOTH `transactions.user_id` AND `accounts.user_id`), and `investment_holdings` (via `investments.user_id`).
- Composite tenant-safe foreign keys (`(id, user_id)`) prevent cross-user references in `categories`, `transactions`, and `budgets`.

### Reporting Views (`WITH (security_invoker = true)`)

| View | Purpose |
|---|---|
| `v_account_balances` | Derived balance, `signed_net_worth_balance`, latest FX rate, and base-currency equivalents |
| `v_credit_card_summaries` | Credit limit, initial/current outstanding balance, available credit, and utilization % |
| `v_budget_progress` | Budget amount vs actual confirmed expense spending in `[period_start, period_end]`, remaining, utilization % |
| `v_monthly_cashflow` | Monthly income, expense, and net cashflow in base currency (excludes transfers and adjustments) |
| `v_category_monthly_spending` | Monthly expenses grouped by category in base currency |
| `v_investment_portfolio` | Holdings with quantities, lots, latest FX rate, and estimated base-currency valuation |

## Supabase CLI Workflow

```powershell
# Preview migrations against linked remote project
supabase db push --remote --dry-run

# Apply pending migrations
supabase db push --remote

# Verify migration history
supabase migration list --remote

# Run security/performance advisors and lint
supabase db advisors --remote
supabase db lint --remote
```

## Flutter Environment Setup

Copy `env.example.json` to `.env.json` (gitignored) and populate with your project URL and **publishable key** (`sb_publishable_...`). Never place `service_role` or `sb_secret_` keys in Flutter or `.env.json`.

```powershell
flutter run --dart-define-from-file=.env.json
```
