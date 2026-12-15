-- Databricks notebook source
-- MAGIC %md
-- MAGIC ### Loading tables

-- COMMAND ----------

USE dischem_data_analytst_interview.data;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC The above cell specified the catalog and schema that will be used for this data analysis project.

-- COMMAND ----------

SHOW TABLES;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC The above cell checks the contents of the catalog-schema. It shows that the tables successfully loaded.

-- COMMAND ----------

SELECT 'fact_sales_line' AS table_name, COUNT(*) AS total_records
FROM fact_sales_line

UNION ALL

SELECT 'fact_campaign_audience', COUNT(*)
FROM fact_campaign_audience

UNION ALL

SELECT 'dim_customer', COUNT(*)
FROM dim_customer

UNION ALL

SELECT 'dim_product', COUNT(*)
FROM dim_product

UNION ALL

SELECT 'dim_store', COUNT(*)
FROM dim_store

UNION ALL

SELECT 'dim_date', COUNT(*)
FROM dim_date

UNION ALL

SELECT 'legacy_reports', COUNT(*)
FROM legacy_reports

UNION ALL

SELECT 'legacy_report_figures', COUNT(*)
FROM legacy_report_figures

UNION ALL

SELECT 'product_cost_greg', COUNT(*)
FROM product_cost_greg

UNION ALL

SELECT 'mkt_category_month', COUNT(*)
FROM mkt_category_month;

-- COMMAND ----------

SELECT table_name, column_name, data_type
FROM dischem_data_analytst_interview.information_schema.columns
WHERE table_schema = 'data'
  AND table_name IN (
    'fact_sales_line',
    'fact_campaign_audience',
    'dim_customer',
    'dim_product',
    'dim_store',
    'dim_date',
    'legacy_reports',
    'legacy_report_figures',
    'product_cost_greg',
    'mkt_category_month'
  )
ORDER BY table_name, ordinal_position;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC The structure of each source table is inspected to understand its variables and data types, identify potential inconsistencies and establish the fields required for subsequent data integration.

-- COMMAND ----------

SELECT *
FROM fact_sales_line
LIMIT 5;

-- COMMAND ----------

SELECT *
FROM fact_campaign_audience
LIMIT 5;

-- COMMAND ----------

SELECT *
FROM dim_customer
LIMIT 5;

-- COMMAND ----------

SELECT *
FROM dim_product
LIMIT 5;

-- COMMAND ----------

SELECT *
FROM dim_store
LIMIT 5;

-- COMMAND ----------

SELECT *
FROM dim_date
LIMIT 5;

-- COMMAND ----------

SELECT *
FROM legacy_reports
LIMIT 5;

-- COMMAND ----------

SELECT *
FROM legacy_report_figures
LIMIT 5;

-- COMMAND ----------

SELECT *
FROM product_cost_greg
LIMIT 5;

-- COMMAND ----------

SELECT *
FROM mkt_category_month
LIMIT 5;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC Sample records from each source table are examined to understand the actual data values, formats, patterns and potential inconsistencies before data cleaning.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC * ### Checking for missing values 

-- COMMAND ----------

SELECT
    COUNT(*) - COUNT(sales_line_key) AS sales_line_key,
    COUNT(*) - COUNT(transaction_id) AS transaction_id,
    COUNT(*) - COUNT(date_key) AS date_key,
    COUNT(*) - COUNT(store_key) AS store_key,
    COUNT(*) - COUNT(customer_key) AS customer_key,
    COUNT(*) - COUNT(product_key) AS product_key,
    COUNT(*) - COUNT(quantity) AS quantity,
    COUNT(*) - COUNT(gross_amount) AS gross_amount,
    COUNT(*) - COUNT(discount_amount) AS discount_amount,
    COUNT(*) - COUNT(discount_funder) AS discount_funder,
    COUNT(*) - COUNT(dispensing_fee) AS dispensing_fee,
    COUNT(*) - COUNT(net_amount) AS net_amount
FROM fact_sales_line;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC The sales table contains 25,669 missing customer keys, representing 8.14% of total sales records. These missing values are expected because walk-in customers are not linked to customer profiles. The records will therefore be retained to avoid
-- MAGIC understating total sales. The discount_funder column contains 192,213 missing values, representing 60.99% of total sales records. These may be associated with sales where no discount was applied. Further investigation is required to confirm this before determining the appropriate treatment.

-- COMMAND ----------

SELECT
    COUNT(*) - COUNT(campaign_id) AS campaign_id,
    COUNT(*) - COUNT(campaign_name) As campaign_name,
    COUNT(*) - COUNT(customer_key) AS customer_key,
    COUNT(*) - COUNT(audience_group) AS audience_group,
    COUNT(*) - COUNT(sent_date) AS sent_date 
FROM fact_campaign_audience;


-- COMMAND ----------

-- MAGIC %md
-- MAGIC The campaign audience table contains 1,054 missing values in the sent_date column, representing 30.32% of total records. All other columns have no missing values.
-- MAGIC
-- MAGIC The missing dates may be associated with customers in the campaign control group who did not receive campaign communications. Further investigation is required to confirm this. All records will be retained for now.

-- COMMAND ----------

SELECT
    COUNT(*) - COUNT(customer_key) AS customer_key,
    COUNT(*) - COUNT(email_hash) AS email_hash,
    COUNT(*) - COUNT(join_date) AS join_date,
    COUNT(*) - COUNT(tier) AS tier,
    COUNT(*) - COUNT(tier_valid_from) AS tier_valid_from,
    COUNT(*) - COUNT(tier_valid_to) AS tier_valid_to,
    COUNT(*) - COUNT(is_current_tier) AS is_current_tier,
    COUNT(*) - COUNT(province) AS province,
    COUNT(*) - COUNT(age_band) AS age_band,
    COUNT(*) - COUNT(is_active) AS is_active
FROM dim_customer;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC The customer dimension table contains 8,474 records with no missing values across all ten columns. No treatment of missing values is required for this table.

-- COMMAND ----------

SELECT
    COUNT(*) - COUNT(product_key) AS product_key,
    COUNT(*) - COUNT(product_name) AS product_name,
    COUNT(*) - COUNT(category) AS category,
    COUNT(*) - COUNT(subcategory) AS subcategory,
    COUNT(*) - COUNT(is_script) AS is_script,
    COUNT(*) - COUNT(list_price) AS list_price,
    COUNT(*) - COUNT(fee_band) AS fee_band
FROM dim_product;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC The product dimension table contains 798 records, with 665 missing values in the fee_band column, representing 83.33% of total records. All other columns have no missing values.
-- MAGIC
-- MAGIC The missing values may be associated with non-prescription products that do not attract dispensing fees. Further investigation is required to confirm this assumption. All records will be retained for now.

-- COMMAND ----------

SELECT
    COUNT(*) - COUNT(store_key) AS store_key,
    COUNT(*) - COUNT(store_name) AS store_name,
    COUNT(*) - COUNT(province) AS province,
    COUNT(*) - COUNT(store_format) AS store_format,
    COUNT(*) - COUNT(opened_date) AS opened_date
FROM dim_store;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC The store dimension table contains 40 records with no missing values across all five columns. No treatment of missing values is required for this table.

-- COMMAND ----------

SELECT
    COUNT(*) - COUNT(date_key) AS date_key,
    COUNT(*) - COUNT(year) AS year,
    COUNT(*) - COUNT(month) AS month,
    COUNT(*) - COUNT(month_name) AS month_name,
    COUNT(*) - COUNT(quarter) AS quarter,
    COUNT(*) - COUNT(day_of_week) AS day_of_week,
    COUNT(*) - COUNT(is_weekend) AS is_weekend,
    COUNT(*) - COUNT(fiscal_year) AS fiscal_year,
    COUNT(*) - COUNT(fiscal_quarter) AS fiscal_quarter,
    COUNT(*) - COUNT(fiscal_period) AS fiscal_period,
    COUNT(*) - COUNT(fiscal_week) AS fiscal_week,
    COUNT(*) - COUNT(fiscal_period_label) AS fiscal_period_label
FROM dim_date;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC The date dimension table contains 547 records with no missing values across all 12 columns. No treatment of missing values is required for this table.

-- COMMAND ----------

SELECT
    COUNT(*) - COUNT(report_id) AS report_id,
    COUNT(*) - COUNT(report_name) AS report_name,
    COUNT(*) - COUNT(tool) AS tool,
    COUNT(*) - COUNT(owner_team) AS owner_team,
    COUNT(*) - COUNT(refresh) AS refresh,
    COUNT(*) - COUNT(definition) AS definition,
    COUNT(*) - COUNT(views_90d) AS views_90d,
    COUNT(*) - COUNT(last_viewed) AS last_viewed
FROM legacy_reports;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC The legacy reports table contains 12 records with no missing values across all eight columns. No treatment of missing values is required for this table.

-- COMMAND ----------

SELECT
    COUNT(*) - COUNT(report_id) AS report_id,
    COUNT(*) - COUNT(as_of) AS as_of,
    COUNT(*) - COUNT(measure) AS measure,
    COUNT(*) - COUNT(dimension) AS dimension,
    COUNT(*) - COUNT(value) AS value
FROM legacy_report_figures;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC The legacy report figures table contains 16 records with no missing values across all five columns. No treatment of missing values is required for this table.

-- COMMAND ----------

SELECT
    COUNT(*) - COUNT(product_key) AS product_key,
    COUNT(*) - COUNT(cost_price) AS cost_price,
    COUNT(*) - COUNT(as_of) AS as_of,
    COUNT(*) - COUNT(captured_by) AS captured_by,
    COUNT(*) - COUNT(note) AS note
FROM product_cost_greg;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC The product cost table contains 621 records with missing values in two columns: as_of and note. All other columns have no missing values. The as_of column contains 20 missing values, representing 3.22% of total records. These require further investigation because the date is important in determining the relevance of product costs. The note column contains 601 missing values, representing 96.78% of total records. This may be because notes are optional. All records will be retained for now, pending further investigation.

-- COMMAND ----------

SELECT
    COUNT(*) - COUNT(month) AS month,
    COUNT(*) - COUNT(category) AS category,
    COUNT(*) - COUNT(sales_value) AS sales_value,
    COUNT(*) - COUNT(source) AS source
