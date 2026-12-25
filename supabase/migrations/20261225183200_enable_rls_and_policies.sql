-- Migration 3: Row Level Security (RLS), least-privilege table grants, and function EXECUTE grants
-- Uses InitPlan-optimized (select auth.uid()) expressions across all policies.

-- ---------------------------------------------------------------------------
-- Enable RLS on all 11 public tables
-- ---------------------------------------------------------------------------
ALTER TABLE public.currencies ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.exchange_rates ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.accounts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.credit_cards ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.credit_card_transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.budgets ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.investments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.investment_holdings ENABLE ROW LEVEL SECURITY;

-- ---------------------------------------------------------------------------
-- Revoke blanket privileges from PUBLIC, anon, and authenticated
-- ---------------------------------------------------------------------------
REVOKE ALL ON TABLE
  public.currencies,
  public.profiles,
  public.exchange_rates,
  public.accounts,
  public.credit_cards,
  public.categories,
  public.transactions,
  public.credit_card_transactions,
  public.budgets,
  public.investments,
  public.investment_holdings
FROM PUBLIC, anon, authenticated;

-- ---------------------------------------------------------------------------
-- Least-privilege table grants for authenticated role
-- ---------------------------------------------------------------------------
GRANT SELECT ON TABLE
  public.currencies,
  public.exchange_rates
TO authenticated;

GRANT SELECT, INSERT, UPDATE ON TABLE public.profiles TO authenticated;

GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE
  public.accounts,
  public.credit_cards,
  public.categories,
  public.transactions,
  public.credit_card_transactions,
  public.budgets,
  public.investments,
  public.investment_holdings
TO authenticated;

-- ---------------------------------------------------------------------------
-- RLS Policies
-- ---------------------------------------------------------------------------
-- currencies & exchange_rates (read-only master/historical reference data)
CREATE POLICY currencies_select_authenticated
  ON public.currencies
  FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY exchange_rates_select_authenticated
  ON public.exchange_rates
  FOR SELECT
  TO authenticated
  USING (true);

-- profiles
CREATE POLICY profiles_select_own
  ON public.profiles
  FOR SELECT
  TO authenticated
  USING (id = (select auth.uid()));

CREATE POLICY profiles_insert_own
  ON public.profiles
  FOR INSERT
  TO authenticated
  WITH CHECK (id = (select auth.uid()));

CREATE POLICY profiles_update_own
  ON public.profiles
  FOR UPDATE
  TO authenticated
  USING (id = (select auth.uid()))
  WITH CHECK (id = (select auth.uid()));

-- accounts
CREATE POLICY accounts_select_own
  ON public.accounts
  FOR SELECT
  TO authenticated
  USING (user_id = (select auth.uid()));

CREATE POLICY accounts_insert_own
  ON public.accounts
  FOR INSERT
  TO authenticated
  WITH CHECK (user_id = (select auth.uid()));

CREATE POLICY accounts_update_own
  ON public.accounts
  FOR UPDATE
  TO authenticated
  USING (user_id = (select auth.uid()))
  WITH CHECK (user_id = (select auth.uid()));

CREATE POLICY accounts_delete_own
  ON public.accounts
  FOR DELETE
  TO authenticated
  USING (user_id = (select auth.uid()));

-- credit_cards (ownership derived via parent accounts row)
CREATE POLICY credit_cards_select_own
  ON public.credit_cards
  FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.accounts AS a
      WHERE a.id = credit_cards.account_id
        AND a.user_id = (select auth.uid())
    )
  );

CREATE POLICY credit_cards_insert_own
  ON public.credit_cards
  FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1
      FROM public.accounts AS a
      WHERE a.id = credit_cards.account_id
        AND a.user_id = (select auth.uid())
    )
  );

CREATE POLICY credit_cards_update_own
  ON public.credit_cards
  FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.accounts AS a
      WHERE a.id = credit_cards.account_id
        AND a.user_id = (select auth.uid())
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1
      FROM public.accounts AS a
      WHERE a.id = credit_cards.account_id
        AND a.user_id = (select auth.uid())
    )
  );

