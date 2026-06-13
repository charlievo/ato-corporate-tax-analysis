# Who's Paying Their Share? — ATO Corporate Tax Transparency Analysis

An analysis of corporate tax compliance among Australia's largest companies,
using the ATO's Corporate Tax Transparency Report for 2023–24.

**[View the interactive dashboard on Tableau Public →](https://public.tableau.com/views/CorporateTaxTransparency2024/Dashboard1)**

## The Question

Australia's largest corporations are required to disclose their tax information
publicly. This project examines how they met their tax obligations in 2023–24 —
who paid, who didn't, and where the gaps are.

## Data

- **Source:** [ATO Corporate Tax Transparency Report 2023–24](https://data.gov.au/data/dataset/corporate-transparency/resource/491b366b-aa6f-4b1c-b39d-cebaeeb6f874) (data.gov.au, CC BY 3.0 AU)
- **Coverage:** 4,110 corporate entities with total income of $100M or more, for the 2023–24 income year
- *Note: the source database contains multiple income years; this analysis filters
  to 2023–24, returning 4,110 entities — consistent with the ATO's published figure.*

## Method

1. **SQL (SQLite)** — data extraction and initial exploration (see `queries.sql`).
   Numeric fields were imported inconsistently — some clean, some as
   comma-formatted text — requiring selective type casting via
   `CAST(REPLACE(...))`.
2. **Python (pandas)** — cleaning, validation, and analysis. The comma-parsing
   issue was caught by cross-validating totals between SQL and Python (SQL
   initially reported a $16.3B tax gap vs the correct $22.6B).
3. **Tableau Public** — interactive dashboard telling the story across six views.

## Key Findings

- **27.6%** of large corporates paid zero tax in 2023–24
- The **top 10 contributors** paid 36.2% of all corporate tax — dominated by
  mining ($22.8B), banking ($8.3B), and energy ($3.5B)
- Most tax-paying companies cluster near the **30% statutory rate**
- **48 companies** reported positive taxable income yet paid under 5% effective
  tax rate — contributing an estimated **$5.9B** to a **$22.6B** estimated tax gap
- Company size strongly predicts tax paid in dollar terms, but **not** effective
  tax rate (r = -0.068) — large companies are not systematically taxed at higher
  or lower rates

## Recommended Focus

Targeted review of high-income, low-ETR outliers — starting with the 48 companies
contributing an estimated $5.9B to the tax gap.

## Limitations

- The tax gap is a simplified estimate (30% statutory rate × taxable income, less
  tax paid) and does not account for legitimate deductions, offsets, or the ATO's
  official tax gap methodology
- Single-year snapshot (2023–24); multi-year trends not analysed
- Industry classification applied manually to the top 10 contributors only
- Zero tax payable and low ETRs may reflect legitimate losses, deductions, or
  offsets — this analysis shows outcomes, not reasons

## Files

- `corporate_tax.ipynb` — full workflow: SQL extraction → cleaning → analysis
- `queries.sql` — initial SQL exploration in DB Browser for SQLite
- `README.md` — this file
