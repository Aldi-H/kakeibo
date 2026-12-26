# Kakeibo — Project Context & Development Specification

## 1. Project Overview

**Project Name:** Kakeibo (家計簿)  
**Project Type:** Personal Finance Management Application  
**Primary Platform:** Android (mobile-first)  
**Development Environment:** Windows 11  
**Primary Language:** Dart  
**Architecture:** Feature-first architecture + Repository Pattern

### Project Vision

Kakeibo is a personal finance management application designed to centralize and monitor personal financial activities.

The application is more than a basic expense tracker. It should provide a comprehensive overview of:

- Multiple bank accounts and cash balances.
- Income and expense transactions.
- Monthly budgets and spending habits.
- Credit card balances and liabilities.
- Investment portfolios.
- Multiple currencies.
- Financial reports and historical records.

### Core Principles

1. Cloud-based data storage, not local-device-only storage.
2. No direct bank API integrations.
3. Financial data is primarily entered and maintained manually.
4. Mobile-first application development.
5. Modular and maintainable architecture.
6. Minimize infrastructure and hosting costs.
7. Prioritize correctness of financial calculations and data integrity.

---

## 2. Technology Stack

| Layer | Technology | Purpose |
| --- | --- | --- |
| Mobile frontend | Flutter | Cross-platform mobile application |
| Programming language | Dart | Application development |
| State management | Riverpod | State and dependency management |
| Navigation | GoRouter | Application routing |
| Backend | Supabase Cloud | Backend services |
| Database | PostgreSQL | Financial data storage |
| Authentication | Supabase Auth | User authentication |
| Authorization | PostgreSQL RLS | Database access security |
| SDK | Supabase Flutter | Flutter-Supabase integration |
| Database migrations | Supabase CLI | Schema and migration management |
| Version control | Git + GitHub | Source control |
| IDE | VS Code | Development environment |
| OS | Windows 11 | Primary development environment |
| Android tooling | Android Studio | Android SDK and emulator |

### Infrastructure Decisions

- Use Supabase Cloud, not self-hosted Supabase.
- Use Supabase free tier initially where practical.
- Docker is NOT required to connect Flutter to Supabase Cloud.
- Docker Desktop is optional for future local Supabase development.
- Supabase CLI is used for project initialization, cloud linking, migrations, and database management.
- Do not introduce unnecessary backend infrastructure.

---

## 3. Core Application Modules

### 3.1 Dashboard

Provide a centralized financial overview.

Features:

- Total financial balance.
- Total income and expenses.
- Monthly financial summary.
- Current month vs previous month comparison.
- Bank account balances.
- Investment overview.
- Spending breakdown by category.

### 3.2 Account Management

Manage multiple financial accounts.

Supported account types:

- Bank accounts.
- Cash accounts.
- Credit card accounts.

Requirements:

- Track balances at bank-account level.
- Support multiple banks (BRI, BCA, Bank Jago, etc.).
- Cash accounts are used for physical cash expenses such as fuel and parking.
- Bank Jago pockets are NOT separate accounts in Kakeibo. They may be stored as optional manual references.
- Support opening balances and account balance adjustments.

### 3.3 Transaction Management

Support the following transaction types:

- Income.
- Expense.
- Transfer between accounts.
- Credit card transactions.
- Account balance adjustments.

Features:

- Manual transaction entry.
- Category assignment.
- Transaction descriptions and notes.
- Transaction history.
- Date-based filtering.
- Category-based filtering.
- Account-based filtering.
- Future notification-based transaction capture for manual review and confirmation.

Important:

- Transfers between accounts must not be counted as income or expenses.
- Avoid duplicate financial records.
- Maintain transaction integrity.
- Support transaction editing and deletion with appropriate balance recalculation.

### 3.4 Category Management

Support predefined and user-created categories.

Examples:

- Food and beverages.
- Transportation.
- Shopping.
- Education.
- Monthly expenses.
- Entertainment.
- Hobbies.
- Healthcare.

