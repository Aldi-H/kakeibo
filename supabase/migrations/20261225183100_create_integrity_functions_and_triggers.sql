-- Migration 2: Integrity validation triggers, signup onboarding, and helper RPC functions
-- All functions pin SET search_path = '' and fully qualify schema references.

-- ---------------------------------------------------------------------------
-- 1. Auto-create user profile and seed default categories on signup
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_full_name VARCHAR(150);
BEGIN
  v_full_name := NULLIF(
    left(
      trim(
        COALESCE(
          NEW.raw_user_meta_data ->> 'full_name',
          NEW.raw_user_meta_data ->> 'display_name',
          ''
        )
      ),
      150
    ),
    ''
  );

  INSERT INTO public.profiles (id, full_name, base_currency)
  VALUES (NEW.id, v_full_name, 'IDR')
  ON CONFLICT (id) DO NOTHING;

  INSERT INTO public.categories (user_id, name, category_type, budget_enabled)
  VALUES
    -- Expense categories with budgeting enabled by default
    (NEW.id, 'Food & Beverages', 'expense', true),
    (NEW.id, 'Transportation', 'expense', true),
    (NEW.id, 'Shopping', 'expense', true),
    (NEW.id, 'Monthly Expenses', 'expense', true),
    (NEW.id, 'Education', 'expense', true),
    (NEW.id, 'Entertainment', 'expense', true),
    (NEW.id, 'Hobbies', 'expense', true),
    (NEW.id, 'Healthcare', 'expense', true),
    (NEW.id, 'Other Expense', 'expense', true),
    -- Expense categories that intentionally do not require budgets (Section 3.4)
    (NEW.id, 'Public Transportation', 'expense', false),
    (NEW.id, 'Parking', 'expense', false),
    (NEW.id, 'Gundam / Gunpla', 'expense', false),
    (NEW.id, 'Books', 'expense', false),
    -- Income categories (budgets disabled)
    (NEW.id, 'Salary', 'income', false),
    (NEW.id, 'Bonus', 'income', false),
    (NEW.id, 'Investment Return', 'income', false),
    (NEW.id, 'Other Income', 'income', false)
  ON CONFLICT (user_id, category_type, name) WHERE parent_id IS NULL DO NOTHING;

  RETURN NEW;
END;
$$;

CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- ---------------------------------------------------------------------------
-- 2. Validate credit_cards references a credit_card account
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.validate_credit_card_account()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = ''
AS $$
DECLARE
  v_account_type VARCHAR(30);
BEGIN
  SELECT a.account_type
    INTO v_account_type
  FROM public.accounts AS a
  WHERE a.id = NEW.account_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Account % not found', NEW.account_id;
  END IF;

  IF v_account_type <> 'credit_card' THEN
    RAISE EXCEPTION 'credit_cards row must reference an account with account_type = credit_card (got %)',
      v_account_type;
  END IF;

  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_credit_cards_validate_account
  BEFORE INSERT OR UPDATE ON public.credit_cards
  FOR EACH ROW EXECUTE FUNCTION public.validate_credit_card_account();

-- ---------------------------------------------------------------------------
-- 3. Validate hierarchical categories (ownership, matching type, no cycles)
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.validate_category_hierarchy()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = ''
AS $$
DECLARE
  v_parent_type VARCHAR(20);
  v_has_cycle BOOLEAN;
