CREATE SCHEMA dw;
GO

CREATE TABLE dw.dim_date
(
    [date_key] INT NOT NULL,
    [full_date] DATE NULL,
    [year] INT NULL,
    [quarter] INT NULL,
    [month] INT NULL,
    [month_name] NVARCHAR(20) NULL,
    [month_short] NVARCHAR(20) NULL,
    [year_month] NVARCHAR(20) NULL,
    [day_of_month] INT NULL,
    [day_of_year] INT NULL,
    [day_of_week] INT NULL,
    [day_name] NVARCHAR(20) NULL,
    [iso_week] INT NULL,
    [iso_year] INT NULL,
    [is_weekend] BIT NULL,
    [is_month_start] BIT NULL,
    [is_month_end] BIT NULL,
    [is_us_federal_holiday] BIT NULL,
    [holiday_name] NVARCHAR(50) NULL,
    [fiscal_year] INT NULL,
    [fiscal_quarter] INT NULL,
    [is_business_day] BIT NULL,
    CONSTRAINT pk_dim_date PRIMARY KEY NONCLUSTERED ([date_key]) NOT ENFORCED
)
WITH (DISTRIBUTION = REPLICATE, CLUSTERED INDEX ([date_key]))
GO

CREATE TABLE dw.dim_customer
(
    [customer_sk] BIGINT NOT NULL,
    [customer_source_key] BIGINT NULL,
    [customer_id] NVARCHAR(20) NOT NULL,
    [first_name] NVARCHAR(20) NULL,
    [last_name] NVARCHAR(20) NULL,
    [full_name] NVARCHAR(50) NULL,
    [email] NVARCHAR(100) NULL,
    [email_status] NVARCHAR(20) NULL,
    [phone] NVARCHAR(20) NULL,
    [birth_date] DATE NULL,
    [birth_year] INT NULL,
    [birth_date_quality] NVARCHAR(50) NULL,
    [age_band] NVARCHAR(20) NULL,
    [address_id] NVARCHAR(50) NULL,
    [address_line_1] NVARCHAR(50) NULL,
    [address_line_2] NVARCHAR(20) NULL,
    [postal_code] NVARCHAR(20) NULL,
    [latitude] FLOAT NULL,
    [longitude] FLOAT NULL,
    [inferred_city] NVARCHAR(50) NULL,
    [inferred_state] NVARCHAR(20) NULL,
    [inferred_state_code] NVARCHAR(20) NULL,
    [inferred_country] NVARCHAR(20) NULL,
    [geo_in_us] BIT NULL,
    [customer_type] NVARCHAR(20) NULL,
    [created_date] DATE NULL,
    [valid_from] DATE NULL,
    [valid_to] DATE NULL,
    [is_current] BIT NULL,
    [row_hash] NVARCHAR(100) NULL,
    CONSTRAINT pk_dim_customer PRIMARY KEY NONCLUSTERED ([customer_sk]) NOT ENFORCED
)
WITH (DISTRIBUTION = REPLICATE, CLUSTERED INDEX ([customer_sk]))
GO

CREATE TABLE dw.dim_product
(
    [product_sk] BIGINT NOT NULL,
    [product_source_key] BIGINT NULL,
    [product_sku] NVARCHAR(20) NOT NULL,
    [product_name] NVARCHAR(50) NULL,
    [sku_prefix] NVARCHAR(20) NULL,
    [category] NVARCHAR(50) NULL,
    [product_description] NVARCHAR(100) NULL,
    [list_price] DECIMAL(18,2) NULL,
    [launch_date] DATE NULL,
    [is_active] BIT NULL,
    [valid_from] DATE NULL,
    [valid_to] DATE NULL,
    [is_current] BIT NULL,
    [row_hash] NVARCHAR(100) NULL,
    CONSTRAINT pk_dim_product PRIMARY KEY NONCLUSTERED ([product_sk]) NOT ENFORCED
)
WITH (DISTRIBUTION = REPLICATE, CLUSTERED INDEX ([product_sk]))
GO

CREATE TABLE dw.dim_store
(
    [store_sk] BIGINT NOT NULL,
    [store_source_key] BIGINT NULL,
    [store_id] NVARCHAR(20) NOT NULL,
    [store_name] NVARCHAR(20) NULL,
    [state_code] NVARCHAR(20) NULL,
    [latitude] FLOAT NULL,
    [longitude] FLOAT NULL,
    [store_type] NVARCHAR(50) NULL,
    [open_date] DATE NULL,
    CONSTRAINT pk_dim_store PRIMARY KEY NONCLUSTERED ([store_sk]) NOT ENFORCED
)
WITH (DISTRIBUTION = REPLICATE, CLUSTERED INDEX ([store_sk]))
GO

CREATE TABLE dw.fact_sales
(
    [sales_sk] BIGINT NOT NULL,
    [sales_key] BIGINT NOT NULL,
    [order_id] NVARCHAR(20) NOT NULL,
    [order_line_number] INT NULL,
    [order_date_key] INT NOT NULL,
    [customer_sk] BIGINT NOT NULL,
    [product_sk] BIGINT NOT NULL,
    [store_sk] BIGINT NOT NULL,
    [quantity] INT NOT NULL,
    [unit_price] DECIMAL(18,2) NOT NULL,
    [discount_pct] DECIMAL(5,4) NOT NULL,
    [gross_amount] DECIMAL(18,2) NOT NULL,
    [sales_amount] DECIMAL(18,2) NOT NULL,
    [currency] NVARCHAR(20) NULL,
    [sales_channel] NVARCHAR(50) NULL,
    [payment_method] NVARCHAR(20) NULL,
    [ship_state] NVARCHAR(20) NULL,
    [is_duplicate_order_line] BIT NULL,
    CONSTRAINT pk_fact_sales PRIMARY KEY NONCLUSTERED ([sales_sk]) NOT ENFORCED
)
WITH (DISTRIBUTION = HASH(sales_sk), CLUSTERED INDEX ([order_date_key], [sales_sk]))
GO

CREATE TABLE dw.model_relationships (child_table NVARCHAR(128) NOT NULL, child_column NVARCHAR(128) NOT NULL, parent_table NVARCHAR(128) NOT NULL, parent_column NVARCHAR(128) NOT NULL) WITH (DISTRIBUTION = REPLICATE, HEAP)
GO

CREATE TABLE dw.load_audit (load_run_id NVARCHAR(32) NOT NULL, table_name NVARCHAR(128) NOT NULL, rows_loaded BIGINT NOT NULL, curated_run_id NVARCHAR(32) NOT NULL, loaded_utc DATETIME2 NOT NULL) WITH (DISTRIBUTION = ROUND_ROBIN, HEAP)
GO