Categories must be customizable.

Some categories intentionally do not require budgets, including:

- Parking.
- Gundam/Gunpla.
- Books.
- Public transportation.

Budgeting must be optional at the category level.

### 3.5 Budget Management

Features:

- Monthly budget management.
- Category-based budgets.
- Actual spending tracking.
- Remaining budget calculation.
- Budget utilization percentage.
- Monthly spending comparisons.

Do not force every expense category to have a budget.

### 3.6 Credit Card Management

Support credit cards as financial liabilities.

Required information:

- Card name.
- Credit limit.
- Initial outstanding balance.
- Current outstanding balance.
- Transactions made using the card.
- Payments made toward the card.

Requirements:

- Track available credit.
- Track outstanding liabilities.
- Avoid double-counting credit card payments as expenses.
- Separate credit card purchases from credit card repayments.
- Support installment transactions in a future implementation if required.

### 3.7 Investment Tracking

Support manually maintained investment records.

Investment types:

- Stocks.
- Mutual funds (reksadana).
- Bonds and other investment instruments where applicable.

Requirements:

- Mutual funds: track investment value.
- Stocks: track investment value and lot quantities.
- Do not require daily market price synchronization.
- Do not implement investment goals or target allocations.
- Do not force unnecessary rounding of quantities or values.

### 3.8 Multi-Currency Support

Base currency: **IDR**

Supported currencies:

- IDR.
- JPY.
- USD.
- SGD.
- MYR.

Requirements:

- Support separate foreign-currency accounts.
- Store original transaction currency and amount.
- Convert financial summaries into IDR.
- Support automatic exchange-rate updates.
- Preserve historical exchange rates for accurate historical reporting.

### 3.9 Reports and Financial History

Features:

- Monthly income and expense reports.
- Category-based expense reports.
- Account balance reports.
- Monthly comparisons.
- Investment summaries.
- Historical financial records.

Data retention policy:

- Keep transaction details actively accessible for five years.
- Archive older transactions within the same PostgreSQL database.
- Do not automatically delete historical financial records.

---

## 4. Architecture and Project Structure

Use a feature-first architecture combined with the Repository Pattern.

Suggested structure:

```text
kakeibo/
├── android/
├── ios/
├── assets/
│
├── lib/
│   ├── core/
│   │   ├── constants/
│   │   ├── exceptions/
│   │   ├── extensions/
│   │   ├── router/
│   │   ├── theme/
│   │   └── utils/
│   │
│   ├── features/
│   │   ├── auth/
│   │   │   ├── data/
│   │   │   ├── domain/
│   │   │   └── presentation/
│   │   │
│   │   ├── dashboard/
│   │   ├── accounts/
│   │   ├── transactions/
│   │   ├── categories/
│   │   ├── budgets/
│   │   ├── credit_cards/
│   │   ├── investments/
│   │   ├── currencies/
│   │   ├── reports/
│   │   └── settings/
│   │
│   └── main.dart
│
├── supabase/
│   ├── migrations/
│   └── config.toml
│
├── test/
├── pubspec.yaml
└── README.md
```

### Architectural Rules

- Each feature should be modular and independent.
- UI components must not directly execute database queries.
- Use repositories for data access.
- Use Riverpod for dependency injection and state management.
- Use GoRouter for navigation.
- Keep business logic separate from UI components.
- Use Supabase RLS to enforce data access permissions.
- Keep financial calculations in dedicated, testable business logic.
- Avoid unnecessary abstractions and overengineering.

---

## 5. Database Requirements

Database: PostgreSQL through Supabase.

The database design must support:

- User authentication and ownership.
- Multiple financial accounts.
- Account balances.
- Transactions.
- Transaction categories.
- Monthly budgets.
- Credit cards.
- Credit card transactions and payments.
- Investments.
- Investment holdings.
- Multiple currencies.
- Exchange rates.
- Historical financial records.

### Database Design Principles