BEGIN
  IF NEW.parent_id IS NULL THEN
    RETURN NEW;
  END IF;

  SELECT c.category_type
    INTO v_parent_type
  FROM public.categories AS c
  WHERE c.id = NEW.parent_id
    AND c.user_id = NEW.user_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Parent category % not found for user %', NEW.parent_id, NEW.user_id;
  END IF;

  IF v_parent_type <> NEW.category_type THEN
    RAISE EXCEPTION 'Child category type (%) must match parent category type (%)',
      NEW.category_type, v_parent_type;
  END IF;

  IF TG_OP = 'UPDATE' THEN
    WITH RECURSIVE ancestors AS (
      SELECT c.id, c.parent_id
      FROM public.categories AS c
      WHERE c.id = NEW.parent_id
        AND c.user_id = NEW.user_id
      UNION ALL
      SELECT p.id, p.parent_id
      FROM public.categories AS p
      INNER JOIN ancestors AS a ON p.id = a.parent_id
      WHERE p.user_id = NEW.user_id
    )
    SELECT EXISTS (
      SELECT 1 FROM ancestors WHERE id = NEW.id
    ) INTO v_has_cycle;

    IF v_has_cycle THEN
      RAISE EXCEPTION 'Circular category hierarchy detected for category %', NEW.id;
    END IF;
  END IF;

  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_categories_validate_hierarchy
  BEFORE INSERT OR UPDATE ON public.categories
  FOR EACH ROW EXECUTE FUNCTION public.validate_category_hierarchy();

-- ---------------------------------------------------------------------------
-- 4. Validate budgets only target budget-enabled expense categories
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.validate_budget_category()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = ''
AS $$
DECLARE
  v_category_type VARCHAR(20);
  v_budget_enabled BOOLEAN;
BEGIN
  SELECT c.category_type, c.budget_enabled
    INTO v_category_type, v_budget_enabled
  FROM public.categories AS c
  WHERE c.id = NEW.category_id
    AND c.user_id = NEW.user_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Category % not found for user %', NEW.category_id, NEW.user_id;
  END IF;

  IF v_category_type <> 'expense' THEN
    RAISE EXCEPTION 'Budgets can only be assigned to expense categories (got %)', v_category_type;
  END IF;

  IF v_budget_enabled IS NOT TRUE THEN
    RAISE EXCEPTION 'Budgets can only be assigned to categories with budget_enabled = true';
  END IF;

  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_budgets_validate_category
  BEFORE INSERT OR UPDATE ON public.budgets
  FOR EACH ROW EXECUTE FUNCTION public.validate_budget_category();

-- ---------------------------------------------------------------------------
-- 5. Validate transaction currency, FX conversion, category, and transfer rules
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.validate_transaction_integrity()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = ''
AS $$
DECLARE
  v_src_currency VARCHAR(3);
  v_dest_currency VARCHAR(3);
  v_cat_type VARCHAR(20);
  v_base_currency VARCHAR(3);
  v_expected_base NUMERIC(20, 4);