FROM mkt_category_month;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC The marketing category monthly table contains 108 records with no missing values across all four columns. No treatment of missing values is required for this table.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC * ### Investigating the missing values
-- MAGIC
-- MAGIC We identified six columns with missing values across four tables. We already understand why customer_key contains missing values, so we only need to investigate the remaining five columns.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC - **Missing discount funders**
-- MAGIC
-- MAGIC Investigating to dertemine whether missing discount_funder values occur when no discount was applied.

-- COMMAND ----------

SELECT discount_amount, COUNT(*) AS total_records
FROM fact_sales_line
WHERE discount_funder IS NULL
GROUP BY discount_amount
ORDER BY total_records DESC;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC The investigation confirms that all 192,213 records with missing discount funders have a discount amount of zero. This indicates that a discount funder is not required when no discount is applied. The missing values are therefore expected and will be retained.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC - **Campaign sent dates**
-- MAGIC
-- MAGIC The relationship between missing sent dates and campaign audience groups is examined to determine whether the missing values are associated with customers who did not receive campaign communications.

-- COMMAND ----------

SELECT audience_group, COUNT(*) AS total_records
FROM fact_campaign_audience
WHERE sent_date IS NULL
GROUP BY audience_group;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC The investigation confirms that all 1,054 missing sent_date values belong to the holdout group. These customers did not receive campaign communications because they form the control group used to measure campaign effectiveness.
-- MAGIC
-- MAGIC The missing values are therefore expected and will be retained without replacement.

-- COMMAND ----------

DESCRIBE TABLE dim_product;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC - **Missing fee bands**
-- MAGIC
-- MAGIC The relationship between missing fee bands and prescription status is examined to determine whether the missing values are associated with non-prescription products.

-- COMMAND ----------

SELECT is_script, COUNT(*) AS total_records
FROM dim_product
WHERE fee_band IS NULL
GROUP BY is_script;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC The investigation confirms that all 665 products with missing fee bands are non-prescription products (is_script = False). Fee bands are therefore not applicable to these products. The missing values will be retained without replacement.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC - **Missing product cost date**
-- MAGIC
-- MAGIC Records with missing product cost dates are examined to determine whether other available information can explain the missing values and assess their potential impact on cost and profitability analysis.

-- COMMAND ----------

SELECT *
FROM product_cost_greg
WHERE as_of IS NULL;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC The investigation reveals that all 20 records with missing as_of dates contain cost prices and were captured by Greg. Seven records are marked as revised, while the remaining 13 have no explanatory notes.
-- MAGIC
-- MAGIC There is insufficient information to establish when these costs were applicable. The records will be retained, but the missing dates will be acknowledged as a data quality limitation when conducting profitability analysis.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC - **Missing product cost notes**
-- MAGIC
-- MAGIC The distribution of product cost notes is examined to understand the purpose of the column and determine whether missing values require treatment.

-- COMMAND ----------

SELECT note, COUNT(*) AS total_records
FROM product_cost_greg
GROUP BY note;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC The investigation reveals that 601 records have no notes, while 14 are marked as revised and six indicate supplier increases. The note column appears to provide supplementary information about product cost changes. Missing notes will therefore be retained without replacement, as they do not directly affect cost calculations.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Checking for duplicates
-- MAGIC
-- MAGIC All source tables are examined for duplicate records to identify potential data redundancy and prevent double counting during subsequent analysis.

-- COMMAND ----------

SELECT 'fact_sales_line' AS table_name,
COUNT(*) - (SELECT COUNT(*) FROM
(SELECT DISTINCT * FROM fact_sales_line)) AS duplicates
FROM fact_sales_line

UNION ALL

SELECT 'fact_campaign_audience',
COUNT(*) - (SELECT COUNT(*) FROM
(SELECT DISTINCT * FROM fact_campaign_audience))
FROM fact_campaign_audience

UNION ALL

SELECT 'dim_customer',
COUNT(*) - (SELECT COUNT(*) FROM
(SELECT DISTINCT * FROM dim_customer))
FROM dim_customer

UNION ALL

SELECT 'dim_product',
COUNT(*) - (SELECT COUNT(*) FROM
(SELECT DISTINCT * FROM dim_product))
FROM dim_product

UNION ALL

SELECT 'dim_store',
COUNT(*) - (SELECT COUNT(*) FROM
(SELECT DISTINCT * FROM dim_store))
FROM dim_store

UNION ALL

SELECT 'dim_date',
COUNT(*) - (SELECT COUNT(*) FROM
(SELECT DISTINCT * FROM dim_date))
FROM dim_date

UNION ALL

SELECT 'legacy_reports',
COUNT(*) - (SELECT COUNT(*) FROM
(SELECT DISTINCT * FROM legacy_reports))
FROM legacy_reports

UNION ALL

SELECT 'legacy_report_figures',
COUNT(*) - (SELECT COUNT(*) FROM
(SELECT DISTINCT * FROM legacy_report_figures))
FROM legacy_report_figures

UNION ALL

SELECT 'product_cost_greg',
COUNT(*) - (SELECT COUNT(*) FROM
(SELECT DISTINCT * FROM product_cost_greg))
FROM product_cost_greg

UNION ALL

SELECT 'mkt_category_month',
COUNT(*) - (SELECT COUNT(*) FROM
(SELECT DISTINCT * FROM mkt_category_month))
FROM mkt_category_month;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC The duplicate assessment confirms that all ten source tables contain no full-row duplicates. The results obtained using SQL are consistent with those obtained using Python. No records will be removed on the basis of full-row duplication.

-- COMMAND ----------

SELECT sales_line_key, COUNT(*) AS occurrences
FROM fact_sales_line
GROUP BY sales_line_key
HAVING COUNT(*) > 1;

-- COMMAND ----------

SELECT 'dim_product' AS table_name,
COUNT(*) - COUNT(DISTINCT product_key) AS duplicate_keys
FROM dim_product

UNION ALL

SELECT 'dim_store',
COUNT(*) - COUNT(DISTINCT store_key)
FROM dim_store

UNION ALL

SELECT 'dim_date',
COUNT(*) - COUNT(DISTINCT date_key)
FROM dim_date

UNION ALL

SELECT 'dim_customer',
COUNT(*) - COUNT(DISTINCT customer_key)
FROM dim_customer;

-- COMMAND ----------

SELECT customer_key, COUNT(*) AS occurrences
FROM dim_customer
GROUP BY customer_key
HAVING COUNT(*) > 1
ORDER BY occurrences DESC;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC The duplicate assessment confirms that all ten source tables contain no full-row duplicates. The results obtained using SQL are consistent with those obtained using Python. No records will be removed on the basis of full-row duplication.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC - **Cheking key uniqueness**
-- MAGIC
-- MAGIC The grain of each source table is considered to establish what each record represents and identify the expected unique keys. Key uniqueness checks are conducted to identify unintended duplication and prevent double counting during data integration and analysis.

-- COMMAND ----------

SELECT customer_key, tier, tier_valid_from, tier_valid_to, is_current_tier
FROM dim_customer
WHERE customer_key IN (
    SELECT customer_key
    FROM dim_customer
    GROUP BY customer_key
    HAVING COUNT(*) > 1
)
ORDER BY customer_key, tier_valid_from;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC %md
-- MAGIC ### Table grain and expected keys
-- MAGIC
-- MAGIC The grain of each source table is considered to establish what each record represents and identify potential unique keys.
-- MAGIC
-- MAGIC | Table | Expected Grain | Proposed Unique Key |
-- MAGIC |---|---|---|
-- MAGIC | fact_sales_line | One sales line | sales_line_key |
-- MAGIC | fact_campaign_audience | One customer per campaign | campaign_id + customer_key |
-- MAGIC | dim_customer | One customer membership version | customer_key + tier_valid_from |
-- MAGIC | dim_product | One product | product_key |
-- MAGIC | dim_store | One store | store_key |
-- MAGIC | dim_date | One calendar day | date_key |
-- MAGIC | legacy_reports | One report | report_id |
-- MAGIC | legacy_report_figures | One reported figure per date, measure and dimension | report_id + as_of + measure + dimension |
-- MAGIC | product_cost_greg | One product cost record | product_key (subject to verification) |
-- MAGIC | mkt_category_month | One category sales figure per month and source | month + category + source |
-- MAGIC
-- MAGIC The proposed keys will be validated through key uniqueness checks.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Validation of key uniqueness
-- MAGIC
-- MAGIC The proposed unique keys across all ten source tables are validated to identify repeated identifiers and determine
-- MAGIC whether each record can be uniquely identified at its expected grain.

-- COMMAND ----------

SELECT 'fact_sales_line' AS table_name,
COUNT(*) - COUNT(DISTINCT sales_line_key) AS repeated_keys
FROM fact_sales_line

UNION ALL

SELECT 'fact_campaign_audience',
COUNT(*) - COUNT(DISTINCT campaign_id, customer_key)
FROM fact_campaign_audience

UNION ALL

SELECT 'dim_customer',
COUNT(*) - COUNT(DISTINCT customer_key, tier_valid_from)
FROM dim_customer

UNION ALL

SELECT 'dim_product',
COUNT(*) - COUNT(DISTINCT product_key)
FROM dim_product

UNION ALL

SELECT 'dim_store',
COUNT(*) - COUNT(DISTINCT store_key)
FROM dim_store

UNION ALL

SELECT 'dim_date',
COUNT(*) - COUNT(DISTINCT date_key)
FROM dim_date

UNION ALL

SELECT 'legacy_reports',
COUNT(*) - COUNT(DISTINCT report_id)
FROM legacy_reports

UNION ALL

SELECT 'legacy_report_figures',
COUNT(*) - COUNT(DISTINCT report_id, as_of, measure, dimension)
FROM legacy_report_figures

UNION ALL

SELECT 'product_cost_greg',
COUNT(*) - COUNT(DISTINCT product_key)
FROM product_cost_greg

UNION ALL

SELECT 'mkt_category_month',
COUNT(*) - COUNT(DISTINCT month, category, source)
FROM mkt_category_month;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC Nine of the ten tables have unique keys at their proposed grain. Only product_cost_greg requires further investigation.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Investigating repeated product cost keys
-- MAGIC The product cost table contains repeated product keys. These records are investigated to determine whether they represent historical cost changes or data quality issues.

-- COMMAND ----------