1. Use UUID primary keys where appropriate.
2. Define explicit foreign key relationships.
3. Add appropriate unique constraints.
4. Use indexes for frequently queried fields.
5. Use PostgreSQL numeric/decimal types for monetary values, never floating-point types.
6. Store original transaction currency and amount.
7. Preserve historical exchange rates.
8. Use database migrations for schema changes.
9. Enable RLS on tables containing user-specific financial data.
10. Ensure users cannot access another user's financial records.
11. Use database transactions for operations that update multiple related financial records.
12. Avoid unnecessary duplication of financial data.

### Financial Integrity Rules

- Account transfers must not affect total net worth.
- Income increases financial assets.
- Expenses decrease financial assets or increase liabilities, depending on payment method.
- Credit card purchases increase credit card liabilities.
- Credit card repayments reduce liabilities and cash/bank balances.
- Credit card repayments must not be recorded as a second expense.
- Account balance adjustments must be auditable.
- Investment transfers and purchases must not be double-counted as expenses.
- Monetary calculations must preserve precision.

---

## 6. Development Roadmap

### Phase 1 — Project Initialization (Completed)

- [x] Install Flutter SDK on Windows 11.
- [x] Configure Android SDK.
- [x] Configure Android emulator.
- [x] Create Flutter project named `kakeibo`.
- [x] Initialize Git repository.
- [x] Create GitHub repository.
- [x] Configure initial dependencies.
- [x] Establish project structure.
- [x] Run the initial Flutter application.

**Expected result:** A working Flutter project.

### Phase 2 — Supabase Cloud Setup (Completed)

- [x] Create Supabase Cloud project.
- [x] Configure PostgreSQL.
- [x] Configure Supabase Auth.
- [x] Obtain project URL and publishable key.
- [x] Install Supabase CLI.
- [x] Initialize local Supabase configuration.
- [x] Link local project with Supabase Cloud.
- [x] Configure environment variables.
- [x] Integrate Supabase Flutter SDK.

**Expected result:** Flutter successfully communicates with Supabase Cloud.

### Phase 3 — Database Design and Implementation (Completed)

- [x] Finalize ERD.
- [x] Define database tables.
- [x] Define relationships and constraints.
- [x] Create SQL migrations.
- [x] Configure indexes.
- [x] Implement RLS policies.
- [x] Deploy migrations using Supabase CLI.
- [x] Verify database access permissions.

**Expected result:** Functional and secure PostgreSQL database.

### Phase 4 — Application Foundation (Next)

- [ ] Configure Riverpod.
- [ ] Configure GoRouter.
- [ ] Implement authentication.
- [ ] Implement repository pattern.
- [ ] Establish data and domain layers.
- [ ] Implement error handling.
- [ ] Configure application theme.
- [ ] Build reusable UI components.

**Expected result:** A maintainable application foundation.

### Phase 5 — Core Financial Modules

Implement in the following order:

1. [ ] Dashboard.
2. [ ] Account management.
3. [ ] Category management.
4. [ ] Transaction management.
5. [ ] Budget management.
6. [ ] Credit card management.
7. [ ] Investment tracking.
8. [ ] Multi-currency management.
9. [ ] Reports and financial history.

**Expected result:** Functional Kakeibo MVP.

### Phase 6 — Testing and Refinement

- [ ] Unit testing.
- [ ] Repository testing.
- [ ] Integration testing.
- [ ] Financial calculation testing.
- [ ] Account balance consistency testing.
- [ ] Credit card liability testing.
- [ ] Currency conversion testing.
- [ ] Authentication testing.
- [ ] RLS security testing.
- [ ] UI and usability improvements.

**Expected result:** Stable and reliable application.

### Phase 7 — Future Expansion

- [ ] Notification-based transaction capture.
- [ ] Advanced financial reporting.
- [ ] Historical data archiving.
- [ ] Next.js web administration dashboard.
- [ ] Additional financial management features.