BEGIN
  -- Verify source account exists for this user and matches currency
  SELECT a.currency_code
    INTO v_src_currency
  FROM public.accounts AS a
  WHERE a.id = NEW.account_id
    AND a.user_id = NEW.user_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Source account % not found for user %', NEW.account_id, NEW.user_id;
  END IF;

  IF NEW.currency_code <> v_src_currency THEN
    RAISE EXCEPTION 'Transaction currency (%) must match account currency (%)',
      NEW.currency_code, v_src_currency;
  END IF;

  -- Determine user's base currency (defaults to IDR)
  SELECT COALESCE(p.base_currency, 'IDR')
    INTO v_base_currency
  FROM public.profiles AS p
  WHERE p.id = NEW.user_id;

  v_base_currency := COALESCE(v_base_currency, 'IDR');

  -- Validate / populate exchange_rate and base_amount
  IF NEW.currency_code = v_base_currency THEN
    IF NEW.exchange_rate IS NULL THEN
      NEW.exchange_rate := 1;
    ELSIF NEW.exchange_rate <> 1 THEN
      RAISE EXCEPTION 'exchange_rate must be 1 for base currency (%) transactions', v_base_currency;
    END IF;

    IF NEW.base_amount IS NULL
       OR (TG_OP = 'UPDATE' AND NEW.base_amount IS NOT DISTINCT FROM OLD.base_amount AND NEW.amount IS DISTINCT FROM OLD.amount) THEN
      NEW.base_amount := NEW.amount;
    ELSIF NEW.base_amount <> NEW.amount THEN
      RAISE EXCEPTION 'base_amount (%) must equal amount (%) for base currency (%) transactions',
        NEW.base_amount, NEW.amount, v_base_currency;
    END IF;
  ELSE
    -- Attempt automatic historical rate lookup if exchange_rate was omitted
    IF NEW.exchange_rate IS NULL THEN
      SELECT er.rate
        INTO NEW.exchange_rate
      FROM public.exchange_rates AS er
      WHERE er.base_currency = NEW.currency_code
        AND er.quote_currency = v_base_currency
        AND er.effective_at::date <= NEW.transaction_date
      ORDER BY er.effective_at DESC
      LIMIT 1;
    END IF;

    IF NEW.exchange_rate IS NOT NULL THEN
      v_expected_base := round(NEW.amount * NEW.exchange_rate, 4);
      IF NEW.base_amount IS NULL
         OR (
           TG_OP = 'UPDATE'
           AND NEW.base_amount IS NOT DISTINCT FROM OLD.base_amount
           AND (
             NEW.amount IS DISTINCT FROM OLD.amount
             OR NEW.exchange_rate IS DISTINCT FROM OLD.exchange_rate
           )
         ) THEN
        NEW.base_amount := v_expected_base;
      ELSIF NEW.base_amount <> v_expected_base THEN
        RAISE EXCEPTION 'base_amount (%) must equal round(amount * exchange_rate, 4) (%)',
          NEW.base_amount, v_expected_base;
      END IF;
    ELSIF NEW.base_amount IS NOT NULL THEN
      RAISE EXCEPTION 'exchange_rate is required when base_amount is supplied for foreign currency (%) transactions',
        NEW.currency_code;
    END IF;
  END IF;

  -- Verify category type matches transaction type when category is provided
  IF NEW.category_id IS NOT NULL THEN
    SELECT c.category_type
      INTO v_cat_type
    FROM public.categories AS c
    WHERE c.id = NEW.category_id
      AND c.user_id = NEW.user_id;

    IF NOT FOUND THEN
      RAISE EXCEPTION 'Category % not found for user %', NEW.category_id, NEW.user_id;
    END IF;

    IF v_cat_type <> NEW.type THEN
      RAISE EXCEPTION 'Category type (%) does not match transaction type (%)',
        v_cat_type, NEW.type;
    END IF;
  END IF;

  -- Verify transfer destination ownership and transfer_amount rules
  IF NEW.transfer_account_id IS NOT NULL THEN
    SELECT a.currency_code
      INTO v_dest_currency
    FROM public.accounts AS a
    WHERE a.id = NEW.transfer_account_id
      AND a.user_id = NEW.user_id;

    IF NOT FOUND THEN
      RAISE EXCEPTION 'Destination account % not found for user %',
        NEW.transfer_account_id, NEW.user_id;
    END IF;

    IF v_src_currency = v_dest_currency THEN
      IF NEW.transfer_amount IS NULL
         OR (TG_OP = 'UPDATE' AND NEW.transfer_amount IS NOT DISTINCT FROM OLD.transfer_amount AND NEW.amount IS DISTINCT FROM OLD.amount) THEN
        NEW.transfer_amount := NEW.amount;
      ELSIF NEW.transfer_amount <> NEW.amount THEN
        RAISE EXCEPTION 'transfer_amount (%) must equal amount (%) for same-currency transfers',
          NEW.transfer_amount, NEW.amount;
      END IF;
    ELSIF NEW.transfer_amount IS NULL THEN
      RAISE EXCEPTION 'transfer_amount is required for cross-currency transfers (% -> %)',
        v_src_currency, v_dest_currency;
    END IF;
  END IF;

  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_transactions_validate_integrity
  BEFORE INSERT OR UPDATE ON public.transactions
  FOR EACH ROW EXECUTE FUNCTION public.validate_transaction_integrity();

-- ---------------------------------------------------------------------------
-- 6. Validate credit_card_transactions link only to matching CC expense transactions
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.validate_credit_card_transaction()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = ''
AS $$
DECLARE
  v_tx_user_id UUID;
  v_tx_account_id UUID;
  v_tx_type VARCHAR(20);
  v_cc_user_id UUID;
  v_cc_account_id UUID;
