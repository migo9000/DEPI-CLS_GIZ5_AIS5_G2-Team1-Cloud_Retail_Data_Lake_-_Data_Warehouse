CREATE STATISTICS st_fact_sales_order_date_key ON dw.fact_sales ([order_date_key]);
GO
CREATE STATISTICS st_fact_sales_customer_sk ON dw.fact_sales ([customer_sk]);
GO
CREATE STATISTICS st_fact_sales_product_sk ON dw.fact_sales ([product_sk]);
GO
CREATE STATISTICS st_fact_sales_store_sk ON dw.fact_sales ([store_sk]);
GO
CREATE STATISTICS st_dim_date_year ON dw.dim_date ([year]);
GO
CREATE STATISTICS st_dim_date_month ON dw.dim_date ([month]);
GO
CREATE STATISTICS st_dim_date_full_date ON dw.dim_date ([full_date]);
GO
CREATE STATISTICS st_dim_customer_customer_type ON dw.dim_customer ([customer_type]);
GO
CREATE STATISTICS st_dim_customer_inferred_state_code ON dw.dim_customer ([inferred_state_code]);
GO
CREATE STATISTICS st_dim_customer_age_band ON dw.dim_customer ([age_band]);
GO
CREATE STATISTICS st_dim_product_category ON dw.dim_product ([category]);
GO
CREATE STATISTICS st_dim_store_state_code ON dw.dim_store ([state_code]);
GO