The web administration dashboard must be developed AFTER the mobile application.

---

## 7. Development Environment

Primary environment: Windows 11.

Tools:

- Flutter SDK.
- Dart SDK.
- Android Studio.
- VS Code.
- Git.
- GitHub.
- Supabase CLI.
- Supabase Cloud.
- Docker Desktop (optional).

WSL2 may be used for other development workflows, but Flutter development should initially remain on Windows to simplify Android SDK and emulator integration.

---

## 8. Project Constraints

The coding agent must follow these constraints:

1. Do not introduce direct bank API integrations.
2. Do not use local-device-only data storage.
3. Do not self-host Supabase.
4. Do not require Docker for Supabase Cloud connectivity.
5. Do not build the administration dashboard before the mobile application.
6. Do not implement investment goals or target allocations.
7. Do not force all categories to have budgets.
8. Do not implement unnecessary real-time stock market synchronization.
9. Do not delete financial history after five years.
10. Do not introduce unnecessary paid infrastructure.
11. Do not overengineer the application.
12. Prioritize financial accuracy, data integrity, security, and maintainability.

---

## 9. Instructions for the Coding Agent

Act as a senior Flutter developer and software architect.

When implementing Kakeibo:

- Follow the project architecture and technology decisions documented here.
- Work incrementally, one development phase at a time.
- Do not skip foundational configuration.
- Explain important architectural decisions.
- Prefer stable and well-maintained dependencies.
- Follow Flutter and Dart best practices.
- Write maintainable, readable, and testable code.
- Include error handling and input validation.
- Never hardcode Supabase credentials.
- Never expose the Supabase service-role key in the Flutter application.
- Implement proper RLS policies.
- Test financial calculations carefully.
- Use database migrations for schema changes.
- Do not invent or silently change business requirements.

### Working Method

For each implementation task:

1. Explain the objective.
2. Identify the files to create or modify.
3. Explain the implementation approach.
4. Provide the implementation.
5. Explain how to execute or test it.
6. Define acceptance criteria.
7. Wait for confirmation before proceeding to a major subsequent phase.

### Immediate Starting Task

Phases 1–3 are completed. Proceed next with **Phase 4 — Application Foundation**:

- Configure Riverpod.
- Configure GoRouter.
- Implement authentication.
- Implement repository pattern.
- Establish data and domain layers.
- Implement error handling.
- Configure application theme.
- Build reusable UI components.

Do not start implementing Phase 5 financial modules until Phase 4 is confirmed.

## 10 Database

## Kakeibo — Database Tables & Relationships

**Database:** PostgreSQL  
**Backend:** Supabase Cloud  
**Schema:** `public`  
**Architecture:** Relational Database  
**Primary Key Convention:** UUID (except currency codes)

---

## 1. Table List

### A. User & Configuration

| No. | Table Name | Description |
| --- | --- | --- |
| 1 | `profiles` | User profile and application preferences. Linked to Supabase Auth. |
| 2 | `currencies` | Master data for supported currencies (IDR, JPY, USD, SGD, MYR). |
| 3 | `exchange_rates` | Historical exchange rates between currencies. |

### B. Account Management

| No. | Table Name | Description |
| --- | --- | --- |
| 4 | `accounts` | Stores bank accounts, cash accounts, and credit card accounts. |
| 5 | `credit_cards` | Stores additional credit card information, such as credit limit and billing cycle. |

### C. Transaction Management

| No. | Table Name | Description |
| --- | --- | --- |
| 6 | `categories` | Income and expense categories, including custom and hierarchical categories. |
| 7 | `transactions` | Stores income, expenses, transfers, and balance adjustments. |
| 8 | `credit_card_transactions` | Stores additional details for credit card transactions, such as installment information. |

### D. Budget Management

| No. | Table Name | Description |
| --- | --- | --- |
| 9 | `budgets` | Stores category-based budgets for specific periods. |

### E. Investment Management

