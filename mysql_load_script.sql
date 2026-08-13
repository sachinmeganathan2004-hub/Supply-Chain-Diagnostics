USE supply_chain_db;

-- 1. Temporarily disable foreign key checks
SET FOREIGN_KEY_CHECKS = 0;

-- 2. Completely wipe existing data (This resets the tables)
TRUNCATE TABLE dim_customer;
TRUNCATE TABLE dim_product;
TRUNCATE TABLE dim_date;
TRUNCATE TABLE fact_fulfillment;

-- 3. Execute LOAD DATA INFILE sequentially with Windows line endings

-- Load Customer Dimension
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/dim_customer.csv'
INTO TABLE dim_customer
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

-- Load Product Dimension
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/dim_product.csv'
INTO TABLE dim_product
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

-- Load Date Dimension
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/dim_date.csv'
INTO TABLE dim_date
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

-- Load Fulfillment Fact
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/fact_fulfillment.csv'
INTO TABLE fact_fulfillment
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

-- 4. Re-enable foreign key checks AT THE VERY END
SET FOREIGN_KEY_CHECKS = 1;
SHOW WARNINGS;


SELECT
    `Order Region`,
    COUNT(`Order Item Id`) AS Total_Items,
    SUM(`Late_delivery_risk`) AS System_Risk_Flags,
    SUM(CASE WHEN `Days for shipping (real)` > `Days for shipment (scheduled)` THEN 1 ELSE 0 END) AS Actual_Late_Shipments,
    ROUND((SUM(CASE WHEN `Days for shipping (real)` > `Days for shipment (scheduled)` THEN 1 ELSE 0 END) / COUNT(`Order Item Id`)) * 100, 2) AS Late_Shipment_Pct
FROM fact_fulfillment
GROUP BY `Order Region`
ORDER BY Late_Shipment_Pct DESC;
WITH ShippingProfitability AS (
    SELECT 
        `Shipping Mode`,
        COUNT(DISTINCT `Order Id`) AS Total_Orders,
        SUM(`Sales`) AS Total_Sales,
        SUM(`Order Profit Per Order`) AS Total_Profit
    FROM fact_fulfillment
    GROUP BY `Shipping Mode`
)
SELECT 
    `Shipping Mode`,
    Total_Orders,
    Total_Sales,
    Total_Profit,
    ROUND((Total_Profit / Total_Sales) * 100, 2) AS Profit_Margin_Pct,
    RANK() OVER (ORDER BY Total_Profit DESC) AS Profit_Rank
FROM ShippingProfitability
ORDER BY Profit_Rank;
WITH CountryDelivery AS (
    SELECT 
        `Order Country`,
        `Delivery Status`,
        COUNT(`Order Item Id`) AS Item_Volume,
        SUM(`Sales`) AS Total_Revenue
    FROM fact_fulfillment
    GROUP BY `Order Country`, `Delivery Status`
)
SELECT 
    `Order Country`,
    `Delivery Status`,
    Item_Volume,
    Total_Revenue,
    ROUND((Total_Revenue / SUM(Total_Revenue) OVER (PARTITION BY `Order Country`)) * 100, 2) AS Revenue_Pct_By_Country
FROM CountryDelivery
HAVING Item_Volume > 50 -- Filters out low-volume statistical noise
ORDER BY `Order Country` ASC, Total_Revenue DESC;
DESCRIBE dim_customer;
DESCRIBE dim_product;
DESCRIBE dim_date;
DESCRIBE fact_fulfillment;
SELECT 
    c.`Customer Segment`,
    COUNT(DISTINCT f.`Order Id`) AS Total_Orders,
    SUM(f.`Order Profit Per Order`) AS Total_Profit,
    SUM(CASE WHEN f.`Days for shipping (real)` > f.`Days for shipment (scheduled)` THEN 1 ELSE 0 END) AS Late_Orders,
    ROUND((SUM(CASE WHEN f.`Days for shipping (real)` > f.`Days for shipment (scheduled)` THEN 1 ELSE 0 END) / COUNT(f.`Order Item Id`)) * 100, 2) AS Late_Delivery_Pct
FROM fact_fulfillment f
JOIN dim_customer c ON f.`Customer Id` = c.`Customer Id`
GROUP BY c.`Customer Segment`
ORDER BY Total_Profit DESC;
WITH DepartmentMetrics AS (
    SELECT 
        p.`Department Name`,
        p.`Category Name`,
        COUNT(f.`Order Item Id`) AS Total_Items_Sold,
        SUM(f.`Sales`) AS Total_Revenue,
        SUM(f.`Order Profit Per Order`) AS Total_Profit
    FROM fact_fulfillment f
    JOIN dim_product p ON f.`Product Card Id` = p.`Product Card Id`
    GROUP BY p.`Department Name`, p.`Category Name`
)
SELECT 
    `Department Name`,
    `Category Name`,
    Total_Items_Sold,
    Total_Revenue,
    Total_Profit,
    ROUND((Total_Profit / Total_Revenue) * 100, 2) AS Profit_Margin_Pct,
    RANK() OVER (PARTITION BY `Department Name` ORDER BY Total_Profit DESC) AS Rank_Within_Dept
FROM DepartmentMetrics
WHERE Total_Items_Sold > 100 -- Filters out low-volume statistical noise
ORDER BY `Department Name` ASC, Rank_Within_Dept ASC;
WITH MonthlyPerformance AS (
    SELECT 
        d.`Year`,
        d.`Month`,
        SUM(f.`Sales`) AS Monthly_Revenue,
        SUM(CASE WHEN f.`Delivery Status` = 'Late delivery' THEN 1 ELSE 0 END) AS Late_Deliveries,
        COUNT(f.`Order Item Id`) AS Total_Deliveries
    FROM fact_fulfillment f
    JOIN dim_date d ON f.`order date (DateOrders)` = d.`Date`
    GROUP BY d.`Year`, d.`Month`
)
SELECT 
    `Year`,
    `Month`,
    Monthly_Revenue,
    ROUND(Monthly_Revenue - LAG(Monthly_Revenue, 1) OVER (ORDER BY `Year`, `Month`), 2) AS Revenue_MoM_Change,
    ROUND((Late_Deliveries / Total_Deliveries) * 100, 2) AS Late_Delivery_Rate_Pct
FROM MonthlyPerformance
ORDER BY `Year` ASC, `Month` ASC;