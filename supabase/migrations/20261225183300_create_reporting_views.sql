-- Migration 4: Reporting views with security_invoker = true so RLS is always enforced

-- ---------------------------------------------------------------------------
-- 1. Account balances (derived from opening_balance + transactions; zero drift)
--    bank / cash: positive = asset balance
--    credit_card: positive = current outstanding liability
-- ---------------------------------------------------------------------------
CREATE OR REPLACE VIEW public.v_account_balances
WITH (security_invoker = true) AS
WITH computed AS (
  SELECT
    a.id,
    a.user_id,
    a.name,
    a.account_type,
    a.currency_code,
    COALESCE(p.base_currency, 'IDR'::VARCHAR(3)) AS base_currency,
    a.opening_balance,
    (a.opening_balance + COALESCE(ledger.delta, 0))::NUMERIC(20, 4) AS current_balance,
    lr.rate AS fx_rate,
    lr.effective_at AS fx_effective_at,
    a.is_active,
    a.created_at,
    a.updated_at
  FROM public.accounts AS a
  LEFT JOIN public.profiles AS p
    ON p.id = a.user_id
  LEFT JOIN LATERAL (
    SELECT
      SUM(
        CASE
          WHEN a.account_type = 'credit_card' THEN
            CASE
              WHEN t.account_id = a.id THEN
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
              WHEN t.transfer_account_id = a.id THEN
                CASE t.type
                  WHEN 'transfer' THEN -t.transfer_amount
                  ELSE 0
                END
              ELSE 0
            END
          ELSE
            CASE
              WHEN t.account_id = a.id THEN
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
              WHEN t.transfer_account_id = a.id THEN
                CASE t.type
                  WHEN 'transfer' THEN t.transfer_amount
                  ELSE 0
                END
              ELSE 0
            END
        END
      ) AS delta
    FROM public.transactions AS t
    WHERE t.user_id = a.user_id
      AND (t.account_id = a.id OR t.transfer_account_id = a.id)
  ) AS ledger ON true
  LEFT JOIN LATERAL (
    SELECT er.rate, er.effective_at
    FROM public.exchange_rates AS er
    WHERE er.base_currency = a.currency_code
      AND er.quote_currency = COALESCE(p.base_currency, 'IDR'::VARCHAR(3))
    ORDER BY er.effective_at DESC
    LIMIT 1
  ) AS lr ON a.currency_code <> COALESCE(p.base_currency, 'IDR'::VARCHAR(3))
)
SELECT
  c.id,
  c.user_id,
  c.name,
  c.account_type,
  c.currency_code,
  c.base_currency,
  c.opening_balance,
  c.current_balance,
  CASE
    WHEN c.account_type = 'credit_card' THEN (-c.current_balance)::NUMERIC(20, 4)
    ELSE c.current_balance
  END AS signed_net_worth_balance,
  CASE
    WHEN c.currency_code = c.base_currency THEN 1::NUMERIC(20, 10)
    ELSE c.fx_rate
  END AS latest_exchange_rate,
  CASE
    WHEN c.currency_code = c.base_currency THEN NULL::TIMESTAMPTZ
    ELSE c.fx_effective_at
  END AS rate_effective_at,
  CASE
    WHEN c.currency_code = c.base_currency THEN c.current_balance
    WHEN c.fx_rate IS NOT NULL THEN round(c.current_balance * c.fx_rate, 4)::NUMERIC(20, 4)
    ELSE NULL::NUMERIC(20, 4)
  END AS estimated_base_balance,
  CASE
    WHEN c.currency_code = c.base_currency THEN
      CASE
        WHEN c.account_type = 'credit_card' THEN (-c.current_balance)::NUMERIC(20, 4)
        ELSE c.current_balance
      END
    WHEN c.fx_rate IS NOT NULL THEN
      CASE
        WHEN c.account_type = 'credit_card' THEN (-round(c.current_balance * c.fx_rate, 4))::NUMERIC(20, 4)
        ELSE round(c.current_balance * c.fx_rate, 4)::NUMERIC(20, 4)
      END
    ELSE NULL::NUMERIC(20, 4)
  END AS estimated_base_net_worth_balance,
  c.is_active,
  c.created_at,
  c.updated_at