SELECT *
FROM product_cost_greg
WHERE product_key IN (
    SELECT product_key
    FROM product_cost_greg
    GROUP BY product_key
    HAVING COUNT(*) > 1
)
ORDER BY product_key, as_of;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC The product cost table contains 621 records representing 575 distinct product keys, with 46 additional occurrences. Further investigation reveals that repeated product keys are associated with different cost prices and cost dates. Some records contain notes indicating cost revisions and supplier increases. However, missing cost dates make it difficult to establish the chronological order of certain cost records. The records will be retained for now, and appropriate cost selection rules will be required during profitability analysis to prevent double counting.

-- COMMAND ----------

SELECT product_key, as_of, COUNT(*) AS occurrences
FROM product_cost_greg
GROUP BY product_key, as_of
HAVING COUNT(*) > 1;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC The combination of product_key and as_of contains no repeated values. This indicates that individual product cost records can be distinguished using these two columns.
-- MAGIC
-- MAGIC However, the presence of 20 missing cost dates prevents this combination from being considered a fully valid primary key. This limitation will be considered when selecting applicable product costs during profitability analysis.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Summary of key uniqueness assessment
-- MAGIC
-- MAGIC The key uniqueness assessment confirms that there are no repeated combinations of the selected keys.
-- MAGIC
-- MAGIC Repeated customer and product cost identifiers are associated with historical membership records and different product cost records, respectively.
-- MAGIC
-- MAGIC All records will be retained. Appropriate joining and cost selection conditions will be required to prevent double counting.
-- MAGIC
-- MAGIC The missing dates in the product cost table remain a data quality limitation.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Data Validation and Consistency Checks
-- MAGIC
-- MAGIC Data validation is conducted to identify invalid, illogical or inconsistent values that may affect the accuracy and reliability of the analysis.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC - **Numerical Data Validation**
-- MAGIC
-- MAGIC Numerical variables in the sales table are examined to identify potentially invalid values and unusual transactions that require further investigation.

-- COMMAND ----------

SELECT
    MIN(quantity) AS min_quantity,
    MAX(quantity) AS max_quantity,
    MIN(gross_amount) AS min_gross,
    MAX(gross_amount) AS max_gross,
    MIN(discount_amount) AS min_discount,
    MAX(discount_amount) AS max_discount,
    MIN(dispensing_fee) AS min_fee,
    MAX(dispensing_fee) AS max_fee,
    MIN(net_amount) AS min_net,
    MAX(net_amount) AS max_net
FROM fact_sales_line;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC The numerical assessment reveals both positive and negative values across quantity, gross amount, discount amount, dispensing fee and net amount. Negative values may represent legitimate product returns, refunds or transaction reversals. Further investigation is required before determining whether these records constitute data quality issues.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Investigation of negative values
-- MAGIC Transactions with negative numerical values are examined to determine whether they are consistent with product returns and transaction reversals.

-- COMMAND ----------

SELECT quantity, gross_amount, discount_amount,
       dispensing_fee, net_amount
FROM fact_sales_line
WHERE quantity < 0
   OR gross_amount < 0
   OR discount_amount < 0
   OR dispensing_fee < 0
   OR net_amount < 0
LIMIT 20;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC The sample of 20 records reveals that negative quantities are accompanied by negative gross and net amounts.Applicable discounts and dispensing fees are also reversed. This pattern is consistent with legitimate product returns or transaction reversals. Further validation across the entire sales table is required before drawing a conclusion.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC # Validation of transaction sign consistency
-- MAGIC
-- MAGIC Transaction quantities and monetary amounts are examined across the entire sales table to identify inconsistent signs between sales and return transactions.

-- COMMAND ----------

SELECT
    COUNT(CASE WHEN quantity < 0 THEN 1 END) AS return_records,

    COUNT(CASE WHEN quantity > 0 THEN 1 END) AS sale_records,

    COUNT(CASE WHEN quantity = 0 THEN 1 END) AS zero_quantity,

    COUNT(CASE WHEN quantity < 0 AND
        (gross_amount > 0 OR discount_amount > 0
         OR dispensing_fee > 0 OR net_amount > 0)
        THEN 1 END) AS inconsistent_returns,

    COUNT(CASE WHEN quantity > 0 AND
        (gross_amount < 0 OR discount_amount < 0
         OR dispensing_fee < 0 OR net_amount < 0)
        THEN 1 END) AS inconsistent_sales

FROM fact_sales_line;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC The transaction sign validation identified 308,760 positive sales lines and 6,422 negative sales lines consistent with product returns or transaction reversals. No zero quantities or inconsistent transaction signs were identified.
-- MAGIC
-- MAGIC All records will be retained to ensure that net sales and profitability calculations account for returns.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Validation of net sales calculation
-- MAGIC Net sales = gross amount-discount amount + dispensing fee
-- MAGIC
-- MAGIC The recorded net amount is compared with the calculated net amount to identify inconsistencies in the sales calculation across all transaction lines.

-- COMMAND ----------

SELECT COUNT(*) AS inconsistent_net_amount
FROM fact_sales_line
WHERE ABS(
    net_amount -
    (gross_amount - discount_amount + dispensing_fee)
) > 0.01;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC The net sales calculation validation identified no discrepancies exceeding the one-cent tolerance across all 315,182 sales records. The recorded net_amount is consistent with the business formula of gross amount less discount amount plus
-- MAGIC dispensing fee. The existing net_amount column will therefore be retained and used for subsequent sales analysis.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Validation of discount amount
-- MAGIC
-- MAGIC Discount amounts are compared with gross amounts
-- MAGIC to identify transactions where the discount exceeds
-- MAGIC the original gross transaction value.

-- COMMAND ----------

SELECT COUNT(*) AS excessive_discounts
FROM fact_sales_line
WHERE ABS(discount_amount) > ABS(gross_amount);

-- COMMAND ----------

-- MAGIC %md
-- MAGIC
-- MAGIC The discount validation identified no transactions where the absolute discount amount exceeded the absolute gross transaction amount. No corrective action is required.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Validation of product price and cost
-- MAGIC Product list prices and recorded cost prices are examined to identify zero or negative values that may affect revenue and profitability analysis.

-- COMMAND ----------

SELECT 'dim_product' AS table_name,
    MIN(list_price) AS minimum_price,
    MAX(list_price) AS maximum_price,
    COUNT(CASE WHEN list_price = 0 THEN 1 END) AS zero_values,
    COUNT(CASE WHEN list_price < 0 THEN 1 END) AS negative_values
FROM dim_product

UNION ALL

SELECT 'product_cost_greg',
    MIN(cost_price),
    MAX(cost_price),
    COUNT(CASE WHEN cost_price = 0 THEN 1 END),
    COUNT(CASE WHEN cost_price < 0 THEN 1 END)
FROM product_cost_greg;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC The product price and cost validation identified no zero or negative values in the product list prices and recorded cost prices. All price and cost records will be retained, as no invalid values were identified based on this validation rule.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Validating date range
-- MAGIC The date dimension is examined to establish the calendar and fiscal periods covered by the dataset. This is important for time-based sales analysis and fiscal period comparisons.

-- COMMAND ----------

SELECT
    MIN(date_key) AS earliest_date,
    MAX(date_key) AS latest_date,
    MIN(fiscal_year) AS earliest_fiscal_year,
    MAX(fiscal_year) AS latest_fiscal_year
FROM dim_date;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC The date dimension covers the period from 1 January 2025 to 1 July 2026, spanning fiscal years 2025 to 2027. The existing fiscal year and fiscal period classifications will be used for fiscal reporting and sales comparisons to maintain consistency with the business calendar.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC #### Date consistency validation
-- MAGIC
-- MAGIC Sales dates, customer membership validity periods and campaign dates are examined to identify chronological inconsistencies that may affect the analysis.

-- COMMAND ----------

SELECT
    MIN(date_key) AS earliest_sales_date,
    MAX(date_key) AS latest_sales_date
FROM fact_sales_line;

-- COMMAND ----------

SELECT COUNT(*) AS invalid_membership_dates
FROM dim_customer
WHERE tier_valid_from > tier_valid_to;

-- COMMAND ----------

SELECT
    MIN(sent_date) AS earliest_campaign_date,
    MAX(sent_date) AS latest_campaign_date,
    COUNT(CASE WHEN sent_date < '2025-01-01'
        OR sent_date > '2026-07-01'
        THEN 1 END) AS dates_outside_range
FROM fact_campaign_audience;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC
-- MAGIC The date validation confirms that sales transactions cover the period from 1 January 2025 to 1 July 2026, consistent with the date dimension coverage.
-- MAGIC
-- MAGIC No invalid customer membership date sequences were identified.
-- MAGIC
-- MAGIC All recorded campaign send dates fall on 2 March 2026 and are within the dataset's calendar coverage.
-- MAGIC
-- MAGIC No corrective action is required based on these date validation checks.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC #### Checking for categorical consistency
-- MAGIC Categorical variables are examined to identify inconsistent labels, spelling variations and unexpected classifications that may affect business analysis.

-- COMMAND ----------

SELECT 'Product category' AS variable,
       category AS category_value,
       COUNT(*) AS frequency
FROM dim_product
GROUP BY category

UNION ALL

SELECT 'Membership tier',
       tier,
       COUNT(*)
FROM dim_customer
GROUP BY tier

UNION ALL

SELECT 'Campaign audience group',
       audience_group,
       COUNT(*)
FROM fact_campaign_audience
GROUP BY audience_group

ORDER BY variable, category_value;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC The categorical assessment identified six product categories, four customer membership tiers and two campaign audience groups.
-- MAGIC
-- MAGIC No inconsistent labels, spelling variations or unexpected classifications were identified. The existing categorical values will be retained for subsequent analysis.
-- MAGIC

-- COMMAND ----------

-- MAGIC %md
-- MAGIC #### Checking for referential integrity
-- MAGIC
-- MAGIC Related keys across the source tables are examined to identify unmatched records that may affect data integration, completeness and the accuracy of subsequent business analysis.

-- COMMAND ----------

SELECT 'Sales - Product' AS relationship,
       COUNT(*) AS unmatched_records
FROM fact_sales_line
WHERE product_key NOT IN
    (SELECT product_key FROM dim_product)

UNION ALL

SELECT 'Sales - Store', COUNT(*)
FROM fact_sales_line
WHERE store_key NOT IN
    (SELECT store_key FROM dim_store)

UNION ALL

SELECT 'Sales - Date', COUNT(*)
FROM fact_sales_line
WHERE date_key NOT IN
    (SELECT date_key FROM dim_date)

UNION ALL

