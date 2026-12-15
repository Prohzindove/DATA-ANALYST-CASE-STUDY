<img width="640" height="360" alt="Dischem_Avatar_640x360" src="https://github.com/user-attachments/assets/a906805f-8972-4b2f-97db-b6217239d37c" />

# Dis-Chem Retail Analytics Case Study

A retail analytics case study built in Databricks. It uses 315,182 transaction lines to explain sales performance, analyse Wellness Club spending, evaluate a campaign and reconcile Marketing and legacy reports with the gold layer.

# Project objective

Answer six retail business questions and make the underlying sales data accessible through a Databricks Genie agent. The analysis covers fiscal sales by category, member spending, growth by category and store, Marketing reconciliation, campaign performance and legacy reporting.

# Tools used

| Tool | Role |
| --- | --- |
| Databricks SQL | Inspected, joined and analysed the retail data. |
| Python (pandas and Matplotlib) | Analysed results and created charts in a separate notebook. |
| Databricks Genie | Answered questions about the retail data in plain language. |
| Mermaid | Visualised how the source tables and SQL views connect. |

# Data model and joins
core_sales starts with one row per sales line. Product, store and date attributes are added through left joins. Walk-in transactions and signed returns remain in the sales data. The customer join uses the tier valid on the transaction date. The cost join selects the latest available cost dated on or before each sale and preserves the sales-line grain.

```mermaid
flowchart TD
    S["fact_sales_line"] -->|"Sales-line base"| CS["core_sales"]
    P["dim_product"] -->|"LEFT JOIN on product_key"| CS
    T["dim_store"] -->|"LEFT JOIN on store_key"| CS
    D["dim_date"] -->|"LEFT JOIN on date_key"| CS
    CS --> C["sales_with_customer"]
    M["dim_customer"] -->|"LEFT JOIN on customer_key and tier dates"| C
    C --> A["annual_member_spending"]
    C --> K["sales_with_cost"]
    G["product_cost_greg"] -->|"LEFT JOIN on product_key and cost date"| K
```
The final campaign query starts from the audience, so members without purchases stay in scope. The Marketing reconciliation uses a full outer join to retain month–category combinations found on either side. Legacy figures are attached to their report definitions by report ID.
```mermaid
flowchart TD
    CS["core_sales"] -->|"Sum sales by month and category"| MC["monthly_category_sales"]
    MC --> MR["marketing_reconciliation"]
    MK["mkt_category_month"] -->|"FULL OUTER JOIN on month and category"| MR
    CA["fact_campaign_audience"] -->|"Audience base"| MS["12-week member spend query"]
    CS -->|"LEFT JOIN on customer_key and analysis dates"| MS
    LR["legacy_reports"] -->|"Report base"| L["legacy_reporting"]
    LF["legacy_report_figures"] -->|"LEFT JOIN on report_id"| L
```
The notebook also contains a four-week campaign_sales view. The campaign figures below come from the final 12-week query.
<details>
<summary>Core sales, customer tiers and product costs</summary>CREATE OR REPLACE VIEW core_sales AS

SELECT
    s.*,
    p.* EXCEPT (product_key),
    st.* EXCEPT (store_key),
    d.* EXCEPT (date_key)

FROM fact_sales_line s

LEFT JOIN dim_product p
    ON s.product_key = p.product_key

LEFT JOIN dim_store st
    ON s.store_key = st.store_key

LEFT JOIN dim_date d
    ON s.date_key = d.date_key;

CREATE OR REPLACE VIEW sales_with_customer AS

SELECT
    s.*,
    c.tier,
    c.tier_valid_from,
    c.tier_valid_to,
    c.is_current_tier

FROM core_sales s

LEFT JOIN dim_customer c
    ON s.customer_key = c.customer_key
    AND s.date_key >= c.tier_valid_from
    AND s.date_key <= c.tier_valid_to;

CREATE OR REPLACE VIEW sales_with_cost AS

SELECT
    s.*,
    c.cost_price,
    c.as_of AS cost_date

FROM sales_with_customer s

LEFT JOIN product_cost_greg c
    ON s.product_key = c.product_key
    AND c.as_of <= s.date_key

QUALIFY ROW_NUMBER() OVER (
    PARTITION BY s.sales_line_key
    ORDER BY c.as_of DESC
) = 1;
</details><details>
<summary>Marketing and legacy reporting</summary>CREATE OR REPLACE VIEW monthly_category_sales AS

SELECT TRUNC(date_key, 'MONTH') AS month, category, SUM(net_amount) AS net_sales FROM core_sales GROUP BY TRUNC(date_key, 'MONTH'), category;

CREATE OR REPLACE VIEW marketing_reconciliation AS

SELECT
    COALESCE(s.month, m.month) AS month,
    COALESCE(s.category, m.category) AS category,
    s.net_sales,
    m.sales_value AS marketing_sales,
    m.source

FROM monthly_category_sales s

FULL OUTER JOIN mkt_category_month m
    ON s.month = m.month
    AND s.category = m.category;

CREATE OR REPLACE VIEW legacy_reporting AS

SELECT
    r.*,
    f.* EXCEPT (report_id)
FROM legacy_reports r

LEFT JOIN legacy_report_figures f
    ON r.report_id = f.report_id;
