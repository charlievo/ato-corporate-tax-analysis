-- ============================================================
-- ATO Corporate Tax Transparency 2023-24 — SQL Exploration
-- ============================================================
-- Run in DB Browser for SQLite against the raw imported data.
--
-- Data note: numeric fields (tax_payable, taxable_income) were
-- imported as comma-formatted text, so each query strips and casts
-- them with CAST(REPLACE(col, ',', '') AS REAL). The permanent fix
-- is applied once in the Python notebook (see analysis notebook,
-- section 4 — Cleaning).
--
-- ============================================================


-- 1. Zero-tax companies: how many large corporates paid no tax?
SELECT
    COUNT(*) AS total_companies,
    COUNT(CASE WHEN CAST(REPLACE(tax_payable, ',', '') AS REAL) = 0
               OR tax_payable IS NULL THEN 1 END) AS zero_tax_companies,
    ROUND(COUNT(CASE WHEN CAST(REPLACE(tax_payable, ',', '') AS REAL) = 0
               OR tax_payable IS NULL THEN 1 END) * 100.0 / COUNT(*), 1)
        AS zero_tax_percentage
FROM corporate_tax;


-- 2. Top 10 tax contributors by tax payable
SELECT
    company_name,
    tax_payable
FROM corporate_tax
WHERE tax_payable IS NOT NULL
ORDER BY CAST(REPLACE(tax_payable, ',', '') AS REAL) DESC
LIMIT 10;


-- 3. Compliance: average effective tax rate and share paying >= 30%
--    (companies with positive taxable income and positive tax payable)
SELECT
    ROUND(AVG(CAST(REPLACE(tax_payable, ',', '') AS REAL) /
        CAST(REPLACE(taxable_income, ',', '') AS REAL) * 100), 1)
        AS avg_effective_rate,
    COUNT(*) AS total_companies,
    COUNT(CASE WHEN ROUND(CAST(REPLACE(tax_payable, ',', '') AS REAL) /
        CAST(REPLACE(taxable_income, ',', '') AS REAL) * 100, 0) >= 30
        THEN 1 END) AS paying_30_percent_or_more,
    ROUND(COUNT(CASE WHEN ROUND(CAST(REPLACE(tax_payable, ',', '') AS REAL) /
        CAST(REPLACE(taxable_income, ',', '') AS REAL) * 100, 0) >= 30
        THEN 1 END) * 100.0 / COUNT(*), 1) AS percentage_compliant
FROM corporate_tax
WHERE CAST(REPLACE(taxable_income, ',', '') AS REAL) > 0
AND CAST(REPLACE(tax_payable, ',', '') AS REAL) > 0;


-- 4. Lowest effective tax rates: 20 companies with the lowest ETR
--    (large corporates with non-null tax payable)
SELECT
    company_name,
    ROUND((tax_payable * 100.0 / total_income), 2) AS effective_tax_rate
FROM corporate_tax
WHERE total_income > 100000000
AND tax_payable IS NOT NULL
ORDER BY effective_tax_rate ASC
LIMIT 20;


-- 5. Under-5% ETR outliers: count of companies with positive taxable
--    income paying less than 5% effective tax rate
SELECT
    COUNT(*) AS outlier_companies
FROM corporate_tax
WHERE CAST(REPLACE(taxable_income, ',', '') AS REAL) > 0
AND ROUND((CAST(REPLACE(tax_payable, ',', '') AS REAL) * 100.0 /
    CAST(REPLACE(taxable_income, ',', '') AS REAL)), 2) < 5;


-- 6. Estimated tax gap from the under-5% outliers
--    Gap = (30% of taxable income) - tax actually paid, summed.
--    NOTE: simplified estimate only — does not account for legitimate
--    deductions, offsets, or the ATO's official tax gap methodology.
SELECT
    COUNT(*) AS outlier_companies,
    ROUND(SUM(CAST(REPLACE(taxable_income, ',', '') AS REAL) * 0.30 -
        CAST(REPLACE(tax_payable, ',', '') AS REAL)) / 1000000000, 1)
        AS tax_gap_billions
FROM corporate_tax
WHERE CAST(REPLACE(taxable_income, ',', '') AS REAL) > 0
AND ROUND(CAST(REPLACE(tax_payable, ',', '') AS REAL) * 100.0 /
    CAST(REPLACE(taxable_income, ',', '') AS REAL), 2) < 5;
