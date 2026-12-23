CREATE DATABASE amazon_india_sales;
USE amazon_india_sales;

DESCRIBE amazon_sales_cleaned_data;

SELECT
    COUNT(*) AS Total_Records,
    SUM(Amount IS NULL OR TRIM(Amount) = '') AS Missing_Amount,
    SUM(TRIM(Amount) = '0') AS Zero_Amount
FROM amazon_sales_cleaned_data;

SELECT
    Amount,
    COUNT(*) AS Record_Count
FROM amazon_sales_cleaned_data
WHERE TRIM(Amount) LIKE '%0%'
GROUP BY Amount
ORDER BY Record_Count DESC
LIMIT 20;

SELECT
    COUNT(*) AS Zero_Amount_Records
FROM amazon_sales_cleaned_data
WHERE TRIM(Amount) <> ''
AND CAST(TRIM(Amount) AS DECIMAL(12,2)) = 0;

SELECT
    SUM(
        CASE
            WHEN TRIM(Amount) = '' OR Amount IS NULL THEN 1
            ELSE 0
        END
    ) AS Missing_Amount,

    SUM(
        CASE
            WHEN TRIM(Amount) REGEXP '^-?[0-9]+(\\.[0-9]+)?$'
             AND CAST(TRIM(Amount) AS DECIMAL(12,2)) > 0
            THEN 1 ELSE 0
        END
    ) AS Positive_Amount,

    SUM(
        CASE
            WHEN TRIM(Amount) REGEXP '^-?[0-9]+(\\.[0-9]+)?$'
             AND CAST(TRIM(Amount) AS DECIMAL(12,2)) < 0
            THEN 1 ELSE 0
        END
    ) AS Negative_Amount,

    SUM(
        CASE
            WHEN TRIM(Amount) <> ''
             AND Amount IS NOT NULL
             AND TRIM(Amount) NOT REGEXP '^-?[0-9]+(\\.[0-9]+)?$'
            THEN 1 ELSE 0
        END
    ) AS Invalid_Amount
FROM amazon_sales_cleaned_data;

SELECT
    COUNT(*) AS Total_Records,
    SUM(
        CASE
            WHEN `Order ID` IS NULL
              OR TRIM(`Order ID`) = ''
            THEN 1 ELSE 0
        END
    ) AS Missing_Order_ID
FROM amazon_sales_cleaned_data;

SELECT
    COUNT(*) AS Repeated_Order_IDs
FROM (
    SELECT `Order ID`
    FROM amazon_sales_cleaned_data
    GROUP BY `Order ID`
    HAVING COUNT(*) > 1
) AS duplicate_orders;

SELECT
    `Order ID`,
    COUNT(*) AS Record_Count
FROM amazon_sales_cleaned_data
GROUP BY `Order ID`
HAVING COUNT(*) > 1
ORDER BY Record_Count DESC
LIMIT 10;

SELECT *
FROM amazon_sales_cleaned_data
WHERE `Order ID` = '403-4984515-8861958';

SHOW COLUMNS FROM amazon_sales_cleaned_data;

SELECT COUNT(*) AS Duplicate_Row_Groups
FROM (
    SELECT
        `Order ID`, `Date`, `Status`, `Fulfilment`,
        `Sales Channel`, `ship-service-level`, `Style`,
        `SKU`, `Category`, `Size`, `ASIN`,
        `Courier Status`, `Qty`, `currency`, `Amount`,
        `ship-city`, `ship-state`, `ship-postal-code`,
        `ship-country`, `promotion-ids`, `B2B`,
        `fulfilled-by`, `Unnamed: 22`,
        `City_Standardized`, `State_Standardized`,
        `City_Final`, `State_Final`, `City_Clean_Final`,
        `PostalCode_Check`, `Amount_Check`, `Date_Check`,
        `State_Clean_Final`
    FROM amazon_sales_cleaned_data
    GROUP BY
        `Order ID`, `Date`, `Status`, `Fulfilment`,
        `Sales Channel`, `ship-service-level`, `Style`,
        `SKU`, `Category`, `Size`, `ASIN`,
        `Courier Status`, `Qty`, `currency`, `Amount`,
        `ship-city`, `ship-state`, `ship-postal-code`,
        `ship-country`, `promotion-ids`, `B2B`,
        `fulfilled-by`, `Unnamed: 22`,
        `City_Standardized`, `State_Standardized`,
        `City_Final`, `State_Final`, `City_Clean_Final`,
        `PostalCode_Check`, `Amount_Check`, `Date_Check`,
        `State_Clean_Final`
    HAVING COUNT(*) > 1
) AS duplicates;

SELECT
    COUNT(*) AS Total_Records,
    SUM(Qty IS NULL) AS Missing_Qty,
    SUM(Qty = 0) AS Zero_Qty,
    SUM(Qty < 0) AS Negative_Qty,
    SUM(Qty > 0) AS Positive_Qty
FROM amazon_sales_cleaned_data;