| No. | Table Name | Description |
| --- | --- | --- |
| 10 | `investments` | Stores investment instrument information, such as stocks, mutual funds, and bonds. |
| 11 | `investment_holdings` | Stores investment quantities, lot sizes, and current valuations. |

### F. Optional Future Tables

| No. | Table Name | Description |
| --- | --- | --- |
| 12 | `transaction_attachments` | Stores transaction receipt and attachment metadata. |
| 13 | `transaction_imports` | Stores captured notifications or imported transactions awaiting user review. |
| 14 | `account_balance_snapshots` | Stores historical account balance snapshots. |
| 15 | `investment_transactions` | Stores investment purchases, sales, and other investment activities. |
| 16 | `audit_logs` | Records important changes to financial data. |

---

## 2. Table Columns & Foreign Keys

### 2.1 `profiles`

Stores user-specific application settings.

| Column | Type | Constraint | Description |
| --- | --- | --- | --- |
| id | UUID | PK, FK | References `auth.users.id` |
| full_name | VARCHAR(150) | NULL | User's display name |
| base_currency | VARCHAR(3) | FK | Default currency, normally IDR |
| created_at | TIMESTAMPTZ | NOT NULL | Creation timestamp |
| updated_at | TIMESTAMPTZ | NOT NULL | Last update timestamp |

### 2.2 `currencies`

Master currency information.

| Column | Type | Constraint | Description |
| --- | --- | --- | --- |
| code | VARCHAR(3) | PK | ISO currency code |
| name | VARCHAR(100) | NOT NULL | Currency name |
| symbol | VARCHAR(10) | NOT NULL | Currency symbol |
| decimal_places | SMALLINT | NOT NULL | Currency precision |

Initial supported currencies: IDR, JPY, USD, SGD, MYR.

### 2.3 `exchange_rates`

Stores historical currency exchange rates.

| Column | Type | Constraint | Description |
| --- | --- | --- | --- |
| id | UUID | PK | Exchange rate identifier |
| base_currency | VARCHAR(3) | FK | Source currency |
| quote_currency | VARCHAR(3) | FK | Target currency |
| rate | NUMERIC(20,10) | NOT NULL | Conversion rate |
| effective_at | TIMESTAMPTZ | NOT NULL | Rate effective timestamp |
| created_at | TIMESTAMPTZ | NOT NULL | Creation timestamp |

### 2.4 `accounts`

Stores all financial accounts.

| Column | Type | Constraint | Description |
| --- | --- | --- | --- |
| id | UUID | PK | Account identifier |
| user_id | UUID | FK | References `profiles.id` |
| name | VARCHAR(100) | NOT NULL | Account name |
| account_type | VARCHAR(30) | NOT NULL | bank, cash, credit_card |
| currency_code | VARCHAR(3) | FK | Account currency |
| opening_balance | NUMERIC(20,4) | NOT NULL | Initial balance |
| is_active | BOOLEAN | NOT NULL | Account status |
| created_at | TIMESTAMPTZ | NOT NULL | Creation timestamp |
| updated_at | TIMESTAMPTZ | NOT NULL | Last update timestamp |

### 2.5 `credit_cards`

Stores credit card-specific configuration.

| Column | Type | Constraint | Description |
| --- | --- | --- | --- |
| id | UUID | PK | Credit card identifier |
| account_id | UUID | FK, UNIQUE | References `accounts.id` |
| credit_limit | NUMERIC(20,4) | NOT NULL | Total credit limit |
| billing_day | SMALLINT | NULL | Billing cycle day |
| due_day | SMALLINT | NULL | Payment due day |
| created_at | TIMESTAMPTZ | NOT NULL | Creation timestamp |
| updated_at | TIMESTAMPTZ | NOT NULL | Last update timestamp |

### 2.6 `categories`

Stores income and expense categories.

