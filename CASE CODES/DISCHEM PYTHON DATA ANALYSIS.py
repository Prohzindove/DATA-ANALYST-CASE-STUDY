# Databricks notebook source
# MAGIC %md
# MAGIC # Importing libraries
# MAGIC In this section libraries basic libraries for this analysis will be imported and those that are not available such as seaborn will be imported. These libraries include pandas for creating dataframes and basic analysis, numpy for mathematical calculations, matplotli.pyplot and seaborn for visualisations.

# COMMAND ----------

# MAGIC %pip install seaborn

# COMMAND ----------

import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns

# COMMAND ----------

# MAGIC %md
# MAGIC Basic libraries essential for this analysis successfully loaded. However, other libraries will be loaded along the analysis.

# COMMAND ----------

# MAGIC %md
# MAGIC # Loading data
# MAGIC In this section, data will be loaded from the pyspark table that it is stored in and transferred to pandas for further analysis. 

# COMMAND ----------

df_sales = spark.table("dischem_data_analytst_interview.data.fact_sales_line").toPandas()

df_campaign = spark.table("dischem_data_analytst_interview.data.fact_campaign_audience").toPandas()

df_customer = spark.table("dischem_data_analytst_interview.data.dim_customer").toPandas()

df_product = spark.table("dischem_data_analytst_interview.data.dim_product").toPandas()

df_store = spark.table("dischem_data_analytst_interview.data.dim_store").toPandas()

df_date = spark.table("dischem_data_analytst_interview.data.dim_date").toPandas()

df_legacy_reports = spark.table("dischem_data_analytst_interview.data.legacy_reports").toPandas()

df_legacy_figures = spark.table("dischem_data_analytst_interview.data.legacy_report_figures").toPandas()

df_cost = spark.table("dischem_data_analytst_interview.data.product_cost_greg").toPandas()

df_marketing = spark.table("dischem_data_analytst_interview.data.mkt_category_month").toPandas()

# COMMAND ----------

# MAGIC %md
# MAGIC All 10 tables successfully loaded into the notebook and converted to pandasa dataframes. They can now be used for data inspection, cleaning, validation and analysis.

# COMMAND ----------

# MAGIC %md
# MAGIC # Data inspection
# MAGIC * value counts

# COMMAND ----------

record_counts = pd.DataFrame({
    "table_name": [
        "fact_sales_line",
        "fact_campaign_audience",
        "dim_customer",
        "dim_product",
        "dim_store",
        "dim_date",
        "legacy_reports",
        "legacy_report_figures",
        "product_cost_greg",
        "mkt_category_month"
    ],
    "total_records": [
        len(df_sales),
        len(df_campaign),
        len(df_customer),
        len(df_product),
        len(df_store),
        len(df_date),
        len(df_legacy_reports),
        len(df_legacy_figures),
        len(df_cost),
        len(df_marketing)
    ]
})

display(record_counts)

# COMMAND ----------

# MAGIC %md
# MAGIC The output confirms that conversion to pandas retained the values based on the total rows for fact sales line as indicated in the case staudy brief where the toal is 315 182 as well as 40 dimension stores.

# COMMAND ----------

df_sales.info()
df_campaign.info()
df_customer.info()
df_product.info()
df_store.info()
df_date.info()
df_legacy_reports.info()
df_legacy_figures.info()
df_cost.info()
df_marketing.info()

# COMMAND ----------

# MAGIC %md
# MAGIC The structure of each source table is inspected to understand its variables and data types, identify potential inconsistencies and establish the fields required for subsequent data integration.

# COMMAND ----------

df_sales.head()


# COMMAND ----------

df_campaign.head()

# COMMAND ----------

df_customer.head()


# COMMAND ----------

df_product.head()


# COMMAND ----------

df_store.head()


# COMMAND ----------

df_date.head()


# COMMAND ----------

df_legacy_reports.head()


# COMMAND ----------

df_legacy_figures.head()


# COMMAND ----------

df_cost.head()


# COMMAND ----------

df_marketing.head()

# COMMAND ----------

# MAGIC %md
# MAGIC * checking for nulls

# COMMAND ----------

display(df_sales.isnull().sum())
display(df_campaign.isnull().sum())
display(df_customer.isnull().sum())
display(df_product.isnull().sum())
display(df_store.isnull().sum())
display(df_date.isnull().sum())
display(df_legacy_reports.isnull().sum())
display(df_legacy_figures.isnull().sum())
display(df_cost.isnull().sum())
display(df_marketing.isnull().sum())

# COMMAND ----------

# MAGIC %md
# MAGIC The sales table contains 25,669 missing customer keys, representing 8.14% of total sales records. These missing values are expected because walk-in customers are not linked to customer profiles. The records will therefore be retained to avoid
# MAGIC understating total sales.
# MAGIC
# MAGIC
# MAGIC
# MAGIC The campaign audience table contains 1,054 missing values in the sent_date column, representing 30.32% of total records. All other columns have no missing values. The missing dates may be associated with customers in the campaign control group who did not receive campaign communications. Further investigation is required to confirm this. All records will be retained for now.
# MAGIC
# MAGIC The customer dimension table contains 8,474 records with no missing values across all ten columns. No treatment of missing values is required for this table.
# MAGIC
# MAGIC The product dimension table contains 798 records, with 665 missing values in the fee_band column, representing 83.33% of total records. All other columns have no missing values.
# MAGIC
# MAGIC The missing values may be associated with non-prescription products that do not attract dispensing fees. Further investigation is required to confirm this assumption. All records will be retained for now.
# MAGIC
# MAGIC The store dimension table contains 40 records with no missing values across all five columns. No treatment of missing values is required for this table.
# MAGIC
# MAGIC The date dimension table contains 547 records with no missing values across all 12 columns. No treatment of missing values is required for this table.
# MAGIC
# MAGIC The legacy reports table contains 12 records with no missing values across all eight columns. No treatment of missing values is required for this table.
# MAGIC
# MAGIC The legacy report figures table contains 16 records with no missing values across all five columns. No treatment of missing values is required for this table.
# MAGIC
# MAGIC The product cost table contains 621 records with missing values in two columns: as_of and note. All other columns have no missing values. The as_of column contains 20 missing values, representing 3.22% of total records. These require further investigation because the date is important in determining the relevance of product costs. The note column contains 601 missing values, representing 96.78% of total records. This may be because notes are optional. All records will be retained for now, pending further investigation.
# MAGIC
# MAGIC The marketing category monthly table contains 108 records with no missing values across all four columns. No treatment of missing values is required for this table.

# COMMAND ----------

# MAGIC %md
# MAGIC * ### Investigating missing values
# MAGIC
# MAGIC Missing values are investigated against related variables to distinguish expected business conditions from genuine data quality issues.

# COMMAND ----------

# MAGIC %md
# MAGIC - **Missing discount funder**
# MAGIC
# MAGIC The relationship between missing discount funders and discount amounts is examined to determine whether missing values are associated with sales where no discount was applied.

# COMMAND ----------

df_sales[df_sales["discount_funder"].isnull()]["discount_amount"].value_counts()

# COMMAND ----------

# MAGIC %md
# MAGIC The investigation confirms that all 192,213 records with missing discount funders have a discount amount of zero. This indicates that a discount funder is not required when no discount is applied. The missing values are therefore expected and will be retained.

# COMMAND ----------

# MAGIC %md
# MAGIC - **Missing sent dates**
# MAGIC The relationship between missing sent dates and campaign audience groups is examined to determine whether the missing values are associated with customers who did not receive campaign communications.

# COMMAND ----------

df_campaign[df_campaign["sent_date"].isnull()]["audience_group"].value_counts()

# COMMAND ----------

# MAGIC %md
# MAGIC The investigation confirms that all 1,054 missing sent_date values belong to the holdout group. These customers did not receive campaign communications because they form the control group used to measure campaign effectiveness.
# MAGIC
# MAGIC The missing values are therefore expected and will be retained without replacement.

# COMMAND ----------

# MAGIC %md
# MAGIC - **Missing fee bands**

# COMMAND ----------

df_product[df_product["fee_band"].isnull()]["is_script"].value_counts()

# COMMAND ----------

# MAGIC %md
# MAGIC The investigation confirms that all 665 products with missing fee bands are non-prescription products (is_script = False). Fee bands are therefore not applicable to these products. The missing values will be retained without replacement.

# COMMAND ----------

# MAGIC %md
# MAGIC - **Missing product cost date**
# MAGIC
# MAGIC Records with missing product cost dates are examined to determine whether other available information can explain the missing values and assess their potential impact on cost and profitability analysis.

# COMMAND ----------

display(df_cost[df_cost["as_of"].isnull()])

# COMMAND ----------

# MAGIC %md
# MAGIC The investigation reveals that all 20 records with missing as_of dates contain cost prices and were captured by Greg. Seven records are marked as revised, while the remaining 13 have no explanatory notes.
# MAGIC
# MAGIC There is insufficient information to establish when these costs were applicable. The records will be retained, but the missing dates will be acknowledged as a data quality limitation when conducting profitability analysis.

# COMMAND ----------

# MAGIC %md
# MAGIC %md
# MAGIC - **Missing Product Cost Notes**
# MAGIC
# MAGIC The distribution of product cost notes is examined to understand the purpose of the column and determine whether missing values require treatment.

# COMMAND ----------

df_cost["note"].value_counts(dropna=False)

# COMMAND ----------

# MAGIC %md
# MAGIC The investigation reveals that 601 records have no notes, while 14 are marked as revised and six indicate supplier increases. The note column appears to provide supplementary information about product cost changes. Missing notes will therefore be retained without replacement, as they do not directly affect cost calculations.

# COMMAND ----------

# MAGIC %md
# MAGIC ### Checking for duplicates
# MAGIC
# MAGIC All source tables are examined for duplicate records to identify potential data redundancy and prevent double counting during subsequent analysis.

# COMMAND ----------

print("fact_sales_line:", df_sales.duplicated().sum())
print("fact_campaign_audience:", df_campaign.duplicated().sum())
print("dim_customer:", df_customer.duplicated().sum())
print("dim_product:", df_product.duplicated().sum())
print("dim_store:", df_store.duplicated().sum())
print("dim_date:", df_date.duplicated().sum())
print("legacy_reports:", df_legacy_reports.duplicated().sum())
print("legacy_report_figures:", df_legacy_figures.duplicated().sum())
print("product_cost_greg:", df_cost.duplicated().sum())
print("mkt_category_month:", df_marketing.duplicated().sum())

# COMMAND ----------

# MAGIC %md
# MAGIC The duplicate assessment confirms that all ten source tables contain no full-row duplicates. The results obtained using SQL are consistent with those obtained using Python. No records will be removed on the basis of full-row duplication.

