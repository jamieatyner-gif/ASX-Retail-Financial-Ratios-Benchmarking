# ASX Retail Corporate Financial Health & Peer Benchmarking (Python, SQLite, Power BI, Tableau)

An end-to-end financial analytics pipeline that extracts statutory financial statements for six major ASX-listed retailers, normalizes the accounting data in SQLite, computes 13 liquidity, profitability, leverage, and working capital ratios via SQL views, and visualizes peer benchmarks in Power BI.

## Business Objective
Traditional ratio analysis often evaluates a single company in isolation. This project builds an automated benchmarking framework across Australia's major grocery and specialty retail peers (**FY23–FY26**) to evaluate:
1. **Profitability & Capital Efficiency:** Contrasting high-volume, thin-margin supermarket operators against higher-margin specialty retailers.
2. **Working Capital & Cash Conversion Cycles (CCC):** Measuring how supplier payment terms (`DPO`) and inventory velocity (`DIO`) fund retail operations.
3. **Balance Sheet Resilience:** Assessing liquidity buffers (`Current` vs. `Quick` ratios) and debt servicing capacity (`Interest Coverage`).

## Tech Stack & Architecture
* **Data Extraction & ETL (`Python` — `yfinance`, `pandas`, `sqlite3`):** Automated ingestion of annual Income Statements, Balance Sheets, and Cash Flow Statements for `WOW.AX` (Woolworths), `COL.AX` (Coles), `WES.AX` (Wesfarmers), `MTS.AX` (Metcash), `JBH.AX` (JB Hi-Fi), and `SUL.AX` (Super Retail Group).
* **Data Modeling & Ratio Engine (`SQLite` / `DataGrip`):** Relational schema (`companies`, `income_statements`, `balance_sheets`, `cash_flows`) and a master SQL view (`vw_asx_retail_ratios`) using `COALESCE()` schema harmonization, `NULLIF()` zero-division protection, and standardized fiscal-year alignment (reconciling Metcash's 30 April year-end with 30 June retail reporters across FY23–FY26).
* **Executive Visualization (`Power BI`):** Two-page interactive dashboard (`Executive Benchmarking` and `Working Capital & Liquidity`) featuring dynamic peer medians, conditional data bars, and cross-filtered trend analysis.

## Key FY26 Sector Findings
* **Negative Cash Conversion Cycle Advantage:** Grocery leaders operate with negative CCCs—**Woolworths Group (-10.5 days)**, **Coles Group (-6.4 days)**, and **Metcash (-2.2 days)**—collecting cash immediately (`DSO` 2–4 days for supermarkets) while funding inventory (`DIO` 30–31 days) through supplier payables (`DPO` 40–44 days). Conversely, specialty retailer **Super Retail Group (+82.3 days)** carries substantial inventory (`DIO` 154 days).
* **Liquidity Ratio Context:** Supermarket Current Ratios (**0.54x–0.56x**) reflect rapid stock turnover rather than liquidity distress, whereas specialty retailers maintain higher current buffers (**1.04x–1.17x**) to cover slower-moving inventory.
* **Superior Capital Efficiency:** **JB Hi-Fi (42.89% Pre-Tax ROIC)** and **Wesfarmers (30.71% Pre-Tax ROIC)** lead the peer group in capital returns, supported by conservative leverage (**0.43x** and **1.59x** Debt-to-Equity) and strong interest coverage (**242.3x** and **25.1x**).

### Interactive Dashboard (Browser-Accessible)
Explore both interactive dashboard pages directly in your browser on **[Tableau Public — ASX Retail Financial Ratios Benchmarking](https://public.tableau.com/app/profile/jamie.tyner/viz/ASXRetailFinancialRatiosBenchmarking/ExecutiveBenchmarking)**.

## Repository Structure
* `extract_asx_financials.py.ipynb` — Jupyter Notebook extracting ASX financial statements and building the SQLite database.
* `create_ratios_view.sql` — SQLite view definition calculating 13 standardized financial ratios across FY23–FY26.
* `ASX Retail Sector Benchmarking.pbix` — Interactive 2-page Power BI Desktop report.
* **[Tableau Public Interactive Dashboard](https://public.tableau.com/app/profile/jamie.tyner/viz/ASXRetailFinancialRatiosBenchmarking/ExecutiveBenchmarking)** — Browser-accessible 2-page interactive dashboard (`Executive Benchmarking` & `Working Capital & Liquidity`).
* `/screenshots/` — High-resolution exports of Page 1 (`Executive Benchmarking`) and Page 2 (`Working Capital & Liquidity`).