FROM computed AS c;

-- ---------------------------------------------------------------------------
-- 2. Credit card summaries (positive outstanding debt convention)
-- ---------------------------------------------------------------------------
CREATE OR REPLACE VIEW public.v_credit_card_summaries
WITH (security_invoker = true) AS
SELECT
  cc.id AS credit_card_id,
  ab.id AS account_id,
  ab.user_id,
  ab.name AS card_name,
  ab.currency_code,
  cc.credit_limit,
  ab.opening_balance AS initial_outstanding_balance,
  ab.current_balance AS current_outstanding_balance,
  (cc.credit_limit - ab.current_balance)::NUMERIC(20, 4) AS available_credit,
  CASE
    WHEN cc.credit_limit > 0 THEN round((ab.current_balance / cc.credit_limit) * 100, 2)
    ELSE 0::NUMERIC(20, 2)
  END AS utilization_percentage,
  cc.billing_day,
  cc.due_day,
  ab.is_active,
  cc.created_at,
  cc.updated_at
FROM public.credit_cards AS cc
INNER JOIN public.v_account_balances AS ab
  ON ab.id = cc.account_id;

-- ---------------------------------------------------------------------------
-- 3. Budget progress over arbitrary non-overlapping date ranges
-- ---------------------------------------------------------------------------
CREATE OR REPLACE VIEW public.v_budget_progress
WITH (security_invoker = true) AS
SELECT
  b.id AS budget_id,
  b.user_id,
  b.category_id,
  c.name AS category_name,
  b.currency_code,
  b.period_start,
  b.period_end,
  b.amount AS budget_amount,
  COALESCE(sp.spent_amount, 0)::NUMERIC(20, 4) AS spent_amount,
  (b.amount - COALESCE(sp.spent_amount, 0))::NUMERIC(20, 4) AS remaining_amount,
  round((COALESCE(sp.spent_amount, 0) / b.amount) * 100, 2) AS utilization_percentage,
  b.created_at,
  b.updated_at
FROM public.budgets AS b
INNER JOIN public.categories AS c
  ON c.id = b.category_id
 AND c.user_id = b.user_id
LEFT JOIN LATERAL (
  SELECT
    SUM(
      CASE
        WHEN t.currency_code = b.currency_code THEN t.amount
        ELSE COALESCE(t.base_amount, t.amount)
      END
    ) AS spent_amount
  FROM public.transactions AS t
  WHERE t.user_id = b.user_id
    AND t.category_id = b.category_id
    AND t.type = 'expense'
    AND t.transaction_date >= b.period_start
    AND t.transaction_date <= b.period_end
) AS sp ON true;

-- ---------------------------------------------------------------------------
-- 4. Monthly cashflow (strictly excludes transfers and adjustments)
-- ---------------------------------------------------------------------------
CREATE OR REPLACE VIEW public.v_monthly_cashflow
WITH (security_invoker = true) AS
SELECT
  t.user_id,
  date_trunc('month', t.transaction_date::timestamp without time zone)::date AS period_month,
  SUM(CASE WHEN t.type = 'income' THEN COALESCE(t.base_amount, 0) ELSE 0 END)::NUMERIC(20, 4) AS total_income,
  SUM(CASE WHEN t.type = 'expense' THEN COALESCE(t.base_amount, 0) ELSE 0 END)::NUMERIC(20, 4) AS total_expense,
  SUM(
    CASE
      WHEN t.type = 'income' THEN COALESCE(t.base_amount, 0)
      WHEN t.type = 'expense' THEN -COALESCE(t.base_amount, 0)
      ELSE 0
    END
  )::NUMERIC(20, 4) AS net_cashflow