# COMMAND ----------

# MAGIC %md
# MAGIC - **Cheking key uniqiueness**
# MAGIC
# MAGIC The grain of each source table is considered to establish what each record represents and identify the expected unique keys. Key uniqueness checks are conducted to identify unintended duplication and prevent double counting during data integration and analysis.

# COMMAND ----------

df_customer[df_customer["customer_key"].duplicated(keep=False)] \
    .sort_values(["customer_key", "tier_valid_from"])

# COMMAND ----------

# MAGIC %md
# MAGIC ### Table grain and expected keys
# MAGIC
# MAGIC The grain of each source table is considered to establish what each record represents and identify potential unique keys.
# MAGIC
# MAGIC | Table | Expected Grain | Proposed Unique Key |
# MAGIC |---|---|---|
# MAGIC | fact_sales_line | One sales line | sales_line_key |
# MAGIC | fact_campaign_audience | One customer per campaign | campaign_id + customer_key |
# MAGIC | dim_customer | One customer membership version | customer_key + tier_valid_from |
# MAGIC | dim_product | One product | product_key |
# MAGIC | dim_store | One store | store_key |
# MAGIC | dim_date | One calendar day | date_key |
# MAGIC | legacy_reports | One report | report_id |
# MAGIC | legacy_report_figures | One reported figure per date, measure and dimension | report_id + as_of + measure + dimension |
# MAGIC | product_cost_greg | One product cost record | product_key (subject to verification) |
# MAGIC | mkt_category_month | One category sales figure per month and source | month + category + source |
# MAGIC
# MAGIC The proposed keys will be validated through key uniqueness checks.

# COMMAND ----------

# MAGIC %md
# MAGIC ### Validation of key uniqueness
# MAGIC
# MAGIC The proposed unique keys across all ten source tables are validated to identify repeated identifiers and determine
# MAGIC whether each record can be uniquely identified at its expected grain.

# COMMAND ----------

print("fact_sales_line:",
      df_sales.duplicated(subset=["sales_line_key"]).sum())

print("fact_campaign_audience:",
      df_campaign.duplicated(subset=["campaign_id", "customer_key"]).sum())

print("dim_customer:",
      df_customer.duplicated(subset=["customer_key", "tier_valid_from"]).sum())

print("dim_product:",
      df_product.duplicated(subset=["product_key"]).sum())

print("dim_store:",
      df_store.duplicated(subset=["store_key"]).sum())

print("dim_date:",
      df_date.duplicated(subset=["date_key"]).sum())

print("legacy_reports:",
      df_legacy_reports.duplicated(subset=["report_id"]).sum())

print("legacy_report_figures:",
      df_legacy_figures.duplicated(subset=["report_id", "as_of", "measure", "dimension"]).sum())

print("product_cost_greg:",
      df_cost.duplicated(subset=["product_key"]).sum())

print("mkt_category_month:",
      df_marketing.duplicated(subset=["month", "category", "source"]).sum())

# COMMAND ----------

# MAGIC %md
# MAGIC Nine of the ten tables have unique keys at their proposed grain. Only product_cost_greg requires further investigation.

# COMMAND ----------

# MAGIC %md
# MAGIC ### Investigating repeated product cost keys
# MAGIC
# MAGIC The product cost table contains repeated product keys. These records are investigated to determine whether they represent historical cost changes or data quality issues.

# COMMAND ----------

df_cost[df_cost["product_key"].duplicated(keep=False)] \
    .sort_values(["product_key", "as_of"])

# COMMAND ----------

# MAGIC %md
# MAGIC The product cost table contains 621 records representing 575 distinct product keys, with 46 additional occurrences. Further investigation reveals that repeated product keys are associated with different cost prices and cost dates. Some records contain notes indicating cost revisions and supplier increases. However, missing cost dates make it difficult to establish the chronological order of certain cost records. The records will be retained for now, and appropriate cost selection rules will be required during profitability analysis to prevent double counting.

# COMMAND ----------

# MAGIC %md
# MAGIC %md
# MAGIC #### Validation of product cost composite key validation
# MAGIC
# MAGIC The combination of product_key and as_of is examined to determine whether individual product cost records can be uniquely identified.
# MAGIC

# COMMAND ----------

df_cost.duplicated(subset=["product_key", "as_of"]).sum()

# COMMAND ----------

# MAGIC %md
# MAGIC The combination of product_key and as_of contains no repeated values. This indicates that individual product cost records can be distinguished using these two columns.
# MAGIC
# MAGIC However, the presence of 20 missing cost dates prevents this combination from being considered a fully valid primary key. This limitation will be considered when selecting applicable product costs during profitability analysis.

# COMMAND ----------

# MAGIC %md
# MAGIC ### Summary of key uniqueness assessment
# MAGIC
# MAGIC The key uniqueness assessment confirms that there are no repeated combinations of the selected keys.
# MAGIC
# MAGIC Repeated customer and product cost identifiers are associated with historical membership records and different product cost records, respectively. All records will be retained. Appropriate joining and cost selection conditions will be required to prevent double counting.
# MAGIC
# MAGIC The missing dates in the product cost table remain a data quality limitation.

# COMMAND ----------

# MAGIC %md
# MAGIC ### Data validation and consistency checks
# MAGIC
# MAGIC Data validation is conducted to identify invalid, illogical or inconsistent values that may affect the accuracy and reliability of the analysis.

# COMMAND ----------

# MAGIC %md
# MAGIC - **Numerical data validation**
# MAGIC
# MAGIC Numerical variables in the sales table are examined to identify potentially invalid values and unusual transactions that require further investigation.

# COMMAND ----------

df_sales[[
    "quantity",
    "gross_amount",
    "discount_amount",
    "dispensing_fee",
    "net_amount"
]].agg(["min", "max"])

# COMMAND ----------

# MAGIC %md
# MAGIC The numerical assessment reveals both positive and negative values across quantity, gross amount, discount amount, dispensing fee and net amount. Negative values may represent legitimate product returns, refunds or transaction reversals. Further investigation is required before determining whether these records constitute data quality issues.

# COMMAND ----------

# MAGIC %md
# MAGIC #### Investigation of negative values
# MAGIC
# MAGIC Transactions with negative numerical values are examined to determine whether they are consistent with product returns and transaction reversals.

# COMMAND ----------

df_sales[
    (df_sales["quantity"] < 0) |
    (df_sales["gross_amount"] < 0) |
    (df_sales["discount_amount"] < 0) |
    (df_sales["dispensing_fee"] < 0) |
    (df_sales["net_amount"] < 0)
][["quantity", "gross_amount", "discount_amount",
   "dispensing_fee", "net_amount"]].head(20)

# COMMAND ----------

# MAGIC %md
# MAGIC The sample of 20 records reveals that negative quantities are accompanied by negative gross and net amounts. Applicable discounts and dispensing fees are also reversed. This pattern is consistent with legitimate product returns or transaction reversals. Further validation across the entire sales table is required before drawing a conclusion.

# COMMAND ----------

# MAGIC %md
# MAGIC - **Validation of transaction sign consistency**
# MAGIC
# MAGIC Transaction quantities and monetary amounts are examined across the entire sales table to identify inconsistent signs between sales and return transactions.

# COMMAND ----------

print("Return records:", (df_sales["quantity"] < 0).sum())

print("Sale records:", (df_sales["quantity"] > 0).sum())

print("Zero quantity:", (df_sales["quantity"] == 0).sum())

print("Inconsistent returns:", (
    (df_sales["quantity"] < 0) &
    ((df_sales["gross_amount"] > 0) |
     (df_sales["discount_amount"] > 0) |
     (df_sales["dispensing_fee"] > 0) |
     (df_sales["net_amount"] > 0))
).sum())

print("Inconsistent sales:", (
    (df_sales["quantity"] > 0) &
    ((df_sales["gross_amount"] < 0) |
     (df_sales["discount_amount"] < 0) |
     (df_sales["dispensing_fee"] < 0) |
     (df_sales["net_amount"] < 0))
).sum())

# COMMAND ----------

# MAGIC %md
# MAGIC The transaction sign validation identified 308,760 positive sales lines and 6,422 negative sales lines consistent with
# MAGIC product returns or transaction reversals. No zero quantities or inconsistent transaction signs were identified.
# MAGIC
# MAGIC All records will be retained to ensure that net sales and profitability calculations account for returns.

# COMMAND ----------

# MAGIC %md
# MAGIC %md
# MAGIC #### Validation of net sales calculation 
# MAGIC
# MAGIC Net sales = gross amount-discount amount + dispensing fee
# MAGIC
# MAGIC The recorded net amount is compared with the calculated net amount to identify inconsistencies in the sales calculation across all transaction lines.

# COMMAND ----------

calculated_net = (
    df_sales["gross_amount"]
    - df_sales["discount_amount"]
    + df_sales["dispensing_fee"]
)

difference = abs(df_sales["net_amount"] - calculated_net)

print("Inconsistent net amounts:", (difference > 0.01).sum())

# COMMAND ----------

# MAGIC %md
# MAGIC The net sales calculation validation identified no discrepancies exceeding the one-cent tolerance across all 315,182 sales records. The recorded net_amount is consistent with the business formula of gross amount less discount amount plus dispensing fee. The existing net_amount column will therefore be retained and used for subsequent sales analysis.

# COMMAND ----------

# MAGIC %md
# MAGIC - **Validation of discount amount**
# MAGIC
# MAGIC Discount amounts are compared with gross amounts to identify transactions where the discount exceeds the original gross transaction value.

# COMMAND ----------

print("Excessive discounts:",
      (abs(df_sales["discount_amount"]) >
       abs(df_sales["gross_amount"])).sum())

# COMMAND ----------

# MAGIC %md
# MAGIC The discount validation identified no transactions where the absolute discount amount exceeded the absolute gross transaction amount. No corrective action is required.

# COMMAND ----------

# MAGIC %md
# MAGIC - **Validation of product price and cost**
# MAGIC
# MAGIC Product list prices and recorded cost prices are examined to identify zero or negative values that may affect revenue and profitability analysis.

# COMMAND ----------

print("Product list prices")
print("Minimum:", df_product["list_price"].min())
print("Maximum:", df_product["list_price"].max())
print("Zero values:", (df_product["list_price"] == 0).sum())
print("Negative values:", (df_product["list_price"] < 0).sum())

print("\nProduct cost prices")
print("Minimum:", df_cost["cost_price"].min())
print("Maximum:", df_cost["cost_price"].max())
print("Zero values:", (df_cost["cost_price"] == 0).sum())
print("Negative values:", (df_cost["cost_price"] < 0).sum())

# COMMAND ----------

