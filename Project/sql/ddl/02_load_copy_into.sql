COPY INTO dw.dim_date
FROM 'https://adlscyberliferetail.dfs.core.windows.net/cyberlifedata/curated/dim_date/*.parquet'
WITH (
    FILE_TYPE = 'PARQUET',
    CREDENTIAL = (IDENTITY = 'Storage Account Key', SECRET = '<REDACTED>'),
    MAXERRORS = 0
)
GO

COPY INTO dw.dim_customer
FROM 'https://adlscyberliferetail.dfs.core.windows.net/cyberlifedata/curated/dim_customer/*.parquet'
WITH (
    FILE_TYPE = 'PARQUET',
    CREDENTIAL = (IDENTITY = 'Storage Account Key', SECRET = '<REDACTED>'),
    MAXERRORS = 0
)
GO

COPY INTO dw.dim_product
FROM 'https://adlscyberliferetail.dfs.core.windows.net/cyberlifedata/curated/dim_product/*.parquet'
WITH (
    FILE_TYPE = 'PARQUET',
    CREDENTIAL = (IDENTITY = 'Storage Account Key', SECRET = '<REDACTED>'),
    MAXERRORS = 0
)
GO

COPY INTO dw.dim_store
FROM 'https://adlscyberliferetail.dfs.core.windows.net/cyberlifedata/curated/dim_store/*.parquet'
WITH (
    FILE_TYPE = 'PARQUET',
    CREDENTIAL = (IDENTITY = 'Storage Account Key', SECRET = '<REDACTED>'),
    MAXERRORS = 0
)
GO

COPY INTO dw.fact_sales
FROM 'https://adlscyberliferetail.dfs.core.windows.net/cyberlifedata/curated/fact_sales/*/*.parquet'
WITH (
    FILE_TYPE = 'PARQUET',
    CREDENTIAL = (IDENTITY = 'Storage Account Key', SECRET = '<REDACTED>'),
    MAXERRORS = 0
)
GO
