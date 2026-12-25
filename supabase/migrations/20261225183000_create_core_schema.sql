-- Migration 1: Kakeibo Section 10 core schema, constraints, seed currencies, and indexes
-- Database: PostgreSQL 17 (Supabase)
-- Schema: public
-- Notes:
--   * Follows PROJECT_CONTEXT.md Section 10 (11 core tables; no optional future tables).
--   * Approved additions on transactions: adjustment_direction, transfer_amount.
--   * Credit card sign convention: accounts.opening_balance >= 0 represents initial debt owed.

-- ---------------------------------------------------------------------------
-- Extensions
-- ---------------------------------------------------------------------------
CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA extensions;
CREATE EXTENSION IF NOT EXISTS btree_gist WITH SCHEMA extensions;

-- ---------------------------------------------------------------------------
-- Shared trigger helper: updated_at timestamp
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = ''
AS $$
BEGIN
  NEW.updated_at := pg_catalog.now();
  RETURN NEW;
END;
$$;

-- ---------------------------------------------------------------------------
-- 1. currencies
-- ---------------------------------------------------------------------------
CREATE TABLE public.currencies (
  code VARCHAR(3) PRIMARY KEY CHECK (code = upper(code) AND length(trim(code)) = 3),
  name VARCHAR(100) NOT NULL,
  symbol VARCHAR(10) NOT NULL,
  decimal_places SMALLINT NOT NULL CHECK (decimal_places BETWEEN 0 AND 6)
);

INSERT INTO public.currencies (code, name, symbol, decimal_places) VALUES
  ('IDR', 'Indonesian Rupiah', 'Rp', 0),
  ('JPY', 'Japanese Yen', '¥', 0),
  ('USD', 'US Dollar', '$', 2),
  ('SGD', 'Singapore Dollar', 'S$', 2),
  ('MYR', 'Malaysian Ringgit', 'RM', 2)
ON CONFLICT (code) DO NOTHING;

-- ---------------------------------------------------------------------------
-- 2. profiles (1:1 with auth.users)
-- ---------------------------------------------------------------------------
CREATE TABLE public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users (id) ON DELETE CASCADE,
  full_name VARCHAR(150) NULL,
  base_currency VARCHAR(3) NOT NULL DEFAULT 'IDR' REFERENCES public.currencies (code),
  created_at TIMESTAMPTZ NOT NULL DEFAULT pg_catalog.now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT pg_catalog.now()
);

-- ---------------------------------------------------------------------------
-- 3. exchange_rates (historical FX rates; managed via service_role / jobs)
-- ---------------------------------------------------------------------------
CREATE TABLE public.exchange_rates (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  base_currency VARCHAR(3) NOT NULL REFERENCES public.currencies (code),
  quote_currency VARCHAR(3) NOT NULL DEFAULT 'IDR' REFERENCES public.currencies (code),
  rate NUMERIC(20, 10) NOT NULL CHECK (rate > 0),
  effective_at TIMESTAMPTZ NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT pg_catalog.now(),
  CONSTRAINT chk_exchange_rates_distinct_currencies CHECK (base_currency <> quote_currency),
  CONSTRAINT uq_exchange_rates_pair_effective UNIQUE (base_currency, quote_currency, effective_at)
);

-- ---------------------------------------------------------------------------
-- 4. accounts (bank, cash, credit_card)
-- Balance convention:
--   bank / cash: positive = asset balance
--   credit_card: positive = outstanding liability (amount owed)
-- ---------------------------------------------------------------------------
CREATE TABLE public.accounts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles (id) ON DELETE CASCADE,
  name VARCHAR(100) NOT NULL CHECK (length(trim(name)) > 0),
  account_type VARCHAR(30) NOT NULL CHECK (account_type IN ('bank', 'cash', 'credit_card')),
  currency_code VARCHAR(3) NOT NULL DEFAULT 'IDR' REFERENCES public.currencies (code),
  opening_balance NUMERIC(20, 4) NOT NULL DEFAULT 0,
  is_active BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMPTZ NOT NULL DEFAULT pg_catalog.now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT pg_catalog.now(),
  CONSTRAINT uq_accounts_id_user UNIQUE (id, user_id),
  CONSTRAINT uq_accounts_user_name UNIQUE (user_id, name)
);