# MAGIC %md
# MAGIC
# MAGIC The product price and cost validation identified no zero or negative values in the product list prices and recorded cost prices. All price and cost records will be retained, as no invalid values were identified based on this validation rule.

# COMMAND ----------

# MAGIC %md
# MAGIC #### Validating date range 
# MAGIC The date dimension is examined to establish the calendar and fiscal periods covered by the dataset. This is important for time-based sales analysis and fiscal period comparisons.

# COMMAND ----------

print("Earliest date:", df_date["date_key"].min())
print("Latest date:", df_date["date_key"].max())

print("Earliest fiscal year:", df_date["fiscal_year"].min())
print("Latest fiscal year:", df_date["fiscal_year"].max())

# COMMAND ----------

# MAGIC %md
# MAGIC
# MAGIC The date dimension covers the period from 1 January 2025 to 1 July 2026, spanning fiscal years 2025 to 2027. The existing fiscal year and fiscal period classifications will be used for fiscal reporting and sales comparisons to maintain consistency with the business calendar.

# COMMAND ----------

# MAGIC %md
# MAGIC - **Validation of date consistency**
# MAGIC Sales dates, customer membership validity periods and campaign dates are examined to identify chronological inconsistencies that may affect the analysis.

# COMMAND ----------

print("Earliest sales date:", df_sales["date_key"].min())
print("Latest sales date:", df_sales["date_key"].max())

print("Invalid membership dates:",
      (df_customer["tier_valid_from"] >
       df_customer["tier_valid_to"]).sum())

# COMMAND ----------

sent_date = pd.to_datetime(df_campaign["sent_date"])

print("Earliest campaign date:", sent_date.min())
print("Latest campaign date:", sent_date.max())

print("Dates outside range:", (
    (sent_date < "2025-01-01") |
    (sent_date > "2026-07-01")
).sum())

# COMMAND ----------

# MAGIC %md
# MAGIC The date validation confirms that sales transactions cover the period from 1 January 2025 to 1 July 2026, consistent with the date dimension coverage.
# MAGIC
# MAGIC No invalid customer membership date sequences were identified.
# MAGIC
# MAGIC All recorded campaign send dates fall on 2 March 2026 and are within the dataset's calendar coverage.
# MAGIC
# MAGIC No corrective action is required based on these date validation checks.

# COMMAND ----------

# MAGIC %md
# MAGIC ### Checking for categorical consistency
# MAGIC Categorical variables are examined to identify inconsistent labels, spelling variations and unexpected classifications that may affect business analysis.

# COMMAND ----------

print("Product categories:")
print(df_product["category"].value_counts())

print("\nMembership tiers:")
print(df_customer["tier"].value_counts())

print("\nCampaign audience groups:")
print(df_campaign["audience_group"].value_counts())

# COMMAND ----------

# MAGIC %md
# MAGIC The categorical assessment identified six product categories, four customer membership tiers and two campaign audience groups.
# MAGIC
# MAGIC No inconsistent labels, spelling variations or unexpected classifications were identified. The existing categorical values will be retained for subsequent analysis.

# COMMAND ----------

# MAGIC %md
# MAGIC ### Checking for referential integrity
# MAGIC Related keys across the source tables are examined to identify unmatched records that may affect data integration, completeness and the accuracy of subsequent business analysis.

# COMMAND ----------

print("Sales - Product:",
      (~df_sales["product_key"].isin(df_product["product_key"])).sum())

print("Sales - Store:",
      (~df_sales["store_key"].isin(df_store["store_key"])).sum())

print("Sales - Date:",
      (~df_sales["date_key"].isin(df_date["date_key"])).sum())

print("Sales - Customer:", (
    df_sales["customer_key"].notna() &
    ~df_sales["customer_key"].isin(df_customer["customer_key"])
).sum())

print("Campaign - Customer:",
      (~df_campaign["customer_key"].isin(df_customer["customer_key"])).sum())

print("Cost - Product:",
      (~df_cost["product_key"].isin(df_product["product_key"])).sum())

print("Legacy Figures - Reports:",
      (~df_legacy_figures["report_id"].isin(df_legacy_reports["report_id"])).sum())

print("Product - Cost Coverage:",
      (~df_product["product_key"].isin(df_cost["product_key"])).sum())

# COMMAND ----------

# MAGIC %md
# MAGIC The referential integrity assessment identified no unmatched records across the seven key-matching relationships examined. However, 223 of the 798 products have no corresponding cost records, representing 27.94% of the product range.
# MAGIC
# MAGIC This incomplete cost coverage represents a limitation for profitability analysis. All products will be retained, and missing costs will be addressed through
# MAGIC appropriate analytical assumptions.

# COMMAND ----------

# MAGIC %md
# MAGIC ### Summary of data validation
# MAGIC
# MAGIC | Validation Check | Key Finding |
# MAGIC |---|---|
# MAGIC | Numerical values | Negative sales values are consistent with returns |
# MAGIC | Transaction signs | No inconsistent transaction signs |
# MAGIC | Net sales calculation | No discrepancies exceeding one cent |
# MAGIC | Discount amounts | No excessive discounts |
# MAGIC | Product prices and costs | No zero or negative prices |
# MAGIC | Sales date range | 1 January 2025 to 1 July 2026 |
# MAGIC | Membership dates | No reversed validity periods |
# MAGIC | Campaign dates | All recorded send dates within the calendar coverage |
# MAGIC | Categorical consistency | No apparent inconsistent labels |
# MAGIC | Referential integrity | No unmatched keys across the seven relationships |
# MAGIC | Product cost coverage | 223 products without cost records |
# MAGIC
# MAGIC The validation checks indicate that the core sales data is internally consistent and suitable for subsequent analysis.
# MAGIC
# MAGIC Incomplete product cost coverage and missing cost dates remain important data quality limitations. These will be considered during data integration
# MAGIC and profitability analysis.

# COMMAND ----------

# MAGIC %md
# MAGIC
# MAGIC # Data Cleaning
# MAGIC
# MAGIC - Our data cleaning decisions are informed by the findings from data inspection and validation.
# MAGIC
# MAGIC - The missing values identified in customer keys, discount funders, campaign send dates and fee bands have identifiable business explanations and will
# MAGIC therefore be retained.
# MAGIC
# MAGIC - Historical customer membership records, repeated product cost records and negative sales transactions will also be retained.
# MAGIC
# MAGIC - No full-row duplicates or invalid numerical values requiring removal were identified during the validation checks.
# MAGIC
# MAGIC - Missing product costs and missing cost dates will be treated as data quality limitations and addressed during data integration and profitability analysis.
# MAGIC
# MAGIC - The original source tables will remain unchanged to preserve data integrity and traceability.

# COMMAND ----------

# MAGIC %md
# MAGIC # Data intergration
# MAGIC ### Data integration strategy
# MAGIC
# MAGIC The fact_sales_line table will serve as the central
# MAGIC table for sales analysis.
# MAGIC
# MAGIC The source tables will be integrated in stages based
# MAGIC on their relationships, granularity and analytical
# MAGIC purpose.
# MAGIC
# MAGIC | Integration | Joining Key | Join Type |
# MAGIC |---|---|---|
# MAGIC | Sales and Product | product_key | LEFT JOIN |
# MAGIC | Sales and Store | store_key | LEFT JOIN |
# MAGIC | Sales and Date | date_key | LEFT JOIN |
# MAGIC | Sales and Customer | customer_key and membership validity dates | LEFT JOIN |
# MAGIC | Sales and Product Cost | product_key and applicable cost date | LEFT JOIN |
# MAGIC | Campaign and Customer Sales | customer_key and relevant analysis period | LEFT JOIN from campaign audience |
# MAGIC | Legacy Reports and Figures | report_id | LEFT JOIN |
# MAGIC | Marketing and Aggregated Sales | month and category | FULL OUTER JOIN |
# MAGIC
# MAGIC - LEFT JOINs will primarily be used to preserve all sales records, including walk-in transactions and products without corresponding cost information.
# MAGIC
# MAGIC - Historical customer membership records and multiple product cost records will require additional date-based joining conditions to prevent duplication.
# MAGIC
# MAGIC - Marketing and legacy reporting data will be integrated separately at the appropriate reporting granularity to prevent double counting.
# MAGIC
# MAGIC - Record counts and sales totals will be compared before and after integration to confirm that data integrity has been maintained.

# COMMAND ----------

# MAGIC %md
# MAGIC ### Creating the core sales dataset
# MAGIC
# MAGIC The sales fact table is integrated with the product, store and date dimensions using LEFT JOINs. This integration enriches sales transactions with product, store, calendar and fiscal information while preserving the original sales line granularity. The resulting dataset will serve as the foundation for subsequent sales analysis and reporting.

# COMMAND ----------

df_core_sales = (
    df_sales
    .merge(df_product, on="product_key", how="left")
    .merge(df_store, on="store_key", how="left")
    .merge(df_date, on="date_key", how="left")
)

# COMMAND ----------

# MAGIC %md
# MAGIC - **Checking to see if the core sale df was created**

# COMMAND ----------

df_core_sales.head()

# COMMAND ----------

# MAGIC %md
# MAGIC #### Validation of the core sales table
# MAGIC
# MAGIC Record counts, unique sales line identifiers and total net sales are compared before and after integration to ensure that the joins have not introduced duplication, data loss or changes in sales totals.

# COMMAND ----------

print("Before integration")
print("Total records:", len(df_sales))
print("Unique sales lines:", df_sales["sales_line_key"].nunique())
print("Total net sales:", round(df_sales["net_amount"].sum(), 2))

print("\nAfter integration")
print("Total records:", len(df_core_sales))
print("Unique sales lines:", df_core_sales["sales_line_key"].nunique())
print("Total net sales:", round(df_core_sales["net_amount"].sum(), 2))

# COMMAND ----------

# MAGIC %md
# MAGIC The core sales integration successfully preserved all 315,182 sales records and unique sales line identifiers. Total net sales remained unchanged at R220,248,575.80. The integration introduced no record duplication, data loss or changes in total net sales.
# MAGIC
# MAGIC The core sales dataset will serve as the foundation for subsequent data integration and business analysis.

# COMMAND ----------

# MAGIC %md
# MAGIC ### Customer integration
# MAGIC Customer membership information is integrated with the core sales dataset using customer identifiers and membership validity dates. A date-aware joining approach is adopted because the customer dimension contains historical membership records. This ensures that sales transactions are matched to the applicable membership tier at the time of purchase while retaining walk-in transactions.

# COMMAND ----------

df_customer_merge = df_core_sales.merge(
    df_customer[["customer_key", "tier", "tier_valid_from",
                 "tier_valid_to", "is_current_tier"]],
    on="customer_key",
    how="left"
)