BEGIN
  SELECT t.user_id, t.account_id, t.type
    INTO v_tx_user_id, v_tx_account_id, v_tx_type
  FROM public.transactions AS t
  WHERE t.id = NEW.transaction_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Transaction % not found', NEW.transaction_id;
  END IF;

  SELECT a.user_id, cc.account_id
    INTO v_cc_user_id, v_cc_account_id
  FROM public.credit_cards AS cc
  INNER JOIN public.accounts AS a ON a.id = cc.account_id
  WHERE cc.id = NEW.credit_card_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Credit card % not found', NEW.credit_card_id;
  END IF;

  IF v_tx_user_id <> v_cc_user_id THEN
    RAISE EXCEPTION 'Transaction and credit card must belong to the same user';
  END IF;

  IF v_tx_account_id <> v_cc_account_id THEN
    RAISE EXCEPTION 'Transaction account does not match the referenced credit card account';
  END IF;

  IF v_tx_type <> 'expense' THEN
    RAISE EXCEPTION 'credit_card_transactions can only attach to expense transactions (got %)',
      v_tx_type;
  END IF;

  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_credit_card_transactions_validate
  BEFORE INSERT OR UPDATE ON public.credit_card_transactions
  FOR EACH ROW EXECUTE FUNCTION public.validate_credit_card_transaction();

-- ---------------------------------------------------------------------------
-- 7. Helper RPC: get_account_balance
--   bank / cash: positive = asset balance
--   credit_card: positive = current outstanding liability owed
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.get_account_balance(p_account_id UUID)
RETURNS NUMERIC(20, 4)
LANGUAGE plpgsql
STABLE
SET search_path = ''
AS $$
DECLARE
  v_user_id UUID;
  v_account_type VARCHAR(30);
  v_opening_balance NUMERIC(20, 4);
  v_delta NUMERIC(20, 4);
BEGIN
  v_user_id := auth.uid();
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Authentication required';
  END IF;

  SELECT a.account_type, a.opening_balance
    INTO v_account_type, v_opening_balance
  FROM public.accounts AS a
  WHERE a.id = p_account_id
    AND a.user_id = v_user_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Account % not found for current user', p_account_id;
  END IF;

  IF v_account_type = 'credit_card' THEN
    SELECT COALESCE(
      SUM(
        CASE
          WHEN t.account_id = p_account_id THEN
            CASE t.type
              WHEN 'expense' THEN t.amount
              WHEN 'transfer' THEN t.amount
              WHEN 'income' THEN -t.amount
              WHEN 'adjustment' THEN
                CASE t.adjustment_direction
                  WHEN 'increase' THEN t.amount
                  WHEN 'decrease' THEN -t.amount
                  ELSE 0
                END
              ELSE 0
            END
          WHEN t.transfer_account_id = p_account_id THEN
            CASE t.type
              WHEN 'transfer' THEN -t.transfer_amount
              ELSE 0
            END
          ELSE 0
        END
      ),
      0
    )
      INTO v_delta
    FROM public.transactions AS t
    WHERE t.user_id = v_user_id
      AND (t.account_id = p_account_id OR t.transfer_account_id = p_account_id);
  ELSE
    SELECT COALESCE(
      SUM(
        CASE
          WHEN t.account_id = p_account_id THEN
            CASE t.type
              WHEN 'income' THEN t.amount
              WHEN 'expense' THEN -t.amount
              WHEN 'transfer' THEN -t.amount
              WHEN 'adjustment' THEN
                CASE t.adjustment_direction
                  WHEN 'increase' THEN t.amount
                  WHEN 'decrease' THEN -t.amount
                  ELSE 0
                END
              ELSE 0
            END
          WHEN t.transfer_account_id = p_account_id THEN
            CASE t.type
              WHEN 'transfer' THEN t.transfer_amount
              ELSE 0
            END
          ELSE 0
        END
      ),
      0
    )
      INTO v_delta
    FROM public.transactions AS t
    WHERE t.user_id = v_user_id
      AND (t.account_id = p_account_id OR t.transfer_account_id = p_account_id);
  END IF;

  RETURN (v_opening_balance + v_delta)::NUMERIC(20, 4);