-- ---------------------------------------------------------------------------
-- 5. credit_cards (1:0..1 extension of accounts with account_type = 'credit_card')
-- ---------------------------------------------------------------------------
CREATE TABLE public.credit_cards (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  account_id UUID NOT NULL UNIQUE REFERENCES public.accounts (id) ON DELETE CASCADE,
  credit_limit NUMERIC(20, 4) NOT NULL CHECK (credit_limit >= 0),
  billing_day SMALLINT NULL CHECK (billing_day IS NULL OR billing_day BETWEEN 1 AND 31),
  due_day SMALLINT NULL CHECK (due_day IS NULL OR due_day BETWEEN 1 AND 31),
  created_at TIMESTAMPTZ NOT NULL DEFAULT pg_catalog.now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT pg_catalog.now()
);

-- ---------------------------------------------------------------------------
-- 6. categories (income & expense; optional hierarchy and optional budgeting)
-- ---------------------------------------------------------------------------
CREATE TABLE public.categories (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles (id) ON DELETE CASCADE,
  parent_id UUID NULL,
  name VARCHAR(100) NOT NULL CHECK (length(trim(name)) > 0),
  category_type VARCHAR(20) NOT NULL CHECK (category_type IN ('income', 'expense')),
  budget_enabled BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMPTZ NOT NULL DEFAULT pg_catalog.now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT pg_catalog.now(),
  CONSTRAINT uq_categories_id_user UNIQUE (id, user_id),
  CONSTRAINT chk_categories_not_self_parent CHECK (parent_id IS NULL OR parent_id <> id),
  CONSTRAINT chk_categories_income_no_budget CHECK (category_type <> 'income' OR budget_enabled = false),
  CONSTRAINT fk_categories_parent
    FOREIGN KEY (parent_id, user_id)
    REFERENCES public.categories (id, user_id)
    ON DELETE SET NULL (parent_id)
);

CREATE UNIQUE INDEX uidx_categories_user_root_name
  ON public.categories (user_id, category_type, name)
  WHERE parent_id IS NULL;

CREATE UNIQUE INDEX uidx_categories_user_child_name
  ON public.categories (user_id, parent_id, name)
  WHERE parent_id IS NOT NULL;

-- ---------------------------------------------------------------------------
-- 7. transactions (income, expense, transfer, adjustment)
-- All amounts are strictly positive; type and adjustment_direction define sign effect.
-- ---------------------------------------------------------------------------
CREATE TABLE public.transactions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles (id) ON DELETE CASCADE,
  account_id UUID NOT NULL,
  category_id UUID NULL,
  transfer_account_id UUID NULL,
  type VARCHAR(20) NOT NULL CHECK (type IN ('income', 'expense', 'transfer', 'adjustment')),
  amount NUMERIC(20, 4) NOT NULL CHECK (amount > 0),
  transfer_amount NUMERIC(20, 4) NULL CHECK (transfer_amount IS NULL OR transfer_amount > 0),
  adjustment_direction VARCHAR(10) NULL CHECK (
    adjustment_direction IS NULL OR adjustment_direction IN ('increase', 'decrease')
  ),
  currency_code VARCHAR(3) NOT NULL REFERENCES public.currencies (code),
  exchange_rate NUMERIC(20, 10) NULL CHECK (exchange_rate IS NULL OR exchange_rate > 0),
  base_amount NUMERIC(20, 4) NULL CHECK (base_amount IS NULL OR base_amount > 0),
  transaction_date DATE NOT NULL DEFAULT CURRENT_DATE,
  description TEXT NULL,
  notes TEXT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT pg_catalog.now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT pg_catalog.now(),
  CONSTRAINT uq_transactions_id_user UNIQUE (id, user_id),
  CONSTRAINT fk_transactions_account
    FOREIGN KEY (account_id, user_id)
    REFERENCES public.accounts (id, user_id)
    ON DELETE RESTRICT,
  CONSTRAINT fk_transactions_transfer_account
    FOREIGN KEY (transfer_account_id, user_id)
    REFERENCES public.accounts (id, user_id)
    ON DELETE RESTRICT,
  CONSTRAINT fk_transactions_category
    FOREIGN KEY (category_id, user_id)
    REFERENCES public.categories (id, user_id)
    ON DELETE RESTRICT,
  CONSTRAINT chk_transactions_transfer CHECK (
    (
      type = 'transfer'
      AND transfer_account_id IS NOT NULL
      AND transfer_account_id <> account_id
      AND transfer_amount IS NOT NULL
    )
    OR (
      type <> 'transfer'
      AND transfer_account_id IS NULL
      AND transfer_amount IS NULL
    )
  ),
  CONSTRAINT chk_transactions_category CHECK (
    (type IN ('income', 'expense') AND category_id IS NOT NULL)
    OR (type NOT IN ('income', 'expense') AND category_id IS NULL)
  ),
  CONSTRAINT chk_transactions_adjustment_direction CHECK (
    (type = 'adjustment' AND adjustment_direction IS NOT NULL)
    OR (type <> 'adjustment' AND adjustment_direction IS NULL)
  )
);