| Column | Type | Constraint | Description |
| --- | --- | --- | --- |
| id | UUID | PK | Category identifier |
| user_id | UUID | FK | References `profiles.id` |
| parent_id | UUID | FK, NULL | References `categories.id` |
| name | VARCHAR(100) | NOT NULL | Category name |
| category_type | VARCHAR(20) | NOT NULL | income or expense |
| budget_enabled | BOOLEAN | NOT NULL | Whether category supports budgeting |
| created_at | TIMESTAMPTZ | NOT NULL | Creation timestamp |
| updated_at | TIMESTAMPTZ | NOT NULL | Last update timestamp |

### 2.7 `transactions`

Main financial transaction table.

| Column | Type | Constraint | Description |
| --- | --- | --- | --- |
| id | UUID | PK | Transaction identifier |
| user_id | UUID | FK | References `profiles.id` |
| account_id | UUID | FK | Source or primary account |
| category_id | UUID | FK, NULL | References `categories.id` |
| transfer_account_id | UUID | FK, NULL | Destination account for transfers |
| type | VARCHAR(20) | NOT NULL | income, expense, transfer, adjustment |
| amount | NUMERIC(20,4) | NOT NULL | Original transaction amount (always > 0) |
| transfer_amount | NUMERIC(20,4) | NULL | Destination amount for transfers (defaults to amount when currencies match; required for cross-currency) |
| adjustment_direction | VARCHAR(10) | NULL | `increase` or `decrease` (required iff `type = 'adjustment'`) |
| currency_code | VARCHAR(3) | FK | Original transaction currency |
| exchange_rate | NUMERIC(20,10) | NULL | Applied conversion rate |
| base_amount | NUMERIC(20,4) | NULL | Amount converted into IDR |
| transaction_date | DATE | NOT NULL | Transaction date |
| description | TEXT | NULL | Transaction description |
| notes | TEXT | NULL | Additional notes |
| created_at | TIMESTAMPTZ | NOT NULL | Creation timestamp |
| updated_at | TIMESTAMPTZ | NOT NULL | Last update timestamp |

Transaction types:

- `income`
- `expense`
- `transfer`
- `adjustment`

### 2.8 `credit_card_transactions`

Stores additional information for credit card purchases.

| Column | Type | Constraint | Description |
| --- | --- | --- | --- |
| id | UUID | PK | Record identifier |
| transaction_id | UUID | FK, UNIQUE | References `transactions.id` |
| credit_card_id | UUID | FK | References `credit_cards.id` |
| installment_count | SMALLINT | NULL | Number of installments |
| created_at | TIMESTAMPTZ | NOT NULL | Creation timestamp |

### 2.9 `budgets`

Stores category-based budgets.

| Column | Type | Constraint | Description |
| --- | --- | --- | --- |
| id | UUID | PK | Budget identifier |
| user_id | UUID | FK | References `profiles.id` |
| category_id | UUID | FK | References `categories.id` |
| amount | NUMERIC(20,4) | NOT NULL | Budget amount |
| currency_code | VARCHAR(3) | FK | Budget currency |
| period_start | DATE | NOT NULL | Budget start date |
| period_end | DATE | NOT NULL | Budget end date |
| created_at | TIMESTAMPTZ | NOT NULL | Creation timestamp |
| updated_at | TIMESTAMPTZ | NOT NULL | Last update timestamp |

### 2.10 `investments`

Stores investment instruments.

| Column | Type | Constraint | Description |
| --- | --- | --- | --- |
| id | UUID | PK | Investment identifier |
| user_id | UUID | FK | References `profiles.id` |
| name | VARCHAR(150) | NOT NULL | Investment name |
| asset_type | VARCHAR(30) | NOT NULL | stock, mutual_fund, bond, etc. |
| ticker | VARCHAR(30) | NULL | Stock ticker or instrument code |
| created_at | TIMESTAMPTZ | NOT NULL | Creation timestamp |
| updated_at | TIMESTAMPTZ | NOT NULL | Last update timestamp |

### 2.11 `investment_holdings`

Stores current investment holdings.