</details><details>
<summary>Final 12-week campaign analysis</summary>WITH member_spend AS (
    SELECT
        a.audience_group,
        a.customer_key,
        SUM(CASE WHEN s.date_key < DATE '2026-03-02'
            THEN s.net_amount ELSE 0 END) AS pre_spend,
        SUM(CASE WHEN s.date_key >= DATE '2026-03-02'
            THEN s.net_amount ELSE 0 END) AS post_spend
    FROM fact_campaign_audience a
    LEFT JOIN core_sales s
        ON a.customer_key = s.customer_key
        AND s.date_key >= DATE '2025-12-08'
        AND s.date_key < DATE '2026-05-25'
    WHERE a.campaign_id = 'WC-2026-03'
    GROUP BY a.audience_group, a.customer_key
)
SELECT
    audience_group,
    COUNT(*) AS customers,
    ROUND(AVG(pre_spend), 2) AS avg_pre_spend,
    ROUND(AVG(post_spend), 2) AS avg_post_spend,
    ROUND(AVG(post_spend - pre_spend), 2) AS avg_change
FROM member_spend
GROUP BY audience_group
ORDER BY audience_group;
</details>Summary of findings

# Business Question	Result
### 1. Fiscal sales by category.

The analysis covers 12 FY2026 periods and five FY2027 periods. Across all six categories, sales for the first four complete periods rose from R45.21 million in FY2026 to R53.60 million in FY2027. FY2027 P05 is partial.

### 2. Wellness Club membership and annual spending.

The customer data contains 6,240 distinct members. The 6,237 purchasing members spent R133.83 million in FY2026, averaging R21,457.59 with a median of R12,334.13.

### 3. Growth by category, store, price and volume.

Net sales reached R68.82 million, R72.37 million and R78.64 million across the three half-years. Comparing H1 2025 with H1 2026, sales rose R9.82 million (14.3%). Beauty led category growth and S026 led store growth in rand terms. The increase comprised 55.7% volume, 37.6% change in net sales per unit and 6.7% other product–store changes.

### 4. Category earnings and Marketing reconciliation.

Beauty (R60.36 million) and Dispensary (R56.88 million) led gold-layer net sales across January 2025 to June 2026. Both sources ranked categories in the same order. Dispensing fees explained R13.03 million of the R18.06 million gap.

### 5. March campaign and holdout.

The treatment group spent 18.64% more per customer than the holdout after launch. The pre/post change relative to the holdout implied R4.10 million in additional net sales under a common-trend assumption. Detecting a 5% uplift would require 7,521 customers per group under an equal-group design with 80% power and a two-sided 5% significance level.

### 6. Legacy reporting.

R09, R10 and R08 were the first retirement candidates. Counting returns as positive reproduced R01’s published March figures across all six categories and explained the R521,060.92 gap to signed March gross sales. Aligning fiscal dates and applying discounts and dispensing fees reconciled the totals to gold-layer fiscal net sales.

# Limitations
- FY2027 P05 is partial. The 4-4-5 calendar also creates periods of different lengths, so use comparable periods for performance comparisons.
- Recorded costs covered 51,915 of 315,182 sales lines (16.47%) in the cost-joined view. This limits conclusions about category profitability.
- The net sales per unit effect can reflect selling prices, discounts and dispensing fees. The decomposition assigns pairs with zero or negative net units in either period to other growth.
- The campaign estimate depends on a common spending trend without the campaign, and the sample size assumes variability similar to the March holdout. The estimate measures sales revenue. Campaign costs and margin still need to be assessed.
- The monthly reconciliation quantifies the remaining Marketing gaps. Their causes require confirmation from the reporting owner.

# Recommendations
1. Standardise monthly reporting. Use gold-layer net sales and the fiscal calendar. Investigate Marketing’s April and June differences and confirm R01’s return-sign logic before moving users to a replacement report.
2. Protect the volume gains. Identify the products and stores that drove unit growth, then check stock availability and replenishment.
3. Test before increasing the campaign budget. Confirm the eligible audience and assignment method, recalculate sample size if the design changes and assess incremental margin against campaign costs.

# Skills Gained

- **Data profiling and quality checks** - Identified missing values, duplicate keys and incomplete reporting periods. Verified that joins preserved the sales-line grain.
- **SQL and data modelling** - Built reusable Databricks views and used date-aware joins to match sales to the customer tiers and product costs valid at the time.
- **Retail sales analysis** - Compared fiscal periods, ranked category and store contributions, and separated changes in net sales into volume, net sales per unit and other effects.
- **Campaign evaluation** - Compared treatment and holdout spending before and after launch, estimated baseline-adjusted sales impact and calculated the sample size needed to detect a 5% uplift.
- **Data reconciliation** - Traced differences between Marketing, legacy reports and transaction-level data to reporting dates, returns, discounts and dispensing fees.
- **Visualisation and business communication** - Used Python charts, Mermaid diagrams and a written report to explain findings and support recommendations.
- **Natural-language analytics** - Configured a Databricks Genie agent so users could ask questions about retail data in plain language.

# Conclusion
Higher unit volume drove the largest share of sales growth. The reconciliations showed how dates, returns, discounts and dispensing fees can change reported results. The gold layer provides a traceable basis for monthly reporting, and the campaign results support a follow-up test before scaling.