-- ---------------------------------------------------------------------------
-- 8. credit_card_transactions (optional metadata for CC purchase transactions)
-- ---------------------------------------------------------------------------
CREATE TABLE public.credit_card_transactions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  transaction_id UUID NOT NULL UNIQUE REFERENCES public.transactions (id) ON DELETE CASCADE,
  credit_card_id UUID NOT NULL REFERENCES public.credit_cards (id) ON DELETE CASCADE,
  installment_count SMALLINT NULL CHECK (installment_count IS NULL OR installment_count >= 1),
  created_at TIMESTAMPTZ NOT NULL DEFAULT pg_catalog.now()
);

-- ---------------------------------------------------------------------------
-- 9. budgets (optional, non-overlapping per user & budget-enabled expense category)
-- ---------------------------------------------------------------------------
CREATE TABLE public.budgets (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles (id) ON DELETE CASCADE,
  category_id UUID NOT NULL,
  amount NUMERIC(20, 4) NOT NULL CHECK (amount > 0),
  currency_code VARCHAR(3) NOT NULL DEFAULT 'IDR' REFERENCES public.currencies (code),
  period_start DATE NOT NULL,
  period_end DATE NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT pg_catalog.now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT pg_catalog.now(),
  CONSTRAINT chk_budgets_period_order CHECK (period_end >= period_start),
  CONSTRAINT fk_budgets_category
    FOREIGN KEY (category_id, user_id)
    REFERENCES public.categories (id, user_id)
    ON DELETE CASCADE,
  CONSTRAINT excl_budgets_no_overlap
    EXCLUDE USING gist (
      user_id extensions.gist_uuid_ops WITH =,
      category_id extensions.gist_uuid_ops WITH =,
      daterange(period_start, period_end, '[]') WITH &&
    )
);

-- ---------------------------------------------------------------------------
-- 10. investments (manually maintained instruments)
-- ---------------------------------------------------------------------------
CREATE TABLE public.investments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles (id) ON DELETE CASCADE,
  name VARCHAR(150) NOT NULL CHECK (length(trim(name)) > 0),
  asset_type VARCHAR(30) NOT NULL CHECK (asset_type IN ('stock', 'mutual_fund', 'bond', 'other')),
  ticker VARCHAR(30) NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT pg_catalog.now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT pg_catalog.now()
);