SELECT 'Sales - Customer', COUNT(*)
FROM fact_sales_line
WHERE customer_key IS NOT NULL
AND customer_key NOT IN
    (SELECT customer_key FROM dim_customer)

UNION ALL

SELECT 'Campaign - Customer', COUNT(*)
FROM fact_campaign_audience
WHERE customer_key NOT IN
    (SELECT customer_key FROM dim_customer)

UNION ALL

SELECT 'Cost - Product', COUNT(*)
FROM product_cost_greg
WHERE product_key NOT IN
    (SELECT product_key FROM dim_product)

UNION ALL

SELECT 'Legacy Figures - Reports', COUNT(*)
FROM legacy_report_figures
WHERE report_id NOT IN
    (SELECT report_id FROM legacy_reports)

UNION ALL

SELECT 'Product - Cost Coverage', COUNT(*)
FROM dim_product
WHERE product_key NOT IN
    (SELECT product_key FROM product_cost_greg);

-- COMMAND ----------

-- MAGIC %md
-- MAGIC The referential integrity assessment identified no unmatched records across the seven key-matching relationships examined. However, 223 of the 798 products have no corresponding cost records, representing 27.94% of the product range.
-- MAGIC
-- MAGIC This incomplete cost coverage represents a limitation for profitability analysis. All products will be retained, and missing costs will be addressed through appropriate analytical assumptions.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Summary of data validation
-- MAGIC
-- MAGIC | Validation Check | Key Finding |
-- MAGIC |---|---|
-- MAGIC | Numerical values | Negative sales values are consistent with returns |
-- MAGIC | Transaction signs | No inconsistent transaction signs |
-- MAGIC | Net sales calculation | No discrepancies exceeding one cent |
-- MAGIC | Discount amounts | No excessive discounts |
-- MAGIC | Product prices and costs | No zero or negative prices |
-- MAGIC | Sales date range | 1 January 2025 to 1 July 2026 |
-- MAGIC | Membership dates | No reversed validity periods |
-- MAGIC | Campaign dates | All recorded send dates within the calendar coverage |
-- MAGIC | Categorical consistency | No apparent inconsistent labels |
-- MAGIC | Referential integrity | No unmatched keys across the seven relationships |
-- MAGIC | Product cost coverage | 223 products without cost records |
-- MAGIC
-- MAGIC The validation checks indicate that the core sales data is internally consistent and suitable for subsequent analysis.
-- MAGIC
-- MAGIC Incomplete product cost coverage and missing cost dates remain important data quality limitations. These will be considered during data integration and profitability analysis.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC # Data Cleaning
-- MAGIC - Our data cleaning decisions are informed by the findings from data inspection and validation.
-- MAGIC
-- MAGIC - The missing values identified in customer keys, discount funders, campaign send dates and fee bands have identifiable business explanations and will therefore be retained.
-- MAGIC
-- MAGIC - Historical customer membership records, repeated product cost records and negative sales transactions will also be retained.
-- MAGIC
-- MAGIC - No full-row duplicates or invalid numerical values requiring removal were identified during the validation checks.
-- MAGIC
-- MAGIC - Missing product costs and missing cost dates will be treated as data quality limitations and addressed during data integration and profitability analysis.
-- MAGIC
-- MAGIC - The original source tables will remain unchanged to preserve data integrity and traceability.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC # Data Integration and Table Relationships
-- MAGIC
-- MAGIC Data integration involves combining related source tables to create a consistent foundation for business analysis and reporting.
-- MAGIC
-- MAGIC Table relationships, record granularity and joining conditions are considered to preserve data integrity and prevent double counting.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Data Integration Strategy
-- MAGIC
-- MAGIC The fact_sales_line table will serve as the central
-- MAGIC table for sales analysis.
-- MAGIC
-- MAGIC The source tables will be integrated in stages based
-- MAGIC on their relationships, granularity and analytical
-- MAGIC purpose.
-- MAGIC
-- MAGIC | Integration | Joining Key | Join Type |
-- MAGIC |---|---|---|
-- MAGIC | Sales and Product | product_key | LEFT JOIN |
-- MAGIC | Sales and Store | store_key | LEFT JOIN |
-- MAGIC | Sales and Date | date_key | LEFT JOIN |
-- MAGIC | Sales and Customer | customer_key and membership validity dates | LEFT JOIN |
-- MAGIC | Sales and Product Cost | product_key and applicable cost date | LEFT JOIN |
-- MAGIC | Campaign and Customer Sales | customer_key and relevant analysis period | LEFT JOIN from campaign audience |
-- MAGIC | Legacy Reports and Figures | report_id | LEFT JOIN |
-- MAGIC | Marketing and Aggregated Sales | month and category | FULL OUTER JOIN |
-- MAGIC
-- MAGIC - LEFT JOINs will primarily be used to preserve all sales records, including walk-in transactions and products without corresponding cost information.
-- MAGIC
-- MAGIC - Historical customer membership records and multiple product cost records will require additional date-based joining conditions to prevent duplication.
-- MAGIC
-- MAGIC - Marketing and legacy reporting data will be integrated separately at the appropriate reporting granularity to prevent double counting.
-- MAGIC
-- MAGIC - Record counts and sales totals will be compared before
-- MAGIC and after integration to confirm that data integrity
-- MAGIC has been maintained.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Creating the core sales dataset
-- MAGIC The sales fact table is integrated with the product, store and date dimensions using LEFT JOINs.
-- MAGIC
-- MAGIC This integration enriches sales transactions with product, store, calendar and fiscal information while preserving the original sales line granularity.
-- MAGIC
-- MAGIC The resulting dataset will serve as the foundation for subsequent sales analysis and reporting.

-- COMMAND ----------

CREATE OR REPLACE VIEW core_sales AS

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

-- COMMAND ----------

-- MAGIC %md
-- MAGIC - **Checking to see if the core sales table was created**

-- COMMAND ----------

SELECT *
FROM core_sales
LIMIT 5;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC #### Validation of the core sales dataset
-- MAGIC
-- MAGIC Record counts, unique sales line identifiers and total net sales are compared before and after integration to ensure that the joins have not introduced duplication, data loss or changes in sales totals.

-- COMMAND ----------

SELECT 'Before integration' AS stage,
       COUNT(*) AS total_records,
       COUNT(DISTINCT sales_line_key) AS unique_sales_lines,
       ROUND(SUM(net_amount), 2) AS total_net_sales
FROM fact_sales_line

UNION ALL

SELECT 'After integration',
       COUNT(*),
       COUNT(DISTINCT sales_line_key),
       ROUND(SUM(net_amount), 2)
FROM core_sales;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC The core sales integration successfully preserved all 315,182 sales records and unique sales line identifiers. Total net sales remained unchanged at R220,248,575.80. The integration introduced no record duplication, data loss or changes in total net sales.
-- MAGIC
-- MAGIC The core sales dataset will serve as the foundation for subsequent data integration and business analysis.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC #### Customer integration
-- MAGIC
-- MAGIC Customer membership information is integrated with the core sales dataset using customer identifiers and membership validity dates. A date-aware joining approach is adopted because the customer dimension contains historical membership records. This ensures that sales transactions are matched to the applicable membership tier at the time of purchase while retaining walk-in transactions.

-- COMMAND ----------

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

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Validation of customer integration
-- MAGIC The integrated dataset is validated to ensure that historical customer membership records have not introduced sales duplication or data loss. Record counts, unique sales line identifiers, net sales totals and unmatched membership records are examined.
-- MAGIC
-- MAGIC

-- COMMAND ----------

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT sales_line_key) AS unique_sales_lines,
    ROUND(SUM(net_amount), 2) AS total_net_sales,

    COUNT(CASE WHEN customer_key IS NULL
        THEN 1 END) AS walk_in_records,

    COUNT(CASE WHEN customer_key IS NOT NULL
        AND tier IS NULL
        THEN 1 END) AS unmatched_membership_records

FROM sales_with_customer;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC The customer integration successfully preserved all 315,182 sales records and total net sales of R220,248,575.80. All registered customer transactions were matched to an applicable membership record based on the transaction date. The 25,669 walk-in sales records were also retained. No sales duplication or data loss was identified following customer integration.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC %md
-- MAGIC ### Product cost integration
-- MAGIC
-- MAGIC - **Product Cost Selection Strategy**
-- MAGIC
-- MAGIC - Product cost integration requires a date-aware approach because some products have multiple recorded cost prices. The most recent dated cost recorded on or before the transaction date will be selected.
-- MAGIC
-- MAGIC - Undated cost records will be retained in the source data but excluded from date-based cost matching.
-- MAGIC
-- MAGIC - Sales records without an applicable product cost will be retained and flagged as having missing costs.
-- MAGIC
-- MAGIC - The as_of date is assumed to represent the date from which a recorded cost can be applied until a subsequent dated cost becomes available.
-- MAGIC
-- MAGIC - This assumption and incomplete cost coverage represent limitations of the profitability analysis.

-- COMMAND ----------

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

-- COMMAND ----------

-- MAGIC %md
-- MAGIC - **Preview sales with cost**

-- COMMAND ----------

SELECT sales_line_key, product_key, date_key,
       cost_price, cost_date
FROM sales_with_cost
LIMIT 10;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC
-- MAGIC #### Validation of product cost integration
-- MAGIC
-- MAGIC The integrated dataset is examined to confirm that all sales records and net sales totals have been preserved.
-- MAGIC
-- MAGIC Transaction-level cost coverage is also assessed to establish the extent of missing applicable costs and its implications for profitability analysis.

-- COMMAND ----------

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT sales_line_key) AS unique_sales_lines,
    ROUND(SUM(net_amount), 2) AS total_net_sales,
    COUNT(cost_price) AS records_with_cost,
    COUNT(*) - COUNT(cost_price) AS records_without_cost,
    ROUND(COUNT(cost_price) * 100.0 / COUNT(*), 2)
        AS cost_coverage_percentage