# COMMAND ----------

df_valid_customer = df_customer_merge[
    (df_customer_merge["date_key"] >=
     df_customer_merge["tier_valid_from"]) &
    (df_customer_merge["date_key"] <=
     df_customer_merge["tier_valid_to"])
]

# COMMAND ----------

df_sales_with_customer = df_core_sales.merge(
    df_valid_customer[["sales_line_key", "tier",
                       "tier_valid_from", "tier_valid_to",
                       "is_current_tier"]],
    on="sales_line_key",
    how="left"
)

# COMMAND ----------

# MAGIC %md
# MAGIC - **Check the newly created sales table wih customers**

# COMMAND ----------

df_sales_with_customer.head()

# COMMAND ----------

# MAGIC %md
# MAGIC
# MAGIC #### Validation of customer integration
# MAGIC
# MAGIC The integrated dataset is validated to ensure that historical customer membership records have not introduced sales duplication or data loss. Record counts, unique sales line identifiers, net sales totals and unmatched membership records are examined.

# COMMAND ----------

print("Total records:", len(df_sales_with_customer))

print("Unique sales lines:",
      df_sales_with_customer["sales_line_key"].nunique())

print("Total net sales:",
      round(df_sales_with_customer["net_amount"].sum(), 2))

print("Walk-in records:",
      df_sales_with_customer["customer_key"].isnull().sum())

print("Unmatched membership records:", (
    df_sales_with_customer["customer_key"].notna() &
    df_sales_with_customer["tier"].isnull()
).sum())

# COMMAND ----------

# MAGIC %md
# MAGIC The customer integration successfully preserved all 315,182 sales records and total net sales of R220,248,575.80. All registered customer transactions were matched to an applicable membership record based on the transaction date. The 25,669 walk-in sales records were also retained. No sales duplication or data loss was identified following customer integration.

# COMMAND ----------

# MAGIC %md
# MAGIC ### Product cost integration
# MAGIC - **Product cost selection strategy**
# MAGIC
# MAGIC - Product cost integration requires a date-aware approach because some products have multiple recorded cost prices. The most recent dated cost recorded on or before the transaction date will be selected.
# MAGIC
# MAGIC - Undated cost records will be retained in the source data but excluded from date-based cost matching.
# MAGIC
# MAGIC - Sales records without an applicable product cost will be retained and flagged as having missing costs.
# MAGIC
# MAGIC - The as_of date is assumed to represent the date from which a recorded cost can be applied until a subsequent dated cost becomes available.
# MAGIC
# MAGIC - This assumption and incomplete cost coverage represent limitations of the profitability analysis.

# COMMAND ----------

df_cost_merge = df_sales_with_customer.merge(
    df_cost[["product_key", "cost_price", "as_of"]],
    on="product_key",
    how="left"
)

# COMMAND ----------

df_valid_cost = df_cost_merge[
    df_cost_merge["as_of"].notna() &
    (df_cost_merge["as_of"] <= df_cost_merge["date_key"])
]

# COMMAND ----------

df_latest_cost = (
    df_valid_cost
    .sort_values("as_of", ascending=False)
    .drop_duplicates(subset=["sales_line_key"], keep="first")
)

# COMMAND ----------

df_sales_with_cost = df_sales_with_customer.merge(
    df_latest_cost[["sales_line_key", "cost_price", "as_of"]],
    on="sales_line_key",
    how="left"
)

df_sales_with_cost = df_sales_with_cost.rename(
    columns={"as_of": "cost_date"}
)

# COMMAND ----------

# MAGIC %md
# MAGIC - **Preview sales with cost**

# COMMAND ----------

df_sales_with_cost[[
    "sales_line_key", "product_key", "date_key",
    "cost_price", "cost_date"
]].head(10)

# COMMAND ----------

# MAGIC %md
# MAGIC ### Validation of product cost integration
# MAGIC The integrated dataset is examined to confirm that all sales records and net sales totals have been preserved.
# MAGIC
# MAGIC Transaction-level cost coverage is also assessed to establish the extent of missing applicable costs and its implications for profitability analysis.

# COMMAND ----------

print("Total records:", len(df_sales_with_cost))

print("Unique sales lines:",
      df_sales_with_cost["sales_line_key"].nunique())

print("Total net sales:",
      round(df_sales_with_cost["net_amount"].sum(), 2))

print("Records with cost:",
      df_sales_with_cost["cost_price"].notna().sum())

print("Records without cost:",
      df_sales_with_cost["cost_price"].isna().sum())

print("Cost coverage percentage:",
      round(df_sales_with_cost["cost_price"].notna().mean() * 100, 2))

# COMMAND ----------

# MAGIC %md
# MAGIC The product cost integration successfully preserved all 315,182 sales records and total net sales of R220,248,575.80. However, only 51,915 sales records (16.47%) were matched to applicable dated product costs.
# MAGIC
# MAGIC The remaining 263,267 records (83.53%) have no applicable costs under the adopted date-based cost selection strategy. This represents a significant limitation for profitability analysis and requires consideration of alternative cost estimation approaches.
# MAGIC
# MAGIC Missing costs will not be treated as zero.

# COMMAND ----------

# MAGIC %md
# MAGIC ### Campaign data integration
# MAGIC The campaign audience table will serve as the starting table for campaign performance analysis. Customer sales will be aggregated at customer level for the relevant campaign analysis period before integration.
# MAGIC
# MAGIC A LEFT JOIN will be used to retain all treatment and holdout participants, including customers who made no purchases during the analysis period. This approach preserves the campaign audience granularity and prevents double counting.
# MAGIC
# MAGIC Customer sales are aggregated over equal 28-day pre-campaign and post-campaign periods. The campaign send date of 2 March 2026 is used as the reference point.
# MAGIC
# MAGIC The aggregated sales are integrated with the campaign audience table to retain all participants, including those who made no purchases. The 28-day measurement window is an analytical assumption adopted to support consistent comparison.

# COMMAND ----------

df_campaign.groupby([
    "campaign_id",
    "campaign_name",
    "audience_group"
]).size().reset_index(name="audience_size")

# COMMAND ----------

# MAGIC %md
# MAGIC - **Precampaign sale aggregate**

# COMMAND ----------

df_pre_campaign = df_core_sales[
    pd.to_datetime(df_core_sales["date_key"]).between(
        "2026-02-02", "2026-03-01")
].groupby("customer_key")["net_amount"].sum().reset_index()

df_pre_campaign = df_pre_campaign.rename(
    columns={"net_amount": "pre_campaign_sales"}
)

# COMMAND ----------

# MAGIC %md
# MAGIC - **Post campaign sales aggregation**

# COMMAND ----------

df_post_campaign = df_core_sales[
    pd.to_datetime(df_core_sales["date_key"]).between(
        "2026-03-02", "2026-03-29")
].groupby("customer_key")["net_amount"].sum().reset_index()

df_post_campaign = df_post_campaign.rename(
    columns={"net_amount": "post_campaign_sales"}
)

# COMMAND ----------

# MAGIC %md
# MAGIC - **Intergrate with campaign audience**

# COMMAND ----------

df_campaign_sales = (
    df_campaign
    .merge(df_pre_campaign, on="customer_key", how="left")
    .merge(df_post_campaign, on="customer_key", how="left")
)

df_campaign_sales[[
    "pre_campaign_sales", "post_campaign_sales"
]] = df_campaign_sales[[
    "pre_campaign_sales", "post_campaign_sales"
]].fillna(0)

# COMMAND ----------

# MAGIC %md
# MAGIC - **Preview outputs**

# COMMAND ----------

df_campaign_sales.head()

# COMMAND ----------

# MAGIC %md
# MAGIC #### Validation of campaign integration
# MAGIC
# MAGIC The integrated campaign dataset is validated to ensure that all original campaign participants have been retained.
# MAGIC
# MAGIC Record counts, unique customers and audience group distributions are examined to identify potential duplication or loss of records.

# COMMAND ----------

df_campaign_sales.groupby("audience_group").agg(
    total_records=("customer_key", "size"),
    unique_customers=("customer_key", "nunique")
).reset_index()

# COMMAND ----------

# MAGIC %md
# MAGIC
# MAGIC The campaign integration successfully retained all 3,476 campaign participants, comprising 1,054 holdout and 2,422 treatment participants.
# MAGIC
# MAGIC The total record counts and unique customer
# MAGIC counts are identical within each audience group,
# MAGIC confirming that no duplication or loss of
# MAGIC participants occurred during integration.
# MAGIC
# MAGIC The integrated dataset is suitable for subsequent
# MAGIC campaign performance analysis, subject to the
# MAGIC adopted measurement period assumptions.

# COMMAND ----------

# MAGIC %md
# MAGIC #### Confirming marketing data granularity
# MAGIC
# MAGIC The marketing dataset is examined to confirm its reporting sources and the uniqueness of month and category combinations. This ensures that the subsequent integration does not duplicate aggregated sales figures.

# COMMAND ----------

# MAGIC %md
# MAGIC - **Checking reporting source**

# COMMAND ----------

df_marketing["source"].value_counts()

# COMMAND ----------

# MAGIC %md
# MAGIC - **Checking month and category uniqueness**

# COMMAND ----------

df_marketing.duplicated(
    subset=["month", "category"]
).sum()

# COMMAND ----------

# MAGIC %md
# MAGIC The marketing dataset contains no duplicate month and category combinations. This confirms that month and category can be used together as integration keys without duplicating aggregated sales figures.

# COMMAND ----------

# MAGIC %md
# MAGIC ### Aggregating sales data
# MAGIC The core sales dataset is aggregated by calendar month and product category to align its granularity with the marketing dataset. Net sales are summed for each month and category combination to facilitate subsequent reconciliation.

# COMMAND ----------

df_monthly_sales = (
    df_core_sales.assign(
        month=pd.to_datetime(df_core_sales["date_key"])
        .dt.to_period("M").dt.to_timestamp()
    )
    .groupby(["month", "category"])["net_amount"]
    .sum()
    .reset_index(name="net_sales")
)

# COMMAND ----------

# MAGIC %md
# MAGIC - **Preview monthly sales**

# COMMAND ----------

df_monthly_sales.head(10)

# COMMAND ----------

# MAGIC %md
# MAGIC
# MAGIC #### Marketing and sales integration
# MAGIC
# MAGIC The aggregated monthly sales dataset is integrated with the marketing dataset using month and category as the joining keys. A FULL OUTER JOIN is applied to preserve records from both datasets and identify any differences in reporting coverage. The original sales measures are retained separately to support subsequent reconciliation.

# COMMAND ----------

df_marketing["month"] = pd.to_datetime(
    df_marketing["month"]
)