CREATE POLICY credit_cards_delete_own
  ON public.credit_cards
  FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.accounts AS a
      WHERE a.id = credit_cards.account_id
        AND a.user_id = (select auth.uid())
    )
  );

-- categories
CREATE POLICY categories_select_own
  ON public.categories
  FOR SELECT
  TO authenticated
  USING (user_id = (select auth.uid()));

CREATE POLICY categories_insert_own
  ON public.categories
  FOR INSERT
  TO authenticated
  WITH CHECK (user_id = (select auth.uid()));

CREATE POLICY categories_update_own
  ON public.categories
  FOR UPDATE
  TO authenticated
  USING (user_id = (select auth.uid()))
  WITH CHECK (user_id = (select auth.uid()));

CREATE POLICY categories_delete_own
  ON public.categories
  FOR DELETE
  TO authenticated
  USING (user_id = (select auth.uid()));

-- transactions
CREATE POLICY transactions_select_own
  ON public.transactions
  FOR SELECT
  TO authenticated
  USING (user_id = (select auth.uid()));

CREATE POLICY transactions_insert_own
  ON public.transactions
  FOR INSERT
  TO authenticated
  WITH CHECK (user_id = (select auth.uid()));

CREATE POLICY transactions_update_own
  ON public.transactions
  FOR UPDATE
  TO authenticated
  USING (user_id = (select auth.uid()))
  WITH CHECK (user_id = (select auth.uid()));

CREATE POLICY transactions_delete_own
  ON public.transactions
  FOR DELETE
  TO authenticated
  USING (user_id = (select auth.uid()));

-- credit_card_transactions (ownership verified on BOTH transaction and credit card)
CREATE POLICY credit_card_transactions_select_own
  ON public.credit_card_transactions
  FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.transactions AS t
      WHERE t.id = credit_card_transactions.transaction_id
        AND t.user_id = (select auth.uid())
    )
    AND EXISTS (
      SELECT 1
      FROM public.credit_cards AS cc
      INNER JOIN public.accounts AS a ON a.id = cc.account_id
      WHERE cc.id = credit_card_transactions.credit_card_id
        AND a.user_id = (select auth.uid())
    )
  );

CREATE POLICY credit_card_transactions_insert_own
  ON public.credit_card_transactions
  FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1
      FROM public.transactions AS t
      WHERE t.id = credit_card_transactions.transaction_id
        AND t.user_id = (select auth.uid())
    )
    AND EXISTS (
      SELECT 1
      FROM public.credit_cards AS cc
      INNER JOIN public.accounts AS a ON a.id = cc.account_id
      WHERE cc.id = credit_card_transactions.credit_card_id
        AND a.user_id = (select auth.uid())
    )
  );

CREATE POLICY credit_card_transactions_update_own
  ON public.credit_card_transactions
  FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.transactions AS t
      WHERE t.id = credit_card_transactions.transaction_id
        AND t.user_id = (select auth.uid())
    )
    AND EXISTS (
      SELECT 1
      FROM public.credit_cards AS cc
      INNER JOIN public.accounts AS a ON a.id = cc.account_id
      WHERE cc.id = credit_card_transactions.credit_card_id
        AND a.user_id = (select auth.uid())
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1
      FROM public.transactions AS t
      WHERE t.id = credit_card_transactions.transaction_id
        AND t.user_id = (select auth.uid())
    )
    AND EXISTS (
      SELECT 1
      FROM public.credit_cards AS cc
      INNER JOIN public.accounts AS a ON a.id = cc.account_id
      WHERE cc.id = credit_card_transactions.credit_card_id
        AND a.user_id = (select auth.uid())
    )
  );

