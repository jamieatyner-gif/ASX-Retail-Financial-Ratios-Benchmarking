SELECT 'companies' AS table_name, COUNT(*) AS row_count FROM companies
UNION ALL
SELECT 'income_statements', COUNT(*) FROM income_statements
UNION ALL
SELECT 'balance_sheets', COUNT(*) FROM balance_sheets
UNION ALL
SELECT 'cash_flows', COUNT(*) FROM cash_flows;

SELECT
    c.ticker,
    c.company_name,
    COUNT(DISTINCT i.period_end) AS income_years,
    COUNT(DISTINCT b.period_end) AS balance_years,
    MIN(i.period_end) AS earliest_year,
    MAX(i.period_end) AS latest_year
FROM companies c
LEFT JOIN income_statements i ON c.ticker = i.ticker
LEFT JOIN balance_sheets b ON c.ticker = b.ticker
GROUP BY c.ticker, c.company_name
ORDER BY c.ticker;

SELECT 'income_statements' AS tbl, name AS column_name FROM pragma_table_info('income_statements')
UNION ALL
SELECT 'balance_sheets', name FROM pragma_table_info('balance_sheets')
UNION ALL
SELECT 'cash_flows', name FROM pragma_table_info('cash_flows');

SELECT 'income_statements' AS tbl, name AS column_name
FROM pragma_table_info('income_statements')
WHERE name IN (
    'ticker', 'period_end', 'total_revenue', 'operating_revenue',
    'cost_of_revenue', 'gross_profit', 'ebit', 'operating_income',
    'interest_expense', 'net_income', 'tax_provision', 'pretax_income'
)
UNION ALL
SELECT 'balance_sheets', name
FROM pragma_table_info('balance_sheets')
WHERE name IN (
    'ticker', 'period_end', 'total_assets', 'current_assets',
    'cash_and_cash_equivalents', 'cash_cash_equivalents_and_short_term_investments',
    'inventory', 'accounts_receivable', 'receivables',
    'total_liabilities_net_minority_interest', 'current_liabilities',
    'accounts_payable', 'total_debt', 'stockholders_equity',
    'retained_earnings', 'working_capital', 'invested_capital'
)
UNION ALL
SELECT 'cash_flows', name
FROM pragma_table_info('cash_flows')
WHERE name IN (
    'ticker', 'period_end', 'operating_cash_flow',
    'capital_expenditure', 'free_cash_flow'
)
ORDER BY tbl, column_name;

DROP VIEW IF EXISTS vw_asx_retail_ratios;

CREATE VIEW vw_asx_retail_ratios AS
WITH base_data AS (
    SELECT
        c.ticker,
        c.company_name,
        c.industry,
        i.period_end,
        'FY' || SUBSTR(i.period_end, 3, 2) AS fiscal_year,

        -- Standardized Income Statement Items (in AUD)
        COALESCE(i.total_revenue, i.operating_revenue) AS revenue,
        i.cost_of_revenue AS cogs,
        COALESCE(i.gross_profit, COALESCE(i.total_revenue, i.operating_revenue) - i.cost_of_revenue) AS gross_profit,
        COALESCE(i.ebit, i.operating_income) AS ebit,
        ABS(i.interest_expense) AS interest_expense,
        i.net_income,

        -- Standardized Balance Sheet Items
        b.total_assets,
        b.current_assets,
        COALESCE(b.cash_cash_equivalents_and_short_term_investments, b.cash_and_cash_equivalents) AS cash_and_st_inv,
        COALESCE(b.accounts_receivable, b.receivables) AS receivables,
        b.inventory,
        b.total_liabilities_net_minority_interest AS total_liabilities,
        b.current_liabilities,
        b.accounts_payable,
        b.total_debt,
        b.stockholders_equity,
        b.invested_capital,
        b.working_capital,

        -- Cash Flow Items
        cf.free_cash_flow,
        ABS(cf.capital_expenditure) AS capex
    FROM companies c
    INNER JOIN income_statements i
        ON c.ticker = i.ticker
    LEFT JOIN balance_sheets b
        ON c.ticker = b.ticker
        AND SUBSTR(i.period_end, 1, 4) = SUBSTR(b.period_end, 1, 4)
    LEFT JOIN cash_flows cf
        ON c.ticker = cf.ticker
        AND SUBSTR(i.period_end, 1, 4) = SUBSTR(cf.period_end, 1, 4)
    WHERE SUBSTR(i.period_end, 1, 4) >= '2023'
)
SELECT
    ticker,
    company_name,
    fiscal_year,
    period_end,
    ROUND(revenue / 1000000.0, 1) AS revenue_aud_m,
    ROUND(ebit / 1000000.0, 1) AS ebit_aud_m,
    ROUND(net_income / 1000000.0, 1) AS net_income_aud_m,

    -- 1. PROFITABILITY RATIOS (%)
    ROUND((gross_profit / NULLIF(revenue, 0)) * 100.0, 2) AS gross_margin_pct,
    ROUND((ebit / NULLIF(revenue, 0)) * 100.0, 2) AS ebit_margin_pct,
    ROUND((net_income / NULLIF(revenue, 0)) * 100.0, 2) AS net_profit_margin_pct,
    ROUND((net_income / NULLIF(stockholders_equity, 0)) * 100.0, 2) AS roe_pct,
    ROUND((ebit / NULLIF(invested_capital, 0)) * 100.0, 2) AS pre_tax_roic_pct,

    -- 2. LIQUIDITY RATIOS (x)
    ROUND(current_assets / NULLIF(current_liabilities, 0), 2) AS current_ratio,
    ROUND((current_assets - COALESCE(inventory, 0)) / NULLIF(current_liabilities, 0), 2) AS quick_ratio,

    -- 3. LEVERAGE & SOLVENCY RATIOS
    ROUND(total_debt / NULLIF(stockholders_equity, 0), 2) AS debt_to_equity,
    ROUND(ebit / NULLIF(interest_expense, 0), 2) AS interest_coverage,

    -- 4. WORKING CAPITAL & CASH CONVERSION CYCLE (Days)
    ROUND((receivables / NULLIF(revenue, 0)) * 365.0, 1) AS dso_days,
    ROUND((inventory / NULLIF(cogs, 0)) * 365.0, 1) AS dio_days,
    ROUND((accounts_payable / NULLIF(cogs, 0)) * 365.0, 1) AS dpo_days,
    ROUND(
        ((receivables / NULLIF(revenue, 0)) * 365.0) +
        ((inventory / NULLIF(cogs, 0)) * 365.0) -
        ((accounts_payable / NULLIF(cogs, 0)) * 365.0),
    1) AS cash_conversion_cycle_days,

    -- 5. CASH FLOW QUALITY (%)
    ROUND((free_cash_flow / NULLIF(net_income, 0)) * 100.0, 1) AS fcf_conversion_pct
FROM base_data
ORDER BY ticker, fiscal_year;

SELECT * FROM vw_asx_retail_ratios;