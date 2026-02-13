/****************************************************************************************
 Project Name   : Sales Performance Analysis
 Author         : Ahmed Mahmoud
 Date           : 2026-01-18
 Database       : Business_DB
 Description    :
    This script contains core business KPIs used for:
    - Sales analysis
    - Profitability analysis
    - Customer analysis
    - Delivery performance evaluation
    - Category and geography performance

 Notes:
    - Data cleaned using Python before SQL ingestion
    - Monetary values are cast to FLOAT for accurate calculations
****************************************************************************************/


/*============================================================
  1. SALES KPIs
============================================================*/

-- Total Sales Per Year
SELECT
    YEAR(Order_date) AS [Year],
    ROUND(SUM(CAST(Sales AS FLOAT)), 2) AS [Revenue]
FROM
    Business_Fact
GROUP BY
    YEAR(Order_date)
ORDER BY
    [Year];


-- Average Order Value (Overall)
SELECT
    ROUND(
        SUM(CAST(Sales AS FLOAT)) /
        COUNT(DISTINCT Order_id),
    2) AS [Average Order Value]
FROM
    Business_Fact;


/*============================================================
  2. PROFIT & MARGIN ANALYSIS
============================================================*/

-- Total Profit Per Year
SELECT
    YEAR(Order_date) AS [Year],
    ROUND(SUM(CAST(Profit AS FLOAT)), 2) AS [Total Profit]
FROM
    Business_Fact
GROUP BY
    YEAR(Order_date)
ORDER BY
    [Year];


-- Profit Margin Per Year
SELECT
    YEAR(Order_date) AS [Year],
    ROUND(
        (SUM(CAST(Profit AS FLOAT)) /
         SUM(CAST(Sales  AS FLOAT))) * 100,
    2) AS [Profit Margin %]
FROM
    Business_Fact
GROUP BY
    YEAR(Order_date)
ORDER BY
    [Year];


/*============================================================
  3. CUSTOMER ANALYSIS
============================================================*/

-- Total Customers Per Year
SELECT
    YEAR(Order_date) AS [Year],
    COUNT(DISTINCT Customer_id) AS [Customer Count]
FROM
    Business_Fact
GROUP BY
    YEAR(Order_date)
ORDER BY
    [Year];


/*============================================================
  4. CATEGORY PERFORMANCE
============================================================*/

-- Top Categories By Sales for Each Year
SELECT
    YEAR(Order_date) AS [Year],
    Category,
    ROUND(SUM(CAST(Sales AS FLOAT)), 2) AS [Total Revenue]
FROM
    Business_Fact
GROUP BY
    YEAR(Order_date),
    Category
ORDER BY
    [Year],
    [Total Revenue] DESC;


/*============================================================
  5. DELIVERY PERFORMANCE
============================================================*/

-- Delivery Performance (On-Time vs Delayed) Per Year
WITH Delivery_Performance_CTE AS (
    SELECT
        Order_id,
        Customer_id,
        Location,
        Order_date,
        YEAR(Order_date) AS Order_Year,
        Delivery_time_days,
        CASE
            WHEN Delivery_time_days <= 3 THEN 'On-Time'
            ELSE 'Delayed'
        END AS DeliveryPerformance
    FROM
        Business_Fact
)
SELECT
    Order_Year,
    COUNT(DeliveryPerformance) AS [Total Orders],
    COUNT(CASE WHEN DeliveryPerformance = 'On-Time' THEN 1 END) AS [On-Time Orders],
    COUNT(CASE WHEN DeliveryPerformance = 'Delayed' THEN 1 END) AS [Delayed Orders],
    ROUND(
        (COUNT(CASE WHEN DeliveryPerformance = 'On-Time' THEN 1 END) * 1.0 /
         COUNT(DeliveryPerformance)) * 100,
    2) AS [On-Time Delivery %]
FROM
    Delivery_Performance_CTE
GROUP BY
    Order_Year
ORDER BY
    Order_Year;


/*============================================================
  6. GEOGRAPHICAL PERFORMANCE
============================================================*/

-- Top 5 States by Total Sales
SELECT TOP 5
    State,
    ROUND(SUM(CAST(Sales AS FLOAT)), 2) AS [Total Revenue]
FROM
    Business_Fact
GROUP BY
    State
ORDER BY
    [Total Revenue] DESC;

/*============================================================
  7. VIEWS FOR DATA MODELING
============================================================*/ 

-- Date View 

Create VIEW vw_Dim_Date AS
SELECT DISTINCT
    CAST(Order_date AS DATE)      AS DateKey,
    YEAR(Order_date)              AS [Year],
    MONTH(Order_date)             AS [Month],
    Order_month_name              AS [Month Name],
    DATEPART(QUARTER, Order_date) AS [Quarter]
FROM Business_Fact

UNION

SELECT DISTINCT
    CAST(Ship_date AS DATE)       AS DateKey,
    YEAR(Ship_date),
    MONTH(Ship_date),
    DATENAME(MONTH, Ship_date),
    DATEPART(QUARTER, Ship_date)
FROM Business_Fact;

select * From vw_Dim_Date

-- Cutsomer View 

Create View vw_Dim_Customer 

AS 

Select distinct
	Customer_id , 
	customer_name ,
	Segment 
From 
	Business_Fact 


-- Product View 

Create View Dim_Product AS 

Select Distinct
	product_id, 
	product_name , 
	category ,
    [sub-category] AS Sub_Category
From 
	Business_Fact 


-- Dim_Geography View 

Create view vw_Dim_Geography AS 

Select distinct
	region , 
	location , 
	state 
	
From 
	Business_Fact ;


-- Fact Table View 
CREATE VIEW vw_Fact_Sales AS
SELECT
    Order_id,
    CAST(Order_date AS DATE) AS Order_Date_Key,
    CAST(Ship_date  AS DATE) AS Ship_Date_Key,
    Customer_id,
    Product_id,
    State,
    Quantity,
    Sales,
    Profit,
    Discount,
    Delivery_time_days
FROM Business_Fact;