FROM sales_with_cost;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC The product cost integration successfully preserved all 315,182 sales records and total net sales of R220,248,575.80. However, only 51,915 sales records (16.47%) were matched to applicable dated product costs.
-- MAGIC
-- MAGIC The remaining 263,267 records (83.53%) have no applicable costs under the adopted date-based cost selection strategy. This represents a significant limitation for profitability analysis and requires consideration of alternative cost estimation approaches.
-- MAGIC
-- MAGIC Missing costs will not be treated as zero.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Campaign data integration
-- MAGIC
-- MAGIC The campaign audience table will serve as the starting table for campaign performance analysis. Customer sales will be aggregated at customer level for the relevant campaign analysis period before integration.
-- MAGIC
-- MAGIC A LEFT JOIN will be used to retain all treatment and holdout participants, including customers who made no purchases during the analysis period. This approach preserves the campaign audience granularity and prevents double counting.
-- MAGIC
-- MAGIC Customer sales are aggregated over equal 28-day pre-campaign and post-campaign periods. The campaign send date of 2 March 2026 is used as the reference point.
-- MAGIC
-- MAGIC The aggregated sales are integrated with the campaign audience table to retain all participants, including those who made no purchases. The 28-day measurement window is an analytical assumption adopted to support consistent comparison.

-- COMMAND ----------

SELECT campaign_id, campaign_name,
       audience_group, COUNT(*) AS audience_size
FROM fact_campaign_audience
GROUP BY campaign_id, campaign_name, audience_group;

-- COMMAND ----------

CREATE OR REPLACE VIEW campaign_sales AS

SELECT
    c.campaign_id,
    c.campaign_name,
    c.customer_key,
    c.audience_group,
    c.sent_date,

    SUM(CASE
        WHEN s.date_key BETWEEN '2026-02-02' AND '2026-03-01'
        THEN s.net_amount ELSE 0
    END) AS pre_campaign_sales,

    SUM(CASE
        WHEN s.date_key BETWEEN '2026-03-02' AND '2026-03-29'
        THEN s.net_amount ELSE 0
    END) AS post_campaign_sales

FROM fact_campaign_audience c

LEFT JOIN core_sales s
    ON c.customer_key = s.customer_key
    AND s.date_key BETWEEN '2026-02-02' AND '2026-03-29'

GROUP BY
    c.campaign_id,
    c.campaign_name,
    c.customer_key,
    c.audience_group,
    c.sent_date;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC - **Preview output**

-- COMMAND ----------

SELECT * FROM campaign_sales
LIMIT 5;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Validation of campaign integration
-- MAGIC The integrated campaign dataset is validated to ensure that all original campaign participants have been retained.
-- MAGIC
-- MAGIC Record counts, unique customers and audience group distributions are examined to identify potential duplication or loss of records.

-- COMMAND ----------

SELECT
    audience_group,
    COUNT(*) AS total_records,
    COUNT(DISTINCT customer_key) AS unique_customers
FROM campaign_sales
GROUP BY audience_group;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC The campaign integration successfully retained all 3,476 campaign participants, comprising 1,054 holdout and 2,422 treatment participants.
-- MAGIC
-- MAGIC The total record counts and unique customer counts are identical within each audience group, confirming that no duplication or loss of participants occurred during integration.
-- MAGIC
-- MAGIC The integrated dataset is suitable for subsequent campaign performance analysis, subject to the adopted measurement period assumptions.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Confirming marketing data granularity
-- MAGIC The marketing dataset is examined to confirm its reporting sources and the uniqueness of month and category combinations. This ensures that the subsequent integration does not duplicate aggregated sales figures.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC - **Checking reporting source**

-- COMMAND ----------

SELECT source, COUNT(*) AS total_records
FROM mkt_category_month
GROUP BY source;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC - **Check month and category uniqueness**

-- COMMAND ----------

SELECT month, category, COUNT(*) AS total_records
FROM mkt_category_month
GROUP BY month, category
HAVING COUNT(*) > 1;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC The marketing dataset contains no duplicate month and category combinations. This confirms that month and category can be used together as integration keys without duplicating aggregated sales figures.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC #### Aggregating sales data
-- MAGIC
-- MAGIC The core sales dataset is aggregated by calendar month and product category to align its granularity with the marketing dataset. 
-- MAGIC Net sales are summed for each month and category combination to facilitate subsequent reconciliation.

-- COMMAND ----------

CREATE OR REPLACE VIEW monthly_category_sales AS

SELECT TRUNC(date_key, 'MONTH') AS month, category, SUM(net_amount) AS net_sales FROM core_sales GROUP BY TRUNC(date_key, 'MONTH'), category;

-- COMMAND ----------

SELECT *
FROM monthly_category_sales
ORDER BY month, category
LIMIT 10;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Marketing and sales integration
-- MAGIC The aggregated monthly sales dataset is integrated with the marketing dataset using month and category as the joining keys. A FULL OUTER JOIN is applied to preserve records from both datasets and identify any differences in reporting coverage. The original sales measures are retained separately to support subsequent reconciliation.

-- COMMAND ----------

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

-- COMMAND ----------

SELECT *
FROM marketing_reconciliation
ORDER BY month, category
LIMIT 10;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Validation of marketing integration
-- MAGIC The integrated dataset is validated to confirm the preservation of sales totals, marketing records and month-category granularity. Unmatched records are identified to establish potential differences in reporting coverage.

-- COMMAND ----------

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT month, category) AS unique_records,
    ROUND(SUM(net_sales), 2) AS total_net_sales,
    COUNT(marketing_sales) AS marketing_records,
    COUNT(*) - COUNT(net_sales) AS missing_net_sales,
    COUNT(*) - COUNT(marketing_sales) AS missing_marketing_sales
FROM marketing_reconciliation;

-- COMMAND ----------

SELECT *
FROM marketing_reconciliation
WHERE marketing_sales IS NULL;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC The marketing integration successfully preserved all 114 unique month-category combinations and total net sales of R220,248,575.80. All 108 marketing records were retained. The six unmatched records correspond to July 2026, which is not covered by the marketing dataset. These records will be retained but excluded from direct marketing reconciliation comparisons.
-- MAGIC
-- MAGIC Marketing reconciliation will therefore focus on the common reporting period from January 2025 to June 2026.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Legacy reporting integration
-- MAGIC
-- MAGIC #### Integration strategy
-- MAGIC
-- MAGIC The legacy reports and legacy report figures datasets are integrated using report_id.
-- MAGIC
-- MAGIC A LEFT JOIN is adopted to retain all existing reports, including those without corresponding reported figures.
-- MAGIC
-- MAGIC The integration supports the identification of conflicting reporting definitions, reconciliation of reported figures and assessment of reports for potential retirement.

-- COMMAND ----------

CREATE OR REPLACE VIEW legacy_reporting AS

SELECT
    r.*,
    f.* EXCEPT (report_id)
FROM legacy_reports r

LEFT JOIN legacy_report_figures f
    ON r.report_id = f.report_id;

-- COMMAND ----------

SELECT *
FROM legacy_reporting
LIMIT 10;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC #### Validation of legacy reporting integration
-- MAGIC
-- MAGIC The integrated legacy reporting dataset is validated to confirm that all original reports and reported figures have been retained.
-- MAGIC
-- MAGIC Reports without corresponding figures are identified to establish the completeness of the available reporting information.

-- COMMAND ----------

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT report_id) AS unique_reports,
    COUNT(measure) AS reported_figures,
    COUNT(DISTINCT CASE
        WHEN measure IS NULL THEN report_id
    END) AS reports_without_figures
FROM legacy_reporting;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC The legacy reporting integration successfully retained all 12 original reports and 16 reported figures. Seven reports have no corresponding figures in the supplied dataset. The resulting 23 records reflect the expected one-to-many relationship between reports and reported figures.
-- MAGIC
-- MAGIC No original reports or reported figures were excluded during integration.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Data integration summary
-- MAGIC All ten source tables were successfully incorporated into purpose-specific analytical datasets. Integration strategies were selected based on table relationships, data granularity and business requirements. Validation confirmed the preservation of original sales records, net sales totals, campaign participants and legacy reports.
-- MAGIC
-- MAGIC Key limitations and analytical considerations:
-- MAGIC
-- MAGIC Historical product cost coverage is 16.47%.
-- MAGIC Customer membership records contain historical tier changes requiring date-based integration.
-- MAGIC Marketing data excludes July 2026.
-- MAGIC Seven legacy reports have no supplied figures.
-- MAGIC The campaign dataset uses a supplementary 28-day measurement window, while the legacy campaign report uses a 12-week window.
-- MAGIC These considerations will inform subsequent business analysis and interpretation.

-- COMMAND ----------


SELECT
    fiscal_year,
    fiscal_period,
    fiscal_period_label,
    MIN(date_key) AS start_date,
    MAX(date_key) AS end_date
FROM core_sales
WHERE fiscal_year IN (2026, 2027)
GROUP BY fiscal_year,
    fiscal_period,
    fiscal_period_label
ORDER BY fiscal_year, fiscal_period;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC The fiscal period coverage analysis identified 12 fiscal periods for FY2026 and five fiscal periods for FY2027. FY2026 covers 24 February 2025 to 22 February 2026,
-- MAGIC while FY2027 covers 23 February 2026 to 1 July 2026. FY2027 P05 contains only partial sales data,covering 22 June 2026 to 1 July 2026. This limitation will be considered when comparing sales performance across fiscal periods and years.

-- COMMAND ----------

SELECT
    fiscal_year,
    fiscal_period,
    fiscal_period_label,
    category,
  ROUND(SUM(net_amount), 2) AS net_sales
FROM core_sales
WHERE fiscal_year IN (2026, 2027)
GROUP BY
    fiscal_year,
    fiscal_period,
    fiscal_period_label,
    category
ORDER BY
    fiscal_year,
    fiscal_period,
    category;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC #### Interpretation of findings
-- MAGIC
-- MAGIC Beauty and Dispensary consistently emerged as the leading revenue-generating categories, while Wellness food recorded the lowest net sales. FY2027 P03 recorded the highest individual category sales, with Beauty generating approximately R4.83 million. All six categories recorded higher net sales in FY2027 P03 than in FY2026 P03, indicating improved sales performance for that period. Recurring sales peaks in P03, P06, P09 and P12 of FY2026 may partly be attributed to the longer five-week periods under the 4-4-5 fiscal calendar. The apparent decline in FY2027 P05 should not be interpreted as poor sales performance because the period contains only 10 days of sales data.
-- MAGIC
-- MAGIC #### Business implications
-- MAGIC
-- MAGIC Management should prioritise monitoring the performance of Beauty and Dispensary while investigating growth opportunities in
-- MAGIC lower-revenue categories. Sales performance comparisons should account for differences in fiscal period length and incomplete reporting periods. Higher net sales should not automatically be interpreted as higher profitability.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC #### Question 2: Wellness Club Membership and Annual Spending
-- MAGIC This analysis establishes the number of unique Wellness Club members and examines their annual spending behaviour.
-- MAGIC
-- MAGIC Historical membership records are accounted for to prevent double counting, while walk-in customers are excluded from membership spending analysis.

-- COMMAND ----------

-- checking the number of wellness members
SELECT COUNT(DISTINCT customer_key) AS total_members
FROM dim_customer;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC - **Annual member spending**
-- MAGIC
-- MAGIC Annual member spending is analysed using FY2026, the complete financial year available in the dataset. Net sales are aggregated by customer to determine total member spending, average annual spending and the number of purchasing members.
-- MAGIC
-- MAGIC Walk-in customers are excluded from the analysis.

-- COMMAND ----------

CREATE OR REPLACE VIEW annual_member_spending AS

SELECT
    customer_key,
    ROUND(SUM(net_amount), 2) AS annual_spending
FROM sales_with_customer
WHERE fiscal_year = 2026
    AND customer_key IS NOT NULL
GROUP BY customer_key;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC - **Calculating spending statistics**

-- COMMAND ----------

SELECT
    COUNT(*) AS purchasing_members,
    ROUND(SUM(annual_spending), 2) AS total_member_spending,
    ROUND(AVG(annual_spending), 2) AS average_annual_spending,
    ROUND(MEDIAN(annual_spending), 2) AS median_annual_spending
FROM annual_member_spending;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Visualising customer spending

-- COMMAND ----------

SELECT * FROM annual_member_spending;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC #### Interpretation of findings
-- MAGIC The Wellness Club customer master contains 6,240 unique members, of whom 6,237 recorded transactions during FY2026. Total annual member spending amounted to R133,830,992.21, with average annual spending of R21,457.59 per purchasing member. Median annual spending was R12,334.13. The substantial difference between mean and median spending suggests that higher-spending members influence the overall average. The median may therefore provide a more representative measure of typical member spending.
-- MAGIC
-- MAGIC ### Business implications
-- MAGIC Management should consider segmenting members according to their spending behaviour to support targeted marketing, customer retention and personalised loyalty initiatives. The analysis uses FY2026 as the complete financial year and excludes walk-in customers. The registered member count reflects the supplied customer master rather than a historical membership snapshot at the end of FY2026.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Question 3: Sales growth by category and store
-- MAGIC This analysis investigates net sales growth over the 18 months of available sales history. The analysis compares three six-month periods to identify categories and stores contributing to sales growth. Net sales, sales volume and average net selling price are examined to distinguish between price and volume effects. July 2026 is excluded because it contains incomplete monthly sales data.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC - **Sales performance over 18 months**

-- COMMAND ----------

CREATE OR REPLACE VIEW sales_growth_base AS

SELECT
    CASE
        WHEN date_key < '2025-07-01' THEN 'H1 2025'
        WHEN date_key < '2026-01-01' THEN 'H2 2025'
        ELSE 'H1 2026'
    END AS sales_period,
    category,
    store_key,
    product_key,
    SUM(net_amount) AS net_sales,
    SUM(quantity) AS sales_volume
FROM core_sales
WHERE date_key BETWEEN '2025-01-01' AND '2026-06-30'
GROUP BY 1, 2, 3, 4;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC - **Overall sales performance**

-- COMMAND ----------

SELECT
    sales_period,
    ROUND(SUM(net_sales), 2) AS net_sales,
    SUM(sales_volume) AS sales_volume,
    ROUND(
        SUM(net_sales) / NULLIF(SUM(sales_volume), 0), 2
    ) AS average_net_price
FROM sales_growth_base
GROUP BY sales_period
ORDER BY sales_period;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC - **Overall sales performance**

-- COMMAND ----------

SELECT
    sales_period,
    ROUND(SUM(net_sales), 2) AS net_sales,
    SUM(sales_volume) AS sales_volume,
    ROUND(
        SUM(net_sales) / NULLIF(SUM(sales_volume), 0), 2
    ) AS average_net_price
FROM sales_growth_base
GROUP BY sales_period
ORDER BY sales_period;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC Net sales increased from R68.82 million in H1 2025 to R78.64 million in H1 2026, an increase of R9.82 million (14.3%). Over the same period, net units sold rose by 7.4%, while average net sales per unit increased from R551.81 to R587.05 (6.4%). Both measures rose, so the next step is to quantify how much each contributed to sales growth. The rise in average net sales per unit could also reflect a change in the mix of products sold.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Sales growth by category

-- COMMAND ----------

WITH category_growth AS (
    SELECT
        category,
        ROUND(COALESCE(SUM(CASE WHEN sales_period = 'H1 2025' THEN net_sales END), 0), 2) AS `H1 2025`,
        ROUND(COALESCE(SUM(CASE WHEN sales_period = 'H1 2026' THEN net_sales END), 0), 2) AS `H1 2026`,
        ROUND(
            COALESCE(SUM(CASE WHEN sales_period = 'H1 2026' THEN net_sales END), 0)
            - COALESCE(SUM(CASE WHEN sales_period = 'H1 2025' THEN net_sales END), 0),
            2
        ) AS sales_growth,
        ROUND(
            (
                COALESCE(SUM(CASE WHEN sales_period = 'H1 2026' THEN net_sales END), 0)
                - COALESCE(SUM(CASE WHEN sales_period = 'H1 2025' THEN net_sales END), 0)
            ) / NULLIF(SUM(CASE WHEN sales_period = 'H1 2025' THEN net_sales END), 0) * 100,
            2
        ) AS growth_pct
    FROM sales_growth_base
    WHERE sales_period IN ('H1 2025', 'H1 2026')
    GROUP BY category
)
SELECT *
FROM category_growth
ORDER BY sales_growth DESC;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC Beauty contributed the most to net sales growth between H1 2025 and H1 2026, adding R4.60 million and accounting for about 47% of total growth. Baby was the second-largest contributor, adding R1.97 million. Wellness food had the highest percentage growth at 26.73%, adding R560,508 from a smaller sales base. All six categories grew.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Sales growth by store

-- COMMAND ----------

CREATE OR REPLACE VIEW store_growth AS
WITH store_sales AS (
    SELECT
        store_key,
        SUM(CASE WHEN sales_period = 'H1 2025' THEN net_sales ELSE 0 END)
            AS sales_h1_2025,
        SUM(CASE WHEN sales_period = 'H1 2026' THEN net_sales ELSE 0 END)
            AS sales_h1_2026
    FROM sales_growth_base
    WHERE sales_period IN ('H1 2025', 'H1 2026')
    GROUP BY store_key
)
SELECT
    store_key,
    sales_h1_2025,
    sales_h1_2026,
    sales_h1_2026 - sales_h1_2025 AS sales_growth,
    ROUND(
        100.0 * (sales_h1_2026 - sales_h1_2025)
        / NULLIF(sales_h1_2025, 0), 2
    ) AS growth_pct
FROM store_sales;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC - **Display sales growth by store**

-- COMMAND ----------

SELECT
    store_key,
    sales_h1_2025,
    sales_h1_2026,
    sales_growth,
    growth_pct
FROM store_growth
ORDER BY sales_growth DESC, store_key;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC Between H1 2025 and H1 2026, net sales increased at 39 of the 40 stores. S026 added the most in rand terms at R1.74 million, followed by S017 (R1.09 million) and S009 (R765,179). Together, those three stores accounted for about 37% of total net sales growth. S009 recorded the highest percentage increase at 37.97%. S032 was the only store where net sales fell, declining by R72,026 (4.64%).

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Sales growth by price and volume
-- MAGIC
-- MAGIC This section compares H1 2025 with H1 2026 to explain what drove the change in net sales. The calculation compares the same product at the same store and splits growth into three parts:
-- MAGIC
-- MAGIC - **Volume effect** measures the change in units sold using the H1 2025 net sales per unit.
-- MAGIC - **Net price effect** measures the change in net sales per unit using the H1 2026 units sold. Net sales per unit can reflect selling prices, discounts and dispensing fees.
-- MAGIC - **Other growth** captures the change for product–store pairs with zero or negative net units in either period, where the two effects cannot be reliably separated.
-- MAGIC
-- MAGIC The three components should add up to the total change in net sales.

-- COMMAND ----------

CREATE OR REPLACE VIEW price_volume_growth AS
WITH comparison AS (
    SELECT
        category,
        store_key,
        product_key,
        SUM(CASE WHEN sales_period = 'H1 2025' THEN net_sales ELSE 0 END) AS sales_2025,
        SUM(CASE WHEN sales_period = 'H1 2026' THEN net_sales ELSE 0 END) AS sales_2026,
        SUM(CASE WHEN sales_period = 'H1 2025' THEN sales_volume ELSE 0 END) AS units_2025,
        SUM(CASE WHEN sales_period = 'H1 2026' THEN sales_volume ELSE 0 END) AS units_2026
    FROM sales_growth_base
    WHERE sales_period IN ('H1 2025', 'H1 2026')
    GROUP BY category, store_key, product_key
)
SELECT
    category,
    store_key,
    product_key,
    sales_2026 - sales_2025 AS sales_growth,
    CASE WHEN units_2025 > 0 AND units_2026 > 0
        THEN (units_2026 - units_2025) * (sales_2025 / units_2025)
        ELSE 0
    END AS volume_effect,
    CASE WHEN units_2025 > 0 AND units_2026 > 0
        THEN units_2026 * (sales_2026 / units_2026 - sales_2025 / units_2025)
        ELSE 0
    END AS net_price_effect,
    CASE WHEN units_2025 > 0 AND units_2026 > 0
        THEN 0
        ELSE sales_2026 - sales_2025
    END AS other_growth
FROM comparison;

-- COMMAND ----------

SELECT
    ROUND(SUM(sales_growth), 2) AS sales_growth,
    ROUND(SUM(volume_effect), 2) AS volume_effect,
    ROUND(SUM(net_price_effect), 2) AS net_price_effect,
    ROUND(SUM(other_growth), 2) AS other_growth
FROM price_volume_growth;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Interpretation
-- MAGIC
-- MAGIC Net sales increased by R9.82 million between H1 2025 and H1 2026. Selling more units contributed R5.47 million (55.7% of total growth), while higher net sales per unit contributed R3.69 million (37.6%).
-- MAGIC
-- MAGIC The remaining R652,986.74 (6.7%) came from product–store pairs with zero or negative net units in at least one period. For those pairs, the change could not be split reliably into price and volume effects.
-- MAGIC
-- MAGIC The three components add up to R9,818,719.23, matching the total increase in net sales.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC # Question 4 - Category earnings and marketing reconciliation
-- MAGIC ### Net sales ranking by category
-- MAGIC Compare the gold-layer and Marketing totals by category for January 2025 through June 2026. July is excluded because gold-layer sales cover only part of the month and Marketing has no July figures.

-- COMMAND ----------

SELECT
    category,
    ROUND(SUM(net_sales), 2) AS gold_net_sales,
    ROUND(SUM(marketing_sales), 2) AS marketing_sales
FROM dischem_data_analytst_interview.data.marketing_reconciliation
WHERE month >= DATE '2025-01-01'
  AND month < DATE '2026-07-01'
GROUP BY category
ORDER BY gold_net_sales DESC;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC #### Interpretation of results
-- MAGIC
-- MAGIC From January 2025 to June 2026, Beauty recorded the highest gold-layer net sales at R60.36 million, followed by Dispensary at R56.88 million. Together, they accounted for 53.3% of total gold-layer net sales.
-- MAGIC
-- MAGIC Both sources ranked all six categories in the same order. Marketing reported lower sales for every category. Its total was R201.78 million, compared with R219.84 million in the gold layer, a gap of R18.06 million.
-- MAGIC
-- MAGIC #### Business interpretation
-- MAGIC
-- MAGIC Beauty and Dispensary generate more than half of net sales, so changes in either category can materially affect overall retail performance. The Head of Retail should monitor both categories closely in monthly reviews.
-- MAGIC
-- MAGIC For official net sales reporting, I would use the gold-layer figures because they can be traced back to individual sales lines. The agreement between the sources supports the category ranking. The R18.06 million gap should be reconciled with Marketing before its totals are used in performance reviews.
-- MAGIC
-- MAGIC For decisions about which categories to invest in, I would assess gross profit alongside net sales. That requires reliable product costs and a clear view of how much of each category’s sales those costs cover.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC #### Reconciling Gold-Layer and Marketing Sales
-- MAGIC
-- MAGIC For each month from January 2025 to June 2026, I calculate the
-- MAGIC difference between gold-layer net sales and Marketing sales. I then
-- MAGIC subtract dispensing fees to see how much of the gap remains.

-- COMMAND ----------

WITH monthly_totals AS (
    SELECT
        month,
        SUM(net_sales) AS gold_net_sales,
        SUM(marketing_sales) AS marketing_sales
    FROM dischem_data_analytst_interview.data.marketing_reconciliation
    WHERE month >= DATE '2025-01-01'
      AND month < DATE '2026-07-01'
    GROUP BY month
),
monthly_fees AS (
    SELECT
        TRUNC(date_key, 'MONTH') AS month,
        SUM(dispensing_fee) AS dispensing_fees
    FROM core_sales
    WHERE date_key >= DATE '2025-01-01'
      AND date_key < DATE '2026-07-01'
    GROUP BY TRUNC(date_key, 'MONTH')
)
SELECT
    t.month,
    ROUND(t.gold_net_sales - t.marketing_sales, 2) AS total_gap,
    ROUND(f.dispensing_fees, 2) AS dispensing_fees,
    ROUND(t.gold_net_sales - t.marketing_sales - f.dispensing_fees, 2)
        AS remaining_gap
FROM monthly_totals t
LEFT JOIN monthly_fees f ON t.month = f.month
ORDER BY t.month;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Interpretation of Results
-- MAGIC Gold-layer net sales were R18,060,886.76 higher than Marketing’s reported sales from January 2025 to June 2026. Dispensing fees account for R13,026,912.39, or 72.1% of the gap. After removing those fees, R5,033,974.37 remains.
-- MAGIC
-- MAGIC The largest remaining differences were in June 2026 (R3,852,316.25) and April 2026 (R1,301,354.42), when Marketing reported less than the gold layer after removing fees. November 2025 moved in the opposite direction. Marketing reported R544,095.97 more than the gold layer after removing fees. The other 15 months contributed a net difference of R424,399.67.
-- MAGIC
-- MAGIC ### Business Interpretation
-- MAGIC The gold layer should be used for official net sales reporting because its totals can be traced to individual sales lines and its definition includes dispensing fees. The comparison suggests Marketing may be using a sales measure that excludes those fees.
-- MAGIC
-- MAGIC Marketing should check the April and June extracts for missing or filtered sales and review whether any adjustments affected November. The reconciliation shows how much differs and when. Confirming the causes requires checking how Marketing produced those figures.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Product cost coverage check
-- MAGIC Before estimating gross profit, check that joining product costs has kept one row per sales line and measure the percentage of sales lines with a recorded product cost.

-- COMMAND ----------

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT sales_line_key) AS unique_sales_lines,
    COUNT(cost_price) AS records_with_cost,
    COUNT(*) - COUNT(cost_price) AS records_without_cost,
    ROUND(100.0 * COUNT(cost_price) / NULLIF(COUNT(*), 0), 2)
        AS cost_coverage_pct
FROM sales_with_cost;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC #### Interpretation of results
-- MAGIC
-- MAGIC The cost join returned 315,182 rows and 315,182 unique sales-line IDs, matching the original sales count. Of those lines, 51,915 (16.47%) had a recorded product cost and 263,267 (83.53%) had no recorded cost.
-- MAGIC
-- MAGIC #### Business interpretation
-- MAGIC
-- MAGIC The Head of Retail can use the gold-layer net sales ranking to see which categories generate the most revenue. Any gross profit ranking based on the costed sales lines should be treated as provisional. Cost coverage may differ by category, so a category could rank lower simply because fewer of its sales lines have a recorded cost.
-- MAGIC
-- MAGIC Finance and Merchandise should confirm which costs apply to each sale date and investigate where coverage is weakest before the profit ranking is used to guide investment decisions.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC #### Question 4 Conclusion
-- MAGIC
-- MAGIC Beauty and Dispensary were the leading categories by net sales. The gold-layer ranking is defensible because its figures can be traced to individual sales lines.
-- MAGIC
-- MAGIC Product costs were recorded for 16.47% of sales lines in the full cost-joined view. A reliable gross profit ranking would require better cost coverage and confirmation from Finance and Merchandise that the recorded costs apply to the relevant sale dates.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC # Question 5 - March 2026 campaign performance
-- MAGIC ### Check the campaign audience
-- MAGIC Confirm the number of customers in each audience group, check for duplicate customer records within each group and see whether holdout members have a recorded send date.

-- COMMAND ----------

SELECT
    campaign_id,
    campaign_name,
    audience_group,
    COUNT(*) AS audience_rows,
    COUNT(DISTINCT customer_key) AS unique_customers,
    COUNT(*) - COUNT(sent_date) AS missing_send_dates
FROM fact_campaign_audience
GROUP BY campaign_id, campaign_name, audience_group
ORDER BY campaign_id, audience_group;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC #### Interpretation
-- MAGIC
-- MAGIC The March 2026 campaign had 2,422 customers in the treatment group and 1,054 in the holdout group. Within each group, the number of audience rows matched the number of unique customers. All treatment customers had a send date, while every holdout send date was blank. That pattern is consistent with the holdout group receiving no mailing.
-- MAGIC
-- MAGIC #### Business interpretation
-- MAGIC
-- MAGIC The holdout gives Marketing a group to compare with the customers who received the mailing. Use the same campaign launch date and the same 12-week post-launch window for both groups. Compare average spend per customer, including customers who spent R0, because the groups differ in size. Also compare their pre-campaign spending to see whether the groups were already different before the mailing.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC

-- COMMAND ----------