# COMMAND ----------

df_marketing_reconciliation = df_monthly_sales.merge(
    df_marketing,
    on=["month", "category"],
    how="outer"
)

df_marketing_reconciliation = (
    df_marketing_reconciliation.rename(
        columns={"sales_value": "marketing_sales"}
    )
)

# COMMAND ----------

# MAGIC %md
# MAGIC - **Preview net sales and marketing sales reconciliation**

# COMMAND ----------

df_marketing_reconciliation.head(10)

# COMMAND ----------

# MAGIC %md
# MAGIC #### Validation of marketing integration
# MAGIC
# MAGIC The integrated dataset is validated to confirm the preservation of sales totals, marketing records and month-category granularity. Unmatched records are identified to establish potential differences in reporting coverage.

# COMMAND ----------

df = df_marketing_reconciliation

print("Total records:", len(df))

print("Unique records:",
      len(df[["month", "category"]].drop_duplicates()))

print("Total net sales:", round(df["net_sales"].sum(), 2))

print("Marketing records:", df["marketing_sales"].count())

print("Missing net sales:", df["net_sales"].isna().sum())

print("Missing marketing sales:",
      df["marketing_sales"].isna().sum())

# COMMAND ----------

# MAGIC %md
# MAGIC #### Investigating unmatched marketing records
# MAGIC
# MAGIC Records without corresponding marketing sales values are examined to establish differences in reporting coverage between the two datasets.

# COMMAND ----------

df_marketing_reconciliation[
    df_marketing_reconciliation["marketing_sales"].isna()
]

# COMMAND ----------

# MAGIC %md
# MAGIC The marketing integration successfully preserved all 114 unique month-category combinations and total net sales of R220,248,575.80. All 108 marketing records were retained. The six unmatched records correspond to July 2026, which is not covered by the marketing dataset. These records will be retained but excluded from direct marketing reconciliation comparisons.
# MAGIC
# MAGIC Marketing reconciliation will therefore focus on the common reporting period from January 2025 to June 2026.

# COMMAND ----------

# MAGIC %md
# MAGIC ### Legacy reporting integration
# MAGIC - **Integration strategy**
# MAGIC
# MAGIC The legacy reports and legacy report figures datasets are integrated using report_id.
# MAGIC
# MAGIC A LEFT JOIN is adopted to retain all existing reports, including those without corresponding reported figures.
# MAGIC
# MAGIC The integration supports the identification of conflicting reporting definitions, reconciliation of reported figures and assessment of reports for potential retirement.

# COMMAND ----------

df_legacy_reporting = df_legacy_reports.merge(
    df_legacy_figures,
    on="report_id",
    how="left"
)

# COMMAND ----------

# MAGIC %md
# MAGIC - **Preview legacy reporting**

# COMMAND ----------

df_legacy_reporting.head(10)

# COMMAND ----------

# MAGIC %md
# MAGIC ### Validation of legacy reporting integration
# MAGIC The integrated legacy reporting dataset is validated to confirm that all original reports and reported figures have been retained.
# MAGIC
# MAGIC Reports without corresponding figures are identified to establish the completeness of the available reporting information.

# COMMAND ----------

print("Total records:", len(df_legacy_reporting))

print("Unique reports:",
      df_legacy_reporting["report_id"].nunique())

print("Reported figures:",
      df_legacy_reporting["measure"].count())

print("Reports without figures:",
      df_legacy_reporting.loc[
          df_legacy_reporting["measure"].isna(),
          "report_id"
      ].nunique())

# COMMAND ----------

# MAGIC %md
# MAGIC The legacy reporting integration successfully retained all 12 original reports and 16 reported figures. Seven reports have no corresponding figures
# MAGIC in the supplied dataset. The resulting 23 records reflect the expected one-to-many relationship between reports and reported figures.
# MAGIC
# MAGIC No original reports or reported figures were excluded during integration.

# COMMAND ----------

# MAGIC %md
# MAGIC ### Data integration summary
# MAGIC
# MAGIC All ten source tables were successfully incorporated into purpose-specific analytical datasets. Integration strategies were selected based on table relationships, data granularity and business requirements. Validation confirmed the preservation of original sales records, net sales totals, campaign participants and legacy reports.
# MAGIC
# MAGIC Key limitations and analytical considerations:
# MAGIC
# MAGIC - Historical product cost coverage is 16.47%.
# MAGIC - Customer membership records contain historical
# MAGIC   tier changes requiring date-based integration.
# MAGIC - Marketing data excludes July 2026.
# MAGIC - Seven legacy reports have no supplied figures.
# MAGIC - The campaign dataset uses a supplementary
# MAGIC   28-day measurement window, while the legacy
# MAGIC   campaign report uses a 12-week window.
# MAGIC
# MAGIC These considerations will inform subsequent business analysis and interpretation.
# MAGIC

# COMMAND ----------

# MAGIC %md
# MAGIC # Answering Business Questions
# MAGIC
# MAGIC This section addresses the business questions using the integrated and validated analytical datasets. The analysis focuses on sales performance, customer behaviour, category profitability, campaign effectiveness and legacy reporting reconciliation. Findings are interpreted in relation to business objectives, data limitations and analytical asumptions.

# COMMAND ----------

# MAGIC %md
# MAGIC ### Question 1: What were the net sales by category for each fiscal period of FY2026 and FY2027 to date?
# MAGIC
# MAGIC Net sales performance is assessed by product category and fiscal period for FY2026 and FY2027 to date using the core sales dataset. The 4-4-5 fiscal calendar is used rather than the standard calendar months. Available fiscal periods are examined to establish the reporting coverage and identify incomplete financial periods.

# COMMAND ----------

df_fiscal_coverage = (
    df_core_sales[
        df_core_sales["fiscal_year"].isin([2026, 2027])
    ]
    .groupby(["fiscal_year", "fiscal_period",
    "fiscal_period_label"])
    .agg(
        start_date=("date_key", "min"),
        end_date=("date_key", "max")
    )
    .reset_index()
)

display(df_fiscal_coverage)

# COMMAND ----------

# MAGIC %md
# MAGIC The fiscal period coverage analysis identified 12 fiscal periods for FY2026 and five fiscal periods for FY2027. FY2026 covers 24 February 2025 to 22 February 2026, while FY2027 covers 23 February 2026 to 1 July 2026. FY2027 P05 contains only partial sales data,covering 22 June 2026 to 1 July 2026. This limitation will be considered when comparing sales performance across fiscal periods and years.

# COMMAND ----------

df_category_sales = (
    df_core_sales[
        df_core_sales["fiscal_year"].isin([2026, 2027])
    ]
    .groupby([
        "fiscal_year",
        "fiscal_period",
        "fiscal_period_label",
        "category"
    ])["net_amount"]
    .sum()
    .reset_index(name="net_sales")
)

df_category_sales["net_sales"] = (
    df_category_sales["net_sales"].round(2)
)

display (df_category_sales)

# COMMAND ----------

# MAGIC %md
# MAGIC ### Visualising net sales by category over time

# COMMAND ----------

df_category_sales.pivot(
    index="fiscal_period_label",
    columns="category",
    values="net_sales"
).plot(figsize=(14, 6), marker="o")

plt.title("Net Sales by Category and Fiscal Period")
plt.xlabel("Fiscal Period")
plt.ylabel("Net Sales (R)")
plt.xticks(rotation=45)
plt.legend(title="Category")
plt.tight_layout()
plt.show()

# COMMAND ----------

# MAGIC %md
# MAGIC ### Interpretation of findings
# MAGIC Beauty and Dispensary consistently emerged as the leading revenue-generating categories, while Wellness food recorded the lowest net sales. FY2027 P03 recorded the highest individual category sales, with Beauty generating approximately R4.83 million. All six categories recorded higher net sales in FY2027 P03 than in FY2026 P03, indicating improved sales performance for that period. Recurring sales peaks in P03, P06, P09 and P12 of FY2026 may partly be attributed to the longer five-week periods under the 4-4-5 fiscal calendar. The apparent decline in FY2027 P05 should not be interpreted as poor sales performance because the period contains only 10 days of sales data.
# MAGIC
# MAGIC ### Business implications
# MAGIC Management should prioritise monitoring the performance of Beauty and Dispensary while investigating growth opportunities in lower-revenue categories. Sales performance comparisons should account for differences in fiscal period length and incomplete reporting periods. Higher net sales should not automatically be interpreted as higher profitability.

# COMMAND ----------

# MAGIC %md
# MAGIC ### Question 2: Wellness Club Membership and Annual Spending
# MAGIC
# MAGIC This analysis establishes the number of unique Wellness Club members and examines their annual spending behaviour.
# MAGIC
# MAGIC Historical membership records are accounted for to prevent double counting, while walk-in customers are excluded from membership spending analysis.

# COMMAND ----------

df_customer["customer_key"].nunique()

# COMMAND ----------

# MAGIC %md
# MAGIC - **Calculating spending statistics**

# COMMAND ----------

df_annual_member_spending = (
    df_sales_with_customer[
        (df_sales_with_customer["fiscal_year"] == 2026) &
        (df_sales_with_customer["customer_key"].notna())
    ]
    .groupby("customer_key")["net_amount"]
    .sum()
    .reset_index(name="annual_spending")
)

# COMMAND ----------

# MAGIC %md
# MAGIC - **Calculating spending statistics**

# COMMAND ----------

print("Purchasing members:",
      len(df_annual_member_spending))

print("Total member spending:",
      round(df_annual_member_spending["annual_spending"].sum(), 2))

print("Average annual spending:",
      round(df_annual_member_spending["annual_spending"].mean(), 2))

print("Median annual spending:",
      round(df_annual_member_spending["annual_spending"].median(), 2))

# COMMAND ----------

# MAGIC %md
# MAGIC ### Visualising customer spending

# COMMAND ----------

plt.figure(figsize=(10, 5))

plt.hist(
    df_annual_member_spending["annual_spending"],
    bins=30,
    edgecolor="black"
)

plt.title("Distribution of Annual Member Spending")
plt.xlabel("Annual Spending (R)")
plt.ylabel("Number of Members")
plt.tight_layout()
plt.show()

# COMMAND ----------

# MAGIC %md
# MAGIC #### Interpretation of findings
# MAGIC
# MAGIC The Wellness Club customer master contains 6,240 unique members, of whom 6,237 recorded transactions during FY2026. Total annual member spending amounted to
# MAGIC R133,830,992.21, with average annual spending of R21,457.59 per purchasing member. Median annual spending was R12,334.13. The substantial difference between mean and median spending suggests that higher-spending members influence the overall average. The median may therefore provide a more representative measure of typical member spending.
# MAGIC
# MAGIC #### Business implications
# MAGIC
# MAGIC Management should consider segmenting members according to their spending behaviour to support targeted marketing, customer retention and personalised loyalty initiatives. The analysis uses FY2026 as the complete financial year and excludes walk-in customers. The registered member count reflects the supplied customer master rather than a historical membership snapshot at the end of FY2026.

# COMMAND ----------

# MAGIC %md
# MAGIC ### Question 3: Sales growth by category and store
# MAGIC
# MAGIC This analysis investigates net sales growth over the 18 months of available sales history. The analysis compares three six-month periods to identify categories and stores contributing to sales growth. Net sales, sales volume and average net selling price are examined to distinguish between price and volume effects.July 2026 is excluded because it contains incomplete monthly sales data.

# COMMAND ----------

# MAGIC %md
# MAGIC - **Sales performance over 18 months**

# COMMAND ----------

df_growth = df_core_sales[
    df_core_sales["date_key"].between(
        pd.Timestamp("2025-01-01").date(), pd.Timestamp("2026-06-30").date()
    )
].copy()

df_growth["sales_period"] = np.select(
    [
        df_growth["date_key"] < pd.Timestamp("2025-07-01").date(),
        df_growth["date_key"] < pd.Timestamp("2026-01-01").date()
    ],
    ["H1 2025", "H2 2025"],
    default="H1 2026"
)

df_sales_growth_base = (
    df_growth.groupby(
        ["sales_period", "category", "store_key", "product_key"]
    )
    .agg(
        net_sales=("net_amount", "sum"),
        sales_volume=("quantity", "sum")
    )
    .reset_index()
)

# COMMAND ----------

# MAGIC %md
# MAGIC - **Overal sales performance**

# COMMAND ----------

df_growth_summary = (
    df_sales_growth_base.groupby("sales_period")
    [["net_sales", "sales_volume"]]
    .sum()
    .reset_index()
)

df_growth_summary["average_net_price"] = (
    df_growth_summary["net_sales"] /
    df_growth_summary["sales_volume"]
)

display(df_growth_summary.round(2))

# COMMAND ----------

# MAGIC %md
# MAGIC Net sales increased from R68.82 million in H1 2025 to R78.64 million in H1 2026, an increase of R9.82 million (14.3%). Over the same period, net units sold rose by 7.4%, while average net sales per unit increased from R551.81 to R587.05 (6.4%). Both measures rose, so the next step is to quantify how much each contributed to sales growth. The rise in average net sales per unit could also reflect a change in the mix of products sold.

# COMMAND ----------

# MAGIC %md
# MAGIC ### Sales growth by category

# COMMAND ----------

periods = ["H1 2025", "H1 2026"]

category_growth = (
    df_sales_growth_base[df_sales_growth_base["sales_period"].isin(periods)]
    .pivot_table(
        index="category",
        columns="sales_period",
        values="net_sales",
        aggfunc="sum",
        fill_value=0,
    )
    .reindex(columns=periods, fill_value=0)
    .reset_index()
)

category_growth["sales_growth"] = (
    category_growth["H1 2026"] - category_growth["H1 2025"]
)

category_growth["growth_pct"] = (
    category_growth["sales_growth"]
    / category_growth["H1 2025"].replace(0, float("nan"))
    * 100
)

display(category_growth.sort_values("sales_growth", ascending=False).round(2))

# COMMAND ----------

# MAGIC %md
# MAGIC Beauty contributed the most to net sales growth between H1 2025 and H1 2026, adding R4.60 million and accounting for about 47% of total growth. Baby was the second-largest contributor, adding R1.97 million. Wellness food had the highest percentage growth at 26.73%, adding R560,508 from a smaller sales base. All six categories grew.

# COMMAND ----------

# MAGIC %md
# MAGIC ### Sales growth by store

# COMMAND ----------

periods = ["H1 2025", "H1 2026"]
sales = df_sales_growth_base[df_sales_growth_base["sales_period"].isin(periods)]

store_growth = (
    sales.groupby(["store_key", "sales_period"])["net_sales"]
    .sum()
    .unstack(fill_value=0)
    .reindex(columns=periods, fill_value=0)
    .reset_index()
)

store_growth["sales_growth"] = store_growth["H1 2026"] - store_growth["H1 2025"]
store_growth["growth_pct"] = (
    100 * store_growth["sales_growth"]
    / store_growth["H1 2025"].replace(0, float("nan"))
)

display(
    store_growth.sort_values(
        ["sales_growth", "store_key"], ascending=[False, True]
    ).round(2)
)

# COMMAND ----------

# MAGIC %md
# MAGIC Between H1 2025 and H1 2026, net sales increased at 39 of the 40 stores. S026 added the most in rand terms at R1.74 million, followed by S017 (R1.09 million) and S009 (R765,179). Together, those three stores accounted for about 37% of total net sales growth. S009 recorded the highest percentage increase at 37.97%. S032 was the only store where net sales fell, declining by R72,026 (4.64%).

# COMMAND ----------

# MAGIC %md
# MAGIC ### Sales growth by price and volume
# MAGIC This section compares H1 2025 with H1 2026 to explain what drove the change in net sales. The calculation compares the same product at the same store and splits growth into three parts:
# MAGIC
# MAGIC - Volume effect - measures the change in units sold using the H1 2025 net sales per unit.
# MAGIC - Net price effect - measures the change in net sales per unit using the H1 2026 units sold. Net sales per unit can reflect selling prices, discounts and dispensing fees.
# MAGIC - Other growth - captures the change for product–store pairs with zero or negative net units in either period, where the two effects cannot be reliably separated.
# MAGIC
# MAGIC The three components should add up to the total change in net sales.

# COMMAND ----------

periods = ["H1 2025", "H1 2026"]
metrics = ["net_sales", "sales_volume"]
keys = ["category", "store_key", "product_key"]

sales = df_sales_growth_base[
    df_sales_growth_base["sales_period"].isin(periods)
]

comparison = (
    sales.groupby(keys + ["sales_period"], dropna=False)[metrics]
    .sum()
    .unstack(fill_value=0)
)

sales_2025 = comparison[("net_sales", "H1 2025")]
sales_2026 = comparison[("net_sales", "H1 2026")]
units_2025 = comparison[("sales_volume", "H1 2025")]
units_2026 = comparison[("sales_volume", "H1 2026")]

comparable = (units_2025 > 0) & (units_2026 > 0)
net_price_2025 = sales_2025 / units_2025.where(comparable)
net_price_2026 = sales_2026 / units_2026.where(comparable)

price_volume_growth = comparison.index.to_frame(index=False)
price_volume_growth["sales_growth"] = (sales_2026 - sales_2025).to_numpy()
price_volume_growth["volume_effect"] = (
    ((units_2026 - units_2025) * net_price_2025).fillna(0).to_numpy()
)
price_volume_growth["net_price_effect"] = (
    (units_2026 * (net_price_2026 - net_price_2025)).fillna(0).to_numpy()
)
price_volume_growth["other_growth"] = (
    (sales_2026 - sales_2025).where(~comparable, 0).to_numpy()
)

effects = ["sales_growth", "volume_effect", "net_price_effect", "other_growth"]
display(price_volume_growth[effects].sum().round(2).to_frame().T)

# COMMAND ----------

# MAGIC %md
# MAGIC ### Interpretation of results
# MAGIC
# MAGIC Net sales increased by R9.82 million between H1 2025 and H1 2026. Selling more units contributed R5.47 million (55.7% of total growth), while higher net sales per unit contributed R3.69 million (37.6%).
# MAGIC
# MAGIC The remaining R652,986.74 (6.7%) came from product–store pairs with zero or negative net units in at least one period. For those pairs, the change could not be split reliably into price and volume effects.
# MAGIC
# MAGIC The three components add up to R9,818,719.23, matching the total increase in net sales.
# MAGIC
# MAGIC ### Business interpretation
# MAGIC
# MAGIC Higher unit sales were the biggest driver of growth, contributing R5.47 million. The Head of Retail should identify which products and stores sold more units and check whether those gains can be sustained through reliable stock availability and replenishment.
# MAGIC
# MAGIC Higher net sales per unit also contributed R3.69 million. Before using that result to justify price increases, Retail and Finance should check how much came from selling prices, discounts and dispensing fees. That will help them decide which actions are worth repeating.

# COMMAND ----------

# MAGIC %md
# MAGIC # Question 4 - Category earnings and marketing reconciliation
# MAGIC
# MAGIC #### Net sales ranking by category
# MAGIC
# MAGIC Compare the gold-layer and Marketing totals by category for January 2025
# MAGIC through June 2026. July is excluded because gold-layer sales cover only
# MAGIC part of the month and Marketing has no July figures.

# COMMAND ----------

months = df_marketing_reconciliation["month"]

category_earnings = (
    df_marketing_reconciliation.loc[
        (months >= "2025-01-01") & (months < "2026-07-01")
    ]
    .groupby("category", as_index=False)[["net_sales", "marketing_sales"]]
    .sum(min_count=1)
    .rename(columns={"net_sales": "gold_net_sales"})
    .sort_values("gold_net_sales", ascending=False)
)

display(category_earnings.round(2))

# COMMAND ----------

# MAGIC %md
# MAGIC #### Interpretation of results
# MAGIC
# MAGIC From January 2025 to June 2026, Beauty recorded the highest gold-layer net sales at R60.36 million, followed by Dispensary at R56.88 million. Together, they accounted for 53.3% of total gold-layer net sales.
# MAGIC
# MAGIC Both sources ranked all six categories in the same order. Marketing reported lower sales for every category. Its total was R201.78 million, compared with R219.84 million in the gold layer, a gap of R18.06 million.
# MAGIC
# MAGIC #### Business interpretation
# MAGIC
# MAGIC Beauty and Dispensary generate more than half of net sales, so changes in either category can materially affect overall retail performance. The Head of Retail should monitor both categories closely in monthly reviews.
# MAGIC
# MAGIC For official net sales reporting, I would use the gold-layer figures because they can be traced back to individual sales lines. The agreement between the sources supports the category ranking. The R18.06 million gap should be reconciled with Marketing before its totals are used in performance reviews.
# MAGIC
# MAGIC For decisions about which categories to invest in, I would assess gross profit alongside net sales. That requires reliable product costs and a clear view of how much of each category’s sales those costs cover.

# COMMAND ----------

# MAGIC %md
# MAGIC #### Reconciling Gold-Layer and Marketing Sales
# MAGIC
# MAGIC For each month from January 2025 to June 2026, I calculate the
# MAGIC difference between gold-layer net sales and Marketing sales. I then
# MAGIC subtract dispensing fees to see how much of the gap remains.

# COMMAND ----------