CREATE POLICY credit_card_transactions_delete_own
  ON public.credit_card_transactions
  FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.transactions AS t
      WHERE t.id = credit_card_transactions.transaction_id
        AND t.user_id = (select auth.uid())
    )
    AND EXISTS (
      SELECT 1
      FROM public.credit_cards AS cc
      INNER JOIN public.accounts AS a ON a.id = cc.account_id
      WHERE cc.id = credit_card_transactions.credit_card_id
        AND a.user_id = (select auth.uid())
    )
  );

-- budgets
CREATE POLICY budgets_select_own
  ON public.budgets
  FOR SELECT
  TO authenticated
  USING (user_id = (select auth.uid()));

CREATE POLICY budgets_insert_own
  ON public.budgets
  FOR INSERT
  TO authenticated
  WITH CHECK (user_id = (select auth.uid()));

CREATE POLICY budgets_update_own
  ON public.budgets
  FOR UPDATE
  TO authenticated
  USING (user_id = (select auth.uid()))
  WITH CHECK (user_id = (select auth.uid()));

CREATE POLICY budgets_delete_own
  ON public.budgets
  FOR DELETE
  TO authenticated
  USING (user_id = (select auth.uid()));

-- investments
CREATE POLICY investments_select_own
  ON public.investments
  FOR SELECT
  TO authenticated
  USING (user_id = (select auth.uid()));

CREATE POLICY investments_insert_own
  ON public.investments
  FOR INSERT
  TO authenticated
  WITH CHECK (user_id = (select auth.uid()));

CREATE POLICY investments_update_own
  ON public.investments
  FOR UPDATE
  TO authenticated
  USING (user_id = (select auth.uid()))
  WITH CHECK (user_id = (select auth.uid()));

CREATE POLICY investments_delete_own
  ON public.investments
  FOR DELETE
  TO authenticated
  USING (user_id = (select auth.uid()));

-- investment_holdings (ownership derived via parent investments row)
CREATE POLICY investment_holdings_select_own
  ON public.investment_holdings
  FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.investments AS i
      WHERE i.id = investment_holdings.investment_id
        AND i.user_id = (select auth.uid())
    )
  );

CREATE POLICY investment_holdings_insert_own
  ON public.investment_holdings
  FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1
      FROM public.investments AS i
      WHERE i.id = investment_holdings.investment_id
        AND i.user_id = (select auth.uid())
    )
  );

CREATE POLICY investment_holdings_update_own
  ON public.investment_holdings
  FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.investments AS i
      WHERE i.id = investment_holdings.investment_id
        AND i.user_id = (select auth.uid())
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1
      FROM public.investments AS i
      WHERE i.id = investment_holdings.investment_id
        AND i.user_id = (select auth.uid())
    )
  );

CREATE POLICY investment_holdings_delete_own
  ON public.investment_holdings
  FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.investments AS i
      WHERE i.id = investment_holdings.investment_id
        AND i.user_id = (select auth.uid())
    )
  );

-- ---------------------------------------------------------------------------
-- Function EXECUTE privileges
-- ---------------------------------------------------------------------------
REVOKE ALL ON FUNCTION public.handle_new_user() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.set_updated_at() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.validate_credit_card_account() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.validate_category_hierarchy() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.validate_budget_category() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.validate_transaction_integrity() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.validate_credit_card_transaction() FROM PUBLIC, anon, authenticated;

REVOKE ALL ON FUNCTION public.get_account_balance(UUID) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_account_balance(UUID) TO authenticated;

REVOKE ALL ON FUNCTION public.create_credit_card(
  VARCHAR, NUMERIC, NUMERIC, VARCHAR, SMALLINT, SMALLINT
) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.create_credit_card(
  VARCHAR, NUMERIC, NUMERIC, VARCHAR, SMALLINT, SMALLINT
) TO authenticated;

REVOKE ALL ON FUNCTION public.adjust_account_balance(
  UUID, NUMERIC, TEXT, DATE, NUMERIC
) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.adjust_account_balance(
  UUID, NUMERIC, TEXT, DATE, NUMERIC
) TO authenticated;