WITH member_spend AS (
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

-- COMMAND ----------

-- MAGIC %md
-- MAGIC #### Interpretation
-- MAGIC
-- MAGIC In the 12 weeks after launch, average spend was R9,961.80 per treatment customer and R8,396.68 per holdout customer. That is an 18.64% difference, including customers who spent R0. Average spend increased by R1,951.66 in the treatment group and
-- MAGIC R258.29 in the holdout group. The difference between those increases was R1,693.37 per treatment customer. Across 2,422 treatment customers, this gives an estimated R4.10 million in additional net sales if treatment spending would otherwise have followed the same trend as holdout spending.
-- MAGIC
-- MAGIC #### Business interpretation
-- MAGIC
-- MAGIC The results justify a follow-up test. Before increasing the budget, Marketing should confirm how customers were assigned to the two groups and check how the original 180% figure was calculated. Finance should compare the margin on the estimated additional sales with the cost of running the campaign to assess whether scaling would be profitable.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC #### Holdout size for the next campaign
-- MAGIC
-- MAGIC Estimate how many customers must be held out to detect a 5% increase
-- MAGIC in average net spend over 12 weeks. Use the March holdout group's
-- MAGIC average spend and standard deviation, including customers who spent R0.
-- MAGIC
-- MAGIC The calculation assumes random assignment, equal treatment and holdout
-- MAGIC groups, 80% statistical power and a two-sided 5% significance level.

-- COMMAND ----------

WITH holdout_spend AS (
    SELECT
        a.customer_key,
        COALESCE(SUM(s.net_amount), 0) AS post_spend
    FROM fact_campaign_audience a
    LEFT JOIN core_sales s
        ON a.customer_key = s.customer_key
        AND s.date_key >= DATE '2026-03-02'
        AND s.date_key < DATE '2026-05-25'
    WHERE a.campaign_id = 'WC-2026-03'
      AND a.audience_group = 'holdout'
    GROUP BY a.customer_key
),
baseline AS (
    SELECT
        AVG(post_spend) AS avg_spend,
        STDDEV_SAMP(post_spend) AS spend_sd
    FROM holdout_spend
),
sample_size AS (
    SELECT
        avg_spend,
        spend_sd,
        0.05 * avg_spend AS target_uplift,
        CEIL(2 * POWER(
            (1.96 + 0.8416) * spend_sd / NULLIF(0.05 * avg_spend, 0), 2
        )) AS required_holdout
    FROM baseline
)
SELECT
    ROUND(avg_spend, 2) AS avg_holdout_spend,
    ROUND(spend_sd, 2) AS spend_sd,
    ROUND(target_uplift, 2) AS target_uplift,
    required_holdout,
    2 * required_holdout AS total_customers_required
FROM sample_size;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC #### Interpretation
-- MAGIC
-- MAGIC Average 12-week spend in the March holdout was R8,396.68, with a standard deviation of R9,189.08. A 5% increase is equivalent to R419.83 per customer. With equal groups, 80% power and a two-sided 5% significance level, the estimated requirement is 7,521 customers per group, or 15,042 in total.
-- MAGIC
-- MAGIC #### Business interpretation
-- MAGIC
-- MAGIC The March holdout had 1,054 customers, well below the requirement for this design. If the 6,240 active Wellness Club members reported earlier represent the eligible audience for the next campaign, the test would also exceed the available audience.
-- MAGIC
-- MAGIC The March results support a follow-up test before committing to a larger rollout. If the eligible audience is too small, Marketing can either design the test to detect a larger uplift or use pre-campaign spending to improve precision and recalculate the sample size before launch.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC # Question 6 - Legacy report review
-- MAGIC
-- MAGIC #### Review the 12 Legacy reports
-- MAGIC
-- MAGIC Each report's owneris reviewed, metric defined and usage over the last 90 days established. Reports that duplicate another report and have low usage or use a definition that differs from the gold layer are identified.

-- COMMAND ----------

SELECT *
FROM legacy_reports
ORDER BY report_id;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC #### Retirement candidates
-- MAGIC
-- MAGIC | Report | Why retire it early? | Before retiring it |
-- MAGIC |---|---|---|
-- MAGIC | R09 · Baby Range Performance | It had zero views in the last 90 days. | Confirm with the Baby team that no scheduled exports or downstream reports depend on it. |
-- MAGIC | R10 · Front Shop Promo Tracker | It had four views in 90 days and overlaps with R05, which reports discounts by category and funder. | Confirm that R05 can reproduce the front-shop breakdown and that its monthly refresh meets Marketing's needs. R10 currently refreshes weekly. |
-- MAGIC | R08 · Category Sales Monthly (v2) | It had 19 views in 90 days and overlaps with R01. Its definition also leaves dispensing fees unclear. | Move users to a single category sales report with a documented net-sales definition and clearly labelled calendar and fiscal periods. |
-- MAGIC
-- MAGIC #### Definition conflicts and gaps
-- MAGIC
-- MAGIC | Report | What needs to be reconciled? |
-- MAGIC |---|---|
-- MAGIC | R01 · Category Sales Monthly | It reports calendar-month sales before discounts. The gold figure under dispute uses a 4-4-5 fiscal period and measures net sales after discounts and including dispensing fees. |
-- MAGIC | R03 · Loyalty Member Count | It describes counting customer records. The customer dimension can hold multiple tier versions per member. For the active-member count, use distinct customer keys with the active filter. |
-- MAGIC | R07 · Wellness Club Campaign Uplift | It treats the post-campaign spending difference as uplift. Question 5 showed an 18.64% post-campaign gap and used pre-campaign spending to estimate the change attributable to the campaign under a common-trend assumption. |
-- MAGIC | R08 · Category Sales Monthly (v2) | It mentions discounts but leaves the treatment of dispensing fees and the reporting calendar unclear. Confirm both before using it as a gold-layer substitute. |
-- MAGIC | R04 · Dispensary Revenue | It uses Single Exit Price plus dispensing fees for script lines. Confirm whether that matches actual transaction-level net sales for the same script population, including the treatment of discounts and returns. |
-- MAGIC | R12 · Member Spend by Tier | Its published figures use current tier. Confirm whether members should be grouped by current tier or by the tier they held during the fiscal year, and whether members with R0 spend are included. |
-- MAGIC
-- MAGIC #### Business interpretation
-- MAGIC
-- MAGIC Start with low-use reports where a replacement exists or the owner
-- MAGIC can confirm there is no remaining dependency. Keep R01 available
-- MAGIC during the reconciliation because it still had 412 views in 90 days.
-- MAGIC A traceable explanation of its March figures gives Merchandise a way
-- MAGIC to verify the replacement before switching reports.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC #### R01 Reconciliation — March 2026 Sales by category
-- MAGIC
-- MAGIC Start with R01's published March figure for each category. Recreate calendar-March gross sales from the gold layer, then move to FY2027 P01 because it contains 1 March 2026. Finally, subtract discounts and add dispensing fees to reach fiscal-period net sales. Keep signed sales lines so returns stay in the calculation.

-- COMMAND ----------

WITH published AS (
    SELECT dimension AS category, value AS r01_published
    FROM legacy_reporting
    WHERE report_id = 'R01'
      AND as_of = '2026-03 (calendar month)'
      AND measure = 'Sales value'
),
calendar_sales AS (
    SELECT category, SUM(gross_amount) AS march_gross
    FROM core_sales
    WHERE date_key >= DATE '2026-03-01'
      AND date_key < DATE '2026-04-01'
    GROUP BY category
),
fiscal_sales AS (
    SELECT
        category,
        SUM(gross_amount) AS fiscal_gross,
        SUM(discount_amount) AS discounts,
        SUM(dispensing_fee) AS dispensing_fees,
        SUM(net_amount) AS gold_fiscal_net
    FROM core_sales
    WHERE fiscal_year = 2027 AND fiscal_period = 1
    GROUP BY category
)
SELECT
    p.category,
    ROUND(p.r01_published, 2) AS r01_published,
    ROUND(c.march_gross - p.r01_published, 2) AS published_to_march_gross,
    ROUND(f.fiscal_gross - c.march_gross, 2) AS calendar_to_fiscal,
    ROUND(-f.discounts, 2) AS discount_effect,
    ROUND(f.dispensing_fees, 2) AS dispensing_fee_effect,
    ROUND(f.gold_fiscal_net, 2) AS gold_fiscal_net,
    ROUND(f.gold_fiscal_net - (f.fiscal_gross - f.discounts + f.dispensing_fees), 2)
        AS residual
FROM published p
LEFT JOIN calendar_sales c ON p.category = c.category
LEFT JOIN fiscal_sales f ON p.category = f.category
ORDER BY p.category;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC #### Interpretation
-- MAGIC
-- MAGIC R01 reported R521,060.92 more than gold-layer March gross sales across the six categories, even when both were compared using the same calendar month and a before-discount measure.
-- MAGIC
-- MAGIC Switching from calendar March to FY2027 P01 reduced gross sales in all six categories. Discounts then reduced fiscal sales in five categories. Dispensary was the exception. It had no discount adjustment, and R700,506.08 in dispensing fees lifted fiscal net sales above its published R01 figure.
-- MAGIC
-- MAGIC Beauty shows how the adjustments work. R01 reported R4,602,737.88. Gold-layer March gross sales were R160,006.16 lower. Switching to FY2027 P01 reduced the figure by a further R518,966.21, and discounts reduced it by R462,137.40, giving fiscal net sales of R3,461,628.11.
-- MAGIC
-- MAGIC #### Business interpretation
-- MAGIC
-- MAGIC R01 and the gold fiscal report use different date ranges and sales measures. Gold-layer fiscal net sales should be used for fiscal performance reporting because the calculation reconciles to the transaction data in every category.
-- MAGIC
-- MAGIC The zero residual confirms the gold-layer net sales calculation. The R521,060.92 difference within calendar March still needs an explanation. The next check is whether R01's published figures match March gross sales when returns are excluded, despite its definition saying returns are included.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC #### R01 Returns check
-- MAGIC
-- MAGIC The comparison tests whether R01's published March figures match gross sales after excluding return lines. Return lines are identified by negative quantities. 

-- COMMAND ----------

WITH march_sales AS (
    SELECT
        category,
        SUM(gross_amount) AS gross_including_returns,
        SUM(CASE WHEN quantity < 0 THEN 0 ELSE gross_amount END)
            AS gross_excluding_returns
    FROM core_sales
    WHERE date_key >= DATE '2026-03-01'
      AND date_key < DATE '2026-04-01'
    GROUP BY category
)
SELECT
    r.dimension AS category,
    ROUND(r.value, 2) AS r01_published,
    ROUND(m.gross_including_returns, 2) AS gross_including_returns,
    ROUND(m.gross_excluding_returns, 2) AS gross_excluding_returns,
    ROUND(r.value - m.gross_excluding_returns, 2) AS gap_after_excluding_returns
FROM legacy_reporting r
LEFT JOIN march_sales m ON r.dimension = m.category
WHERE r.report_id = 'R01'
  AND r.as_of = '2026-03 (calendar month)'
  AND r.measure = 'Sales value'
ORDER BY r.dimension;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Interpretation
-- MAGIC Excluding returns reduced the March gap from R521,060.92 to R260,530.46. In every category, the remaining gap exactly matched the value of the returns that had been removed. Adding those returns as positive amounts reproduces R01's published figures to the cent across all six categories.
-- MAGIC
-- MAGIC Beauty illustrates the pattern. March gross sales were R4,442,731.72 with returns deducted and R4,522,734.80 with returns excluded. Adding the R80,003.08 in returns as a positive amount gives R4,602,737.88, exactly what R01 published.
-- MAGIC
-- MAGIC ### Business interpretation
-- MAGIC R01's March figures behave like a measure of total till activity, where both sales and returns add to the total. In the gold layer, returns reduce sales. This difference in treatment explains the full R521,060.92 calendar-March gap. The remaining adjustments in the reconciliation come from the fiscal date range, discounts and dispensing fees.
-- MAGIC
-- MAGIC The gold-layer figure should be used for fiscal net sales reporting. Merchandise should confirm the return-sign logic in SAP BW and clarify R01's definition if the report is retained as a measure of till activity.

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ### Final recommendations
-- MAGIC 1. Use gold-layer net sales for monthly retail reporting.
-- MAGIC
-- MAGIC The gold layer reconciles to transaction-level sales and applies a consistent fiscal calendar. Finance and Analytics Engineering should certify the definition, Marketing should reconcile its R18.06 million gap, and Merchandise should confirm how R01 treats returns before migrating users to the certified report.
-- MAGIC
-- MAGIC 2. Prioritise stock availability where unit growth is strongest.
-- MAGIC
-- MAGIC Higher unit sales contributed R5.47 million, or 55.7% of total net sales growth. Retail Operations should identify which products and stores drove that volume increase and use the findings to guide replenishment decisions.
-- MAGIC
-- MAGIC 3. Run a follow-up campaign test before increasing the budget.
-- MAGIC
-- MAGIC The estimated R4.10 million in additional net sales depends on the assumption that the treatment group would otherwise have followed the holdout's spending trend. A test designed to detect a 5% uplift would require 7,521 customers per group under the equal-group design. Marketing should confirm the eligible audience and recalculate the sample size if the design changes.