complete_months = df_marketing_reconciliation[
    (df_marketing_reconciliation["month"] >= "2025-01-01")
    & (df_marketing_reconciliation["month"] < "2026-07-01")
]

monthly_totals = complete_months.groupby("month")[
    ["net_sales", "marketing_sales"]
].sum(min_count=1)
monthly_totals.index = pd.to_datetime(monthly_totals.index)

dates = pd.to_datetime(df_core_sales["date_key"])
in_scope = (dates >= "2025-01-01") & (dates < "2026-07-01")

monthly_fees = (
    df_core_sales.loc[in_scope, "dispensing_fee"]
    .groupby(dates[in_scope].dt.to_period("M").dt.to_timestamp())
    .sum(min_count=1)
    .rename("dispensing_fees")
)

monthly_gap = monthly_totals.join(monthly_fees)
monthly_gap["total_gap"] = monthly_gap["net_sales"] - monthly_gap["marketing_sales"]
monthly_gap["remaining_gap"] = monthly_gap["total_gap"] - monthly_gap["dispensing_fees"]

display(
    monthly_gap[["total_gap", "dispensing_fees", "remaining_gap"]]
    .sort_index()
    .round(2)
    .reset_index()
)

# COMMAND ----------

# MAGIC %md
# MAGIC #### Interpretation of results
# MAGIC
# MAGIC Gold-layer net sales were R18,060,886.76 higher than Marketing’s reported sales from January 2025 to June 2026. Dispensing fees account for R13,026,912.39, or 72.1% of the gap. After removing those fees, R5,033,974.37 remains.
# MAGIC
# MAGIC The largest remaining differences were in June 2026 (R3,852,316.25) and April 2026 (R1,301,354.42), when Marketing reported less than the gold layer after removing fees. November 2025 moved in the opposite direction. Marketing reported R544,095.97 more than the gold layer after removing fees. The other 15 months contributed a net difference of R424,399.67.
# MAGIC
# MAGIC #### Business interpretation
# MAGIC
# MAGIC The gold layer should be used for official net sales reporting because its totals can be traced to individual sales lines and its definition includes dispensing fees. The comparison suggests Marketing may be using a sales measure that excludes those fees.``
# MAGIC
# MAGIC Marketing should check the April and June extracts for missing or filtered sales and review whether any adjustments affected November. The reconciliation shows how much differs and when. Confirming the causes requires checking how Marketing produced those figures.

# COMMAND ----------

from matplotlib.ticker import StrMethodFormatter

gap = monthly_gap["remaining_gap"].sort_index() / 1_000_000
colors = ["#2563EB" if value >= 0 else "#D97706" for value in gap]

fig, ax = plt.subplots(figsize=(12, 4))
ax.bar(gap.index.strftime("%b %Y"), gap, color=colors)
ax.axhline(0, color="#444444", linewidth=1)
ax.set_title("Monthly sales gap after removing dispensing fees")
ax.set_ylabel("Gold sales minus Marketing sales (R million)")
ax.yaxis.set_major_formatter(StrMethodFormatter("R{x:,.1f}m"))
ax.tick_params(axis="x", rotation=45)
fig.tight_layout()
plt.show()

# COMMAND ----------

# MAGIC %md
# MAGIC April and June 2026 had the largest gaps after removing dispensing fees, with Marketing reporting R1.30 million and R3.85 million less than the gold layer, respectively. November 2025 moved in the opposite direction, with Marketing reporting R544,095.97 more. These three months are the priorities for reviewing how Marketing produced its figures.

# COMMAND ----------

# MAGIC %md
# MAGIC #### Product cost coverage check
# MAGIC
# MAGIC Before estimating gross profit, check that joining product costs has kept one row per sales line and measure the percentage of sales lines with a recorded product cost.

# COMMAND ----------

sales = df_sales_with_cost
total_records = len(sales)
records_with_cost = sales["cost_price"].count()

cost_coverage = pd.DataFrame([{
    "total_records": total_records,
    "unique_sales_lines": sales["sales_line_key"].nunique(),
    "records_with_cost": records_with_cost,
    "records_without_cost": total_records - records_with_cost,
    "cost_coverage_pct": round(100 * records_with_cost / total_records, 2),
}])

display(cost_coverage)

# COMMAND ----------

# MAGIC %md
# MAGIC #### Interpretation of results
# MAGIC
# MAGIC The cost join returned 315,182 rows and 315,182 unique sales-line IDs,
# MAGIC matching the original sales count. Of those lines, 51,915 (16.47%) had
# MAGIC a recorded product cost and 263,267 (83.53%) had no recorded cost.
# MAGIC
# MAGIC #### Business interpretation
# MAGIC
# MAGIC The Head of Retail can use the gold-layer net sales ranking to see
# MAGIC which categories generate the most revenue. Any gross profit ranking
# MAGIC based on the costed sales lines should be treated as provisional.
# MAGIC Cost coverage may differ by category, so a category could rank lower
# MAGIC simply because fewer of its sales lines have a recorded cost.
# MAGIC
# MAGIC Finance and Merchandise should confirm which costs apply to each sale
# MAGIC date and investigate where coverage is weakest before the profit
# MAGIC ranking is used to guide investment decisions.

# COMMAND ----------

# MAGIC %md
# MAGIC #### Question 4 Conclusion
# MAGIC
# MAGIC Beauty and Dispensary were the leading categories by net sales. The gold-layer ranking is defensible because its figures can be traced to individual sales lines.
# MAGIC
# MAGIC Product costs were recorded for 16.47% of sales lines in the full cost-joined view. A reliable gross profit ranking would require better cost coverage and confirmation from Finance and Merchandise that the recorded costs apply to the relevant sale dates.

# COMMAND ----------

# MAGIC %md
# MAGIC # Question 5 - March 2026 campaign performance
# MAGIC
# MAGIC #### Check the campaign audience
# MAGIC
# MAGIC Confirm the number of customers in each audience group, check for duplicate customer records within each group and see whether holdout members have a recorded send date.

# COMMAND ----------

campaign_audience_check = (
    df_campaign
    .groupby(["campaign_id", "campaign_name", "audience_group"], dropna=False)
    .agg(
        audience_rows=("customer_key", "size"),
        unique_customers=("customer_key", "nunique"),
        missing_send_dates=("sent_date", lambda dates: dates.isna().sum()),
    )
    .reset_index()
    .sort_values(["campaign_id", "audience_group"])
)

display(campaign_audience_check)

# COMMAND ----------

# MAGIC %md
# MAGIC #### Interpretation
# MAGIC
# MAGIC The March 2026 campaign had 2,422 customers in the treatment group and 1,054 in the holdout group. Within each group, the number of audience rows matched the number of unique customers. All treatment customers had a send date, while every holdout send date was blank. That pattern is consistent with the holdout group receiving no mailing.
# MAGIC
# MAGIC #### Business interpretation
# MAGIC
# MAGIC The holdout gives Marketing a group to compare with the customers who received the mailing. Use the same campaign launch date and the same 12-week post-launch window for both groups. Compare average spend per customer, including customers who spent R0, because the groups differ in size. Also compare their pre-campaign spending to see whether the groups were already different before the mailing.

# COMMAND ----------

# MAGIC %md
# MAGIC #### Compare campaign spending before and after launch
# MAGIC
# MAGIC Compare average net spending per customer for the treatment and holdout groups. Use the 12 weeks before 2 March 2026 as the baseline and the 12 weeks from launch as the follow-up. Include every customer in the campaign audience, including those with no purchases in either window.

# COMMAND ----------

audience = df_campaign.loc[
    df_campaign["campaign_id"].eq("WC-2026-03"),
    ["customer_key", "audience_group"],
]

dates = pd.to_datetime(df_core_sales["date_key"])
in_window = (dates >= "2025-12-08") & (dates < "2026-05-25")

sales = df_core_sales.loc[in_window, ["customer_key", "net_amount"]].copy()
pre_launch = dates.loc[in_window] < "2026-03-02"
sales["pre_spend"] = sales["net_amount"].where(pre_launch, 0)
sales["post_spend"] = sales["net_amount"].where(~pre_launch, 0)

spend_columns = ["pre_spend", "post_spend"]
customer_spend = sales.groupby("customer_key", as_index=False)[spend_columns].sum()
member_spend = audience.merge(customer_spend, on="customer_key", how="left")
member_spend[spend_columns] = member_spend[spend_columns].fillna(0).astype(float)
member_spend["spend_change"] = member_spend["post_spend"] - member_spend["pre_spend"]

campaign_summary = member_spend.groupby("audience_group", as_index=False).agg(
    customers=("customer_key", "size"),
    avg_pre_spend=("pre_spend", "mean"),
    avg_post_spend=("post_spend", "mean"),
    avg_change=("spend_change", "mean"),
)

display(campaign_summary.round(2))

# COMMAND ----------

# MAGIC %md
# MAGIC ### Interpretation
# MAGIC In the 12 weeks after launch, average spend was R9,961.80 per treatment customer and R8,396.68 per holdout customer. That is an 18.64% difference, including customers who spent R0. Average spend increased by R1,951.66 in the treatment group and R258.29 in the holdout group. The difference between those increases was R1,693.37 per treatment customer. Across 2,422 treatment customers, this gives an estimated R4.10 million in additional net sales if treatment spending would otherwise have followed the same trend as holdout spending.
# MAGIC
# MAGIC ### Business interpretation
# MAGIC The results justify a follow-up test. Before increasing the budget, Marketing should confirm how customers were assigned to the two groups and check how the original 180% figure was calculated. Finance should compare the margin on the estimated additional sales with the cost of running the campaign to assess whether scaling would be profitable.

# COMMAND ----------

# MAGIC %md
# MAGIC #### Holdout size for the next campaign
# MAGIC
# MAGIC Estimate how many customers must be held out to detect a 5% increase in average net spend over 12 weeks. Use the March holdout group's average spend and standard deviation, including customers who spent R0.
# MAGIC
# MAGIC The calculation assumes random assignment, equal treatment and holdout groups, 80% statistical power and a two-sided 5% significance level.

# COMMAND ----------

holdout_spend = member_spend.loc[
    member_spend["audience_group"].eq("holdout"), "post_spend"
]

avg_spend = holdout_spend.mean()
spend_sd = holdout_spend.std()
target_uplift = 0.05 * avg_spend