FROM public.transactions AS t
WHERE t.type IN ('income', 'expense')
GROUP BY
  t.user_id,
  date_trunc('month', t.transaction_date::timestamp without time zone)::date;

-- ---------------------------------------------------------------------------
-- 5. Monthly expense breakdown by category (base currency)
-- ---------------------------------------------------------------------------
CREATE OR REPLACE VIEW public.v_category_monthly_spending
WITH (security_invoker = true) AS
SELECT
  t.user_id,
  date_trunc('month', t.transaction_date::timestamp without time zone)::date AS period_month,
  t.category_id,
  c.name AS category_name,
  COUNT(*)::BIGINT AS transaction_count,
  SUM(COALESCE(t.base_amount, 0))::NUMERIC(20, 4) AS total_spent
FROM public.transactions AS t
INNER JOIN public.categories AS c
  ON c.id = t.category_id
 AND c.user_id = t.user_id
WHERE t.type = 'expense'
GROUP BY
  t.user_id,
  date_trunc('month', t.transaction_date::timestamp without time zone)::date,
  t.category_id,
  c.name;

-- ---------------------------------------------------------------------------
-- 6. Investment portfolio overview with latest FX rate to base currency
-- ---------------------------------------------------------------------------
CREATE OR REPLACE VIEW public.v_investment_portfolio
WITH (security_invoker = true) AS
SELECT
  h.id AS holding_id,
  i.id AS investment_id,
  i.user_id,
  i.name,
  i.asset_type,
  i.ticker,
  h.quantity,
  h.lots,
  h.current_value,
  h.currency_code,
  COALESCE(p.base_currency, 'IDR'::VARCHAR(3)) AS base_currency,
  CASE
    WHEN h.currency_code = COALESCE(p.base_currency, 'IDR'::VARCHAR(3)) THEN 1::NUMERIC(20, 10)
    ELSE lr.rate
  END AS latest_exchange_rate,
  CASE
    WHEN h.currency_code = COALESCE(p.base_currency, 'IDR'::VARCHAR(3)) THEN NULL::TIMESTAMPTZ
    ELSE lr.effective_at
  END AS rate_effective_at,
  CASE
    WHEN h.currency_code = COALESCE(p.base_currency, 'IDR'::VARCHAR(3)) THEN h.current_value
    WHEN lr.rate IS NOT NULL THEN round(h.current_value * lr.rate, 4)::NUMERIC(20, 4)
    ELSE NULL::NUMERIC(20, 4)
  END AS estimated_base_value,
  h.updated_at
FROM public.investment_holdings AS h
INNER JOIN public.investments AS i
  ON i.id = h.investment_id
LEFT JOIN public.profiles AS p
  ON p.id = i.user_id
LEFT JOIN LATERAL (
  SELECT er.rate, er.effective_at
  FROM public.exchange_rates AS er
  WHERE er.base_currency = h.currency_code
    AND er.quote_currency = COALESCE(p.base_currency, 'IDR'::VARCHAR(3))
  ORDER BY er.effective_at DESC
  LIMIT 1
) AS lr ON h.currency_code <> COALESCE(p.base_currency, 'IDR'::VARCHAR(3));

-- ---------------------------------------------------------------------------
-- View privileges
-- ---------------------------------------------------------------------------
REVOKE ALL ON TABLE
  public.v_account_balances,
  public.v_credit_card_summaries,
  public.v_budget_progress,
  public.v_monthly_cashflow,
  public.v_category_monthly_spending,
  public.v_investment_portfolio
FROM PUBLIC, anon;

GRANT SELECT ON TABLE
  public.v_account_balances,
  public.v_credit_card_summaries,
  public.v_budget_progress,
  public.v_monthly_cashflow,
  public.v_category_monthly_spending,
  public.v_investment_portfolio
TO authenticated;