| Column | Type | Constraint | Description |
| --- | --- | --- | --- |
| id | UUID | PK | Holding identifier |
| investment_id | UUID | FK | References `investments.id` |
| quantity | NUMERIC(24,8) | NULL | Investment units or shares |
| lots | NUMERIC(20,4) | NULL | Number of lots for stocks |
| current_value | NUMERIC(20,4) | NOT NULL | Current investment valuation |
| currency_code | VARCHAR(3) | FK | Valuation currency |
| updated_at | TIMESTAMPTZ | NOT NULL | Last valuation update |

---

## 3. Table Relationships

### 3.1 User Relationships

| Parent Table | Child Table | Relationship | Foreign Key |
| --- | --- | --- | --- |
| `auth.users` | `profiles` | 1:1 | `profiles.id` |
| `profiles` | `accounts` | 1:N | `accounts.user_id` |
| `profiles` | `categories` | 1:N | `categories.user_id` |
| `profiles` | `transactions` | 1:N | `transactions.user_id` |
| `profiles` | `budgets` | 1:N | `budgets.user_id` |
| `profiles` | `investments` | 1:N | `investments.user_id` |

### 3.2 Currency Relationships

| Parent Table | Child Table | Relationship | Foreign Key |
| --- | --- | --- | --- |
| `currencies` | `profiles` | 1:N | `profiles.base_currency` |
| `currencies` | `accounts` | 1:N | `accounts.currency_code` |
| `currencies` | `transactions` | 1:N | `transactions.currency_code` |
| `currencies` | `budgets` | 1:N | `budgets.currency_code` |
| `currencies` | `investment_holdings` | 1:N | `investment_holdings.currency_code` |
| `currencies` | `exchange_rates` | 1:N | `exchange_rates.base_currency` |
| `currencies` | `exchange_rates` | 1:N | `exchange_rates.quote_currency` |

### 3.3 Account & Transaction Relationships

| Parent Table | Child Table | Relationship | Foreign Key |
| --- | --- | --- | --- |
| `accounts` | `transactions` | 1:N | `transactions.account_id` |
| `accounts` | `transactions` | 1:N (destination) | `transactions.transfer_account_id` |
| `accounts` | `credit_cards` | 1:0..1 | `credit_cards.account_id` |

### 3.4 Category Relationships

| Parent Table | Child Table | Relationship | Foreign Key |
| --- | --- | --- | --- |
| `categories` | `transactions` | 1:N | `transactions.category_id` |
| `categories` | `budgets` | 1:N | `budgets.category_id` |
| `categories` | `categories` | 1:N (self-reference) | `categories.parent_id` |

### 3.5 Credit Card Relationships

| Parent Table | Child Table | Relationship | Foreign Key |
| --- | --- | --- | --- |
| `credit_cards` | `credit_card_transactions` | 1:N | `credit_card_transactions.credit_card_id` |
| `transactions` | `credit_card_transactions` | 1:0..1 | `credit_card_transactions.transaction_id` |

### 3.6 Investment Relationships

| Parent Table | Child Table | Relationship | Foreign Key |
| --- | --- | --- | --- |
| `investments` | `investment_holdings` | 1:N | `investment_holdings.investment_id` |

---

## 4. Simplified Relationship Overview

```text
auth.users
    |
    | 1:1
    v
profiles
    |
    |---- 1:N ---- accounts
    |                 |
    |                 |---- 1:N ---- transactions
    |                 |                  |
    |                 |                  |---- N:1 ---- categories
    |                 |                  |
    |                 |                  |---- 1:0..1 ---- credit_card_transactions
    |                 |
    |                 |---- 1:0..1 ---- credit_cards
    |
    |---- 1:N ---- categories
    |                 |
    |                 |---- 1:N ---- budgets
    |
    |---- 1:N ---- transactions
    |
    |---- 1:N ---- budgets
    |
    |---- 1:N ---- investments
                      |
                      |---- 1:N ---- investment_holdings


currencies
    |
    |---- accounts
    |---- transactions
    |---- budgets
    |---- investment_holdings
    |---- exchange_rates (base_currency)
    |---- exchange_rates (quote_currency)
```