required_holdout = int(
    -(-(2 * ((1.96 + 0.8416) * spend_sd / target_uplift) ** 2) // 1)
)

display(pd.DataFrame([{
    "avg_holdout_spend": round(avg_spend, 2),
    "spend_sd": round(spend_sd, 2),
    "target_uplift": round(target_uplift, 2),
    "required_holdout": required_holdout,
    "total_customers_required": 2 * required_holdout,
}]))

# COMMAND ----------

# MAGIC %md
# MAGIC #### Interpretation
# MAGIC
# MAGIC Average 12-week spend in the March holdout was R8,396.68, with a standard deviation of R9,189.08. A 5% increase is equivalent to R419.83 per customer. With equal groups, 80% power and a two-sided 5% significance level, the estimated requirement is 7,521 customers per group, or 15,042 in total.
# MAGIC
# MAGIC #### Business interpretation
# MAGIC
# MAGIC The March holdout had 1,054 customers, well below the requirement for this design. If the 6,240 active Wellness Club members reported earlier represent the eligible audience for the next campaign, the test would also exceed the available audience.
# MAGIC
# MAGIC The March results support a follow-up test before committing to a larger rollout. If the eligible audience is too small, Marketing can either design the test to detect a larger uplift or use pre-campaign spending to improve precision and recalculate the sample size before launch.

# COMMAND ----------

# MAGIC %md
# MAGIC # Question 6 - Legacy report review
# MAGIC ### Review the 12 Legacy reports
# MAGIC Each report's owneris reviewed, metric defined and usage over the last 90 days established. Reports that duplicate another report and have low usage or use a definition that differs from the gold layer are identified.

# COMMAND ----------

display(df_legacy_reports.sort_values("report_id").reset_index(drop=True))

# COMMAND ----------

# MAGIC %md
# MAGIC #### Retirement candidates
# MAGIC
# MAGIC | Report | Why retire it early? | Before retiring it |
# MAGIC |---|---|---|
# MAGIC | R09 · Baby Range Performance | It had zero views in the last 90 days. | Confirm with the Baby team that no scheduled exports or downstream reports depend on it. |
# MAGIC | R10 · Front Shop Promo Tracker | It had four views in 90 days and overlaps with R05, which reports discounts by category and funder. | Confirm that R05 can reproduce the front-shop breakdown and that its monthly refresh meets Marketing's needs. R10 currently refreshes weekly. |
# MAGIC | R08 · Category Sales Monthly (v2) | It had 19 views in 90 days and overlaps with R01. Its definition also leaves dispensing fees unclear. | Move users to a single category sales report with a documented net-sales definition and clearly labelled calendar and fiscal periods. |
# MAGIC
# MAGIC #### Definition conflicts and gaps
# MAGIC
# MAGIC | Report | What needs to be reconciled? |
# MAGIC |---|---|
# MAGIC | R01 · Category Sales Monthly | It reports calendar-month sales before discounts. The gold figure under dispute uses a 4-4-5 fiscal period and measures net sales after discounts and including dispensing fees. |
# MAGIC | R03 · Loyalty Member Count | It describes counting customer records. The customer dimension can hold multiple tier versions per member. For the active-member count, use distinct customer keys with the active filter. |
# MAGIC | R07 · Wellness Club Campaign Uplift | It treats the post-campaign spending difference as uplift. Question 5 showed an 18.64% post-campaign gap and used pre-campaign spending to estimate the change attributable to the campaign under a common-trend assumption. |
# MAGIC | R08 · Category Sales Monthly (v2) | It mentions discounts but leaves the treatment of dispensing fees and the reporting calendar unclear. Confirm both before using it as a gold-layer substitute. |
# MAGIC | R04 · Dispensary Revenue | It uses Single Exit Price plus dispensing fees for script lines. Confirm whether that matches actual transaction-level net sales for the same script population, including the treatment of discounts and returns. |
# MAGIC | R12 · Member Spend by Tier | Its published figures use current tier. Confirm whether members should be grouped by current tier or by the tier they held during the fiscal year, and whether members with R0 spend are included. |
# MAGIC
# MAGIC #### Business interpretation
# MAGIC
# MAGIC Start with low-use reports where a replacement exists or the owner can confirm there is no remaining dependency. Keep R01 available during the reconciliation because it still had 412 views in 90 days. A traceable explanation of its March figures gives Merchandise a way to verify the replacement before switching reports.

# COMMAND ----------

# MAGIC %md
# MAGIC ### R01 Reconciliation - March 2026 Sales by category
# MAGIC Start with R01's published March figure for each category. Recreate calendar-March gross sales from the gold layer, then move to FY2027 P01 because it contains 1 March 2026. Finally, subtract discounts and add dispensing fees to reach fiscal-period net sales. Keep signed sales lines so returns stay in the calculation.

# COMMAND ----------

import pandas as pd
figures = df_legacy_figures
r01 = figures.loc[
    figures["report_id"].eq("R01")
    & figures["as_of"].eq("2026-03 (calendar month)")
    & figures["measure"].eq("Sales value"),
    ["dimension", "value"],
].rename(columns={"dimension": "category", "value": "r01_published"})

sales = df_core_sales
dates = pd.to_datetime(sales["date_key"])
march = (dates >= "2026-03-01") & (dates < "2026-04-01")
p01 = sales["fiscal_year"].eq(2027) & sales["fiscal_period"].eq(1)

march_gross = (
    sales.loc[march].groupby("category")["gross_amount"].sum().rename("march_gross")
)
fiscal = sales.loc[p01].groupby("category").agg(
    fiscal_gross=("gross_amount", "sum"),
    discounts=("discount_amount", "sum"),
    dispensing_fees=("dispensing_fee", "sum"),
    gold_fiscal_net=("net_amount", "sum"),
)

bridge = (
    r01.set_index("category")
    .join(march_gross)
    .join(fiscal)
    .astype(float)
)
bridge["published_to_march_gross"] = bridge["march_gross"] - bridge["r01_published"]
bridge["calendar_to_fiscal"] = bridge["fiscal_gross"] - bridge["march_gross"]
bridge["discount_effect"] = -bridge["discounts"]
bridge["dispensing_fee_effect"] = bridge["dispensing_fees"]
bridge["residual"] = bridge["gold_fiscal_net"] - (
    bridge["fiscal_gross"] - bridge["discounts"] + bridge["dispensing_fees"]
)

display(bridge[[
    "r01_published", "published_to_march_gross", "calendar_to_fiscal",
    "discount_effect", "dispensing_fee_effect", "gold_fiscal_net", "residual",
]].sort_index().round(2).reset_index())

# COMMAND ----------

# MAGIC %md
# MAGIC ###Interpretation
# MAGIC R01 reported R521,060.92 more than gold-layer March gross sales across the six categories, even when both were compared using the same calendar month and a before-discount measure.
# MAGIC
# MAGIC Switching from calendar March to FY2027 P01 reduced gross sales in all six categories. Discounts then reduced fiscal sales in five categories. Dispensary was the exception. It had no discount adjustment, and R700,506.08 in dispensing fees lifted fiscal net sales above its published R01 figure.
# MAGIC
# MAGIC Beauty shows how the adjustments work. R01 reported R4,602,737.88. Gold-layer March gross sales were R160,006.16 lower. Switching to FY2027 P01 reduced the figure by a further R518,966.21, and discounts reduced it by R462,137.40, giving fiscal net sales of R3,461,628.11.
# MAGIC
# MAGIC ### Business interpretation
# MAGIC R01 and the gold fiscal report use different date ranges and sales measures. Gold-layer fiscal net sales should be used for fiscal performance reporting because the calculation reconciles to the transaction data in every category.
# MAGIC
# MAGIC The zero residual confirms the gold-layer net sales calculation. The R521,060.92 difference within calendar March still needs an explanation. The next check is whether R01's published figures match March gross sales when returns are excluded, despite its definition saying returns are included.

# COMMAND ----------

# MAGIC %md
# MAGIC #### R01 Returns check
# MAGIC
# MAGIC The comparison tests whether R01's published March figures match
# MAGIC gross sales after excluding return lines. Return lines are identified
# MAGIC by negative quantities.

# COMMAND ----------

march_lines = sales.loc[march, ["category", "quantity", "gross_amount"]].copy()
march_lines["gross_excluding_returns"] = march_lines["gross_amount"].mask(
    march_lines["quantity"].lt(0), 0
)

returns_check = (
    bridge[["r01_published", "march_gross"]]
    .rename(columns={"march_gross": "gross_including_returns"})
    .join(march_lines.groupby("category")["gross_excluding_returns"].sum())
    .astype(float)
)

returns_check["gap_after_excluding_returns"] = (
    returns_check["r01_published"] - returns_check["gross_excluding_returns"]
)

display(returns_check.sort_index().round(2).reset_index())

# COMMAND ----------

# MAGIC %md
# MAGIC #### Interpretation
# MAGIC
# MAGIC Excluding returns reduced the March gap from R521,060.92 to R260,530.46. In every category, the remaining gap exactly matched the value of the returns that had been removed. Adding those returns as positive amounts reproduces R01's published figures to the cent across all six categories.
# MAGIC
# MAGIC Beauty illustrates the pattern. March gross sales were R4,442,731.72 with returns deducted and R4,522,734.80 with returns excluded. Adding the R80,003.08 in returns as a positive amount gives R4,602,737.88, exactly what R01 published.
# MAGIC
# MAGIC #### Business interpretation
# MAGIC
# MAGIC R01's March figures behave like a measure of total till activity, where both sales and returns add to the total. In the gold layer, returns reduce sales. This difference in treatment explains the full R521,060.92 calendar-March gap. The remaining adjustments in the reconciliation come from the fiscal date range, discounts and dispensing fees.
# MAGIC
# MAGIC The gold-layer figure should be used for fiscal net sales reporting. Merchandise should confirm the return-sign logic in SAP BW and clarify R01's definition if the report is retained as a measure of till activity.

# COMMAND ----------

# MAGIC %md
# MAGIC ## Final recommendations
# MAGIC
# MAGIC 1. **Use gold-layer net sales for monthly retail reporting.** 
# MAGIC
# MAGIC The gold layer reconciles to transaction-level sales and applies a consistent fiscal calendar. Finance and Analytics Engineering should certify the definition, Marketing should reconcile its R18.06 million gap, and Merchandise should confirm how R01 treats returns before migrating users to the certified report.
# MAGIC
# MAGIC 2. **Prioritise stock availability where unit growth is strongest.**
# MAGIC
# MAGIC Higher unit sales contributed R5.47 million, or 55.7% of total net sales growth. Retail Operations should identify which products and stores drove that volume increase and use the findings to guide replenishment decisions.
# MAGIC
# MAGIC 3. **Run a follow-up campaign test before increasing the budget.**
# MAGIC
# MAGIC The estimated R4.10 million in additional net sales depends on the assumption that the treatment group would otherwise have
# MAGIC followed the holdout's spending trend. A test designed to detect a 5% uplift would require 7,521 customers per group under the equal-group design. Marketing should confirm the eligible audience and recalculate the sample size if the design changes.