END;
$$;

-- ---------------------------------------------------------------------------
-- 8. Atomic RPC: create_credit_card
-- Stores positive initial outstanding balance in accounts.opening_balance.
-- Returns credit_cards.id.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.create_credit_card(
  p_name VARCHAR(100),
  p_credit_limit NUMERIC,
  p_initial_outstanding_balance NUMERIC DEFAULT 0,
  p_currency_code VARCHAR(3) DEFAULT 'IDR',
  p_billing_day SMALLINT DEFAULT NULL,
  p_due_day SMALLINT DEFAULT NULL
)
RETURNS UUID
LANGUAGE plpgsql
SET search_path = ''
AS $$
DECLARE
  v_user_id UUID;
  v_account_id UUID;
  v_credit_card_id UUID;
BEGIN
  v_user_id := auth.uid();
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Authentication required';
  END IF;

  IF p_initial_outstanding_balance IS NULL OR p_initial_outstanding_balance < 0 THEN
    RAISE EXCEPTION 'p_initial_outstanding_balance must be >= 0';
  END IF;

  INSERT INTO public.accounts (
    user_id,
    name,
    account_type,
    currency_code,
    opening_balance
  )
  VALUES (
    v_user_id,
    trim(p_name),
    'credit_card',
    upper(p_currency_code),
    p_initial_outstanding_balance
  )
  RETURNING id INTO v_account_id;

  INSERT INTO public.credit_cards (
    account_id,
    credit_limit,
    billing_day,
    due_day
  )
  VALUES (
    v_account_id,
    p_credit_limit,
    p_billing_day,
    p_due_day
  )
  RETURNING id INTO v_credit_card_id;

  RETURN v_credit_card_id;
END;
$$;

-- ---------------------------------------------------------------------------
-- 9. Atomic RPC: adjust_account_balance
-- Inserts a positive-amount 'adjustment' transaction with explicit direction.
-- For credit cards, p_new_balance is the target positive outstanding balance.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.adjust_account_balance(
  p_account_id UUID,
  p_new_balance NUMERIC,
  p_reason TEXT,
  p_transaction_date DATE DEFAULT CURRENT_DATE,
  p_exchange_rate NUMERIC DEFAULT NULL
)
RETURNS UUID
LANGUAGE plpgsql
SET search_path = ''
AS $$
DECLARE
  v_user_id UUID;
  v_currency_code VARCHAR(3);
  v_current_balance NUMERIC(20, 4);
  v_delta NUMERIC(20, 4);
  v_direction VARCHAR(10);
  v_tx_id UUID;
BEGIN
  v_user_id := auth.uid();
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Authentication required';
  END IF;

  IF length(trim(COALESCE(p_reason, ''))) = 0 THEN
    RAISE EXCEPTION 'A non-empty reason is required for balance adjustments';
  END IF;

  SELECT a.currency_code
    INTO v_currency_code
  FROM public.accounts AS a
  WHERE a.id = p_account_id
    AND a.user_id = v_user_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Account % not found for current user', p_account_id;
  END IF;

  v_current_balance := public.get_account_balance(p_account_id);
  v_delta := p_new_balance - v_current_balance;

  IF v_delta = 0 THEN
    RAISE EXCEPTION 'New balance (%) equals current balance (%); no adjustment needed',
      p_new_balance, v_current_balance;
  END IF;

  v_direction := CASE WHEN v_delta > 0 THEN 'increase' ELSE 'decrease' END;

  INSERT INTO public.transactions (
    user_id,
    account_id,
    type,
    amount,
    adjustment_direction,
    currency_code,
    exchange_rate,
    transaction_date,
    description,
    notes
  )
  VALUES (
    v_user_id,
    p_account_id,
    'adjustment',
    abs(v_delta),
    v_direction,
    v_currency_code,
    p_exchange_rate,
    p_transaction_date,
    'Balance adjustment: ' || trim(p_reason),
    trim(p_reason)
  )
  RETURNING id INTO v_tx_id;

  RETURN v_tx_id;
END;
$$;