---

## 5. Important Database Business Rules

### Account Management

- Every account belongs to one user.
- An account has exactly one currency.
- An account can be a bank, cash, or credit card account.
- Bank Jago pockets are not separate accounts.
- Credit card accounts represent liabilities.

### Transactions

- Every transaction belongs to one user.
- Every transaction references a primary account.
- Income and expense transactions require appropriate categories.
- Transfers require a source and destination account.
- Transfers must not be counted as income or expenses.
- All monetary amounts must be positive; transaction type determines the accounting effect.
- Account ownership must be validated for both source and destination.

### Credit Cards

- Every credit card configuration belongs to one credit card account.
- Credit card purchases increase outstanding liabilities.
- Credit card payments reduce liabilities.
- Credit card repayments must not be double-counted as expenses.
- Installment purchases require additional installment management before full implementation.

### Budgets

- Budgets are optional.
- Only categories with `budget_enabled = true` can receive budgets.
- A category should not have overlapping budgets for the same user and period.

### Investments

- Investment values are maintained manually.
- Stocks can store lot quantities.
- Mutual funds can store valuation without requiring lot quantities.
- No daily market price synchronization is required.
- Investment valuation history should be introduced separately if historical reporting is needed.

### Multi-Currency

- IDR is the default base currency.
- Original transaction currency and amount must be preserved.
- Historical exchange rates must be retained.
- Currency conversion must not overwrite original transaction values.

### Security

- All user-owned tables must have appropriate RLS policies.
- A user must only access their own financial records.
- Foreign key relationships must not allow cross-user data references.
- Never expose Supabase service-role credentials in the Flutter application.

---

## 6. Optional Future Tables

Do not implement these in the initial MVP unless required.

| Table | Purpose |
| --- | --- |
| `transaction_attachments` | Receipt and transaction attachments |
| `transaction_imports` | Captured bank notifications awaiting review |
| `account_balance_snapshots` | Historical account balances |
| `investment_transactions` | Investment purchases and sales |
| `audit_logs` | Financial data change history |

---

## 7. Recommended Implementation Order

1. `currencies`
2. `profiles`
3. `exchange_rates`
4. `accounts`
5. `credit_cards`
6. `categories`
7. `transactions`
8. `credit_card_transactions`
9. `budgets`
10. `investments`
11. `investment_holdings`

After creating tables:

1. Add foreign key constraints.
2. Add check constraints.
3. Add unique constraints.
4. Create indexes.
5. Implement RLS policies.
6. Create database functions where necessary.
7. Test financial calculations and data integrity.

---

## 8. Notes for the Coding Agent

This schema is a proposed initial design, not a finalized production schema.

Before implementing SQL migrations:

- Validate account balance calculations.
- Validate transfer accounting.
- Validate credit card liability handling.
- Validate multi-currency conversion.
- Review investment holding history requirements.
- Ensure foreign key ownership consistency.
- Review RLS policies.

Do not silently change the schema or business rules.

Implement incrementally and document any proposed schema changes before applying them.

### Implementation Status (Completed — Phase 3)

The Section 10 schema is implemented and deployed to `kakeibo_db` via the migrations in `supabase/migrations/` and documented in `docs/database/erd.md`.

Key finalized conventions:

- Added `transfer_amount` (cross-currency transfer destination amount) and `adjustment_direction` (`'increase' | 'decrease'`) on `public.transactions` while keeping `amount > 0` and the exact 4 transaction types.
- Credit card accounts use a **positive debt convention**: `accounts.opening_balance >= 0` stores initial outstanding liability, and `available_credit = credit_limit - current_outstanding_balance`.
- Optional future tables listed in Section 6 remain uncreated for the MVP.

**Priority: Financial accuracy, data integrity, security, and maintainability.**