-- ---------------------------------------------------------------------------
-- 11. investment_holdings (quantities, lots, and current manual valuation)
-- ---------------------------------------------------------------------------
CREATE TABLE public.investment_holdings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  investment_id UUID NOT NULL REFERENCES public.investments (id) ON DELETE CASCADE,
  quantity NUMERIC(24, 8) NULL CHECK (quantity IS NULL OR quantity >= 0),
  lots NUMERIC(20, 4) NULL CHECK (lots IS NULL OR lots >= 0),
  current_value NUMERIC(20, 4) NOT NULL DEFAULT 0 CHECK (current_value >= 0),
  currency_code VARCHAR(3) NOT NULL DEFAULT 'IDR' REFERENCES public.currencies (code),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT pg_catalog.now()
);

-- ---------------------------------------------------------------------------
-- updated_at triggers
-- ---------------------------------------------------------------------------
CREATE TRIGGER trg_profiles_set_updated_at
  BEFORE UPDATE ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TRIGGER trg_accounts_set_updated_at
  BEFORE UPDATE ON public.accounts
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TRIGGER trg_credit_cards_set_updated_at
  BEFORE UPDATE ON public.credit_cards
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TRIGGER trg_categories_set_updated_at
  BEFORE UPDATE ON public.categories
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TRIGGER trg_transactions_set_updated_at
  BEFORE UPDATE ON public.transactions
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TRIGGER trg_budgets_set_updated_at
  BEFORE UPDATE ON public.budgets
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TRIGGER trg_investments_set_updated_at
  BEFORE UPDATE ON public.investments
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TRIGGER trg_investment_holdings_set_updated_at
  BEFORE UPDATE ON public.investment_holdings
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

-- ---------------------------------------------------------------------------
-- Covering indexes for foreign keys and primary access patterns
-- ---------------------------------------------------------------------------
-- profiles
CREATE INDEX idx_profiles_base_currency
  ON public.profiles (base_currency);

-- exchange_rates
CREATE INDEX idx_exchange_rates_lookup
  ON public.exchange_rates (base_currency, quote_currency, effective_at DESC);

CREATE INDEX idx_exchange_rates_quote_currency
  ON public.exchange_rates (quote_currency);

-- accounts
CREATE INDEX idx_accounts_user_active
  ON public.accounts (user_id, is_active);

CREATE INDEX idx_accounts_currency_code
  ON public.accounts (currency_code);

-- categories
CREATE INDEX idx_categories_user_type
  ON public.categories (user_id, category_type);

CREATE INDEX idx_categories_parent_user
  ON public.categories (parent_id, user_id)
  WHERE parent_id IS NOT NULL;

-- transactions
CREATE INDEX idx_transactions_user_date_desc
  ON public.transactions (user_id, transaction_date DESC, created_at DESC);

CREATE INDEX idx_transactions_account_user
  ON public.transactions (account_id, user_id);

CREATE INDEX idx_transactions_transfer_account_user
  ON public.transactions (transfer_account_id, user_id)
  WHERE transfer_account_id IS NOT NULL;

CREATE INDEX idx_transactions_category_user
  ON public.transactions (category_id, user_id)
  WHERE category_id IS NOT NULL;

CREATE INDEX idx_transactions_user_type_date
  ON public.transactions (user_id, type, transaction_date);

CREATE INDEX idx_transactions_currency_code
  ON public.transactions (currency_code);

-- credit_card_transactions
CREATE INDEX idx_credit_card_transactions_card_id
  ON public.credit_card_transactions (credit_card_id);

-- budgets
CREATE INDEX idx_budgets_user_period
  ON public.budgets (user_id, period_start, period_end);

CREATE INDEX idx_budgets_category_user
  ON public.budgets (category_id, user_id);

CREATE INDEX idx_budgets_currency_code
  ON public.budgets (currency_code);

-- investments
CREATE INDEX idx_investments_user_asset_type
  ON public.investments (user_id, asset_type);

-- investment_holdings
CREATE INDEX idx_investment_holdings_investment_id
  ON public.investment_holdings (investment_id);

CREATE INDEX idx_investment_holdings_currency_code
  ON public.investment_holdings (currency_code);