SELECT
    COUNT(*) AS Total_Records,
    SUM(`Date` IS NULL OR TRIM(`Date`) = '') AS Missing_Date,
    SUM(
        STR_TO_DATE(`Date`, '%d-%b-%Y') IS NULL
        AND TRIM(`Date`) <> ''
    ) AS Invalid_Date
FROM amazon_sales_cleaned_data;

SELECT
    Status,
    COUNT(*) AS Record_Count
FROM amazon_sales_cleaned_data
GROUP BY Status
ORDER BY Record_Count DESC;

SELECT
    Fulfilment,
    COUNT(*) AS Total_Records,
    SUM(CAST(Amount AS DECIMAL(12,2))) AS Total_Sales
FROM amazon_sales_cleaned_data
WHERE Amount IS NOT NULL
  AND TRIM(Amount) <> ''
  AND TRIM(Amount) REGEXP '^-?[0-9]+(\\.[0-9]+)?$'
GROUP BY Fulfilment
ORDER BY Total_Records DESC;

SELECT
    `Sales Channel`,
    COUNT(*) AS Total_Records,
    SUM(
        CASE
            WHEN Amount IS NOT NULL
            AND TRIM(Amount) <> ''
            AND TRIM(Amount) REGEXP '^-?[0-9]+(\\.[0-9]+)?$'
            THEN CAST(Amount AS DECIMAL(12,2))
            ELSE 0
        END
    ) AS Total_Sales
FROM amazon_sales_cleaned_data
GROUP BY `Sales Channel`
ORDER BY Total_Records DESC;

SELECT
    Category,
    COUNT(*) AS Total_Records,
    SUM(
        CASE
            WHEN Amount IS NOT NULL
            AND TRIM(Amount) <> ''
            AND TRIM(Amount) REGEXP '^-?[0-9]+(\\.[0-9]+)?$'
            THEN CAST(Amount AS DECIMAL(12,2))
            ELSE 0
        END
    ) AS Total_Sales
FROM amazon_sales_cleaned_data
GROUP BY Category
ORDER BY Total_Sales DESC;

SELECT
    `State_Clean_Final` AS State,
    COUNT(*) AS Total_Records,
    SUM(
        CASE
            WHEN Amount IS NOT NULL
            AND TRIM(Amount) <> ''
            AND TRIM(Amount) REGEXP '^-?[0-9]+(\\.[0-9]+)?$'
            THEN CAST(Amount AS DECIMAL(12,2))
            ELSE 0
        END
    ) AS Total_Sales
FROM amazon_sales_cleaned_data
GROUP BY `State_Clean_Final`
ORDER BY Total_Sales DESC
LIMIT 10;

SELECT
    DATE_FORMAT(
        STR_TO_DATE(`Date`, '%d-%b-%Y'),
        '%Y-%m'
    ) AS Sales_Month,
    COUNT(*) AS Total_Records,
    SUM(
        CASE
            WHEN Amount IS NOT NULL
            AND TRIM(Amount) <> ''
            AND TRIM(Amount) REGEXP '^-?[0-9]+(\\.[0-9]+)?$'
            THEN CAST(Amount AS DECIMAL(12,2))
            ELSE 0
        END
    ) AS Total_Sales
FROM amazon_sales_cleaned_data
GROUP BY Sales_Month
ORDER BY Sales_Month;

SELECT
    Status,
    COUNT(*) AS Total_Records,
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*) FROM amazon_sales_cleaned_data),
        2
    ) AS Record_Percentage
FROM amazon_sales_cleaned_data
GROUP BY Status
ORDER BY Total_Records DESC;

SELECT
    B2B,
    COUNT(*) AS Total_Records,
    SUM(
        CASE
            WHEN Amount IS NOT NULL
            AND TRIM(Amount) <> ''
            AND TRIM(Amount) REGEXP '^-?[0-9]+(\\.[0-9]+)?$'
            THEN CAST(Amount AS DECIMAL(12,2))
            ELSE 0
        END
    ) AS Total_Sales
FROM amazon_sales_cleaned_data
GROUP BY B2B;

SELECT
    City_Clean_Final AS City,
    COUNT(*) AS Total_Records,
    SUM(
        CASE
            WHEN Amount IS NOT NULL
            AND TRIM(Amount) <> ''
            AND TRIM(Amount) REGEXP '^-?[0-9]+(\\.[0-9]+)?$'
            THEN CAST(Amount AS DECIMAL(12,2))
            ELSE 0
        END
    ) AS Total_Sales
FROM amazon_sales_cleaned_data
WHERE City_Clean_Final IS NOT NULL
AND TRIM(City_Clean_Final) <> ''
GROUP BY City_Clean_Final
ORDER BY Total_Sales DESC
LIMIT 10;

SELECT
    COUNT(*) AS Total_Records,
    COUNT(DISTINCT `Order ID`) AS Unique_Order_IDs,
    SUM(
        CASE
            WHEN Amount IS NOT NULL
            AND TRIM(Amount) <> ''
            AND TRIM(Amount) REGEXP '^-?[0-9]+(\\.[0-9]+)?$'
            THEN CAST(Amount AS DECIMAL(12,2))
            ELSE 0
        END
    ) AS Total_Sales
FROM amazon_sales_cleaned_data;