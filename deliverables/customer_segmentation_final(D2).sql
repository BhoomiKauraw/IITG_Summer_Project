-- Setup (run these 3 lines first)

DROP DATABASE IF EXISTS brand_analytics;
CREATE DATABASE brand_analytics;
USE brand_analytics;

-- After running above 3 lines:
-- 1. In left panel, expand brand_analytics > Tables
-- 2. Right click Tables > Table Data Import Wizard
-- 3. Select customer_retention_engineered.csv
-- 4. Change table name to: customer_data
-- 5. Click Next > Next > Finish
-- 6. Then run the queries one by one to see the results  

-- =========================
-- QUERY 1a
-- What separates high-value customers from low-value ones?
-- Core profile comparison across all three segments
-- =========================

SELECT
    Customer_Segment,
    COUNT(*)                                         AS Total_Customers,
    ROUND(AVG(Age), 1)                               AS Avg_Age,
    ROUND(AVG(`Purchase Amount (USD)`), 2)           AS Avg_Spend_USD,
    ROUND(AVG(`Previous Purchases`), 1)              AS Avg_Previous_Purchases,
    ROUND(AVG(Loyalty_Score), 3)                     AS Avg_Loyalty_Score,
    ROUND(AVG(Satisfaction_Score), 3)                AS Avg_Satisfaction_Score,
    ROUND(AVG(Discount_Independence), 3)             AS Avg_Discount_Independence,
    ROUND(
        SUM(CASE WHEN `Subscription Status` = 'Yes' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 1
    )                                                AS Pct_Subscribed
FROM customer_data
GROUP BY Customer_Segment
ORDER BY FIELD(Customer_Segment, 'High Value', 'Medium Value', 'Low Value');

-- EXPECTED: 3 rows. High Value has highest Previous_Purchases
-- (~35) and Pct_Subscribed (~61%). Avg_Spend similar across all.

-- =====================
-- QUERY 1b
-- Which purchase frequency is associated with each segment?
-- =====================

SELECT
    Customer_Segment,
    `Frequency of Purchases`                         AS Frequency_of_Purchases,
    COUNT(*)                                         AS Customer_Count,
    ROUND(AVG(Customer_Value_Score), 3)              AS Avg_Value_Score,
    ROUND(AVG(`Previous Purchases`), 1)              AS Avg_Prev_Purchases
FROM customer_data
GROUP BY Customer_Segment, `Frequency of Purchases`
ORDER BY
    FIELD(Customer_Segment, 'High Value', 'Medium Value', 'Low Value'),
    Customer_Count DESC;

-- EXPECTED: 21 rows. Weekly buyers dominate High Value.
-- Annual buyers dominate Low Value.

-- ============================================================
-- QUERY 1c
-- Which exact customer profiles show strongest repeat buying?
-- ============================================================

SELECT
    Gender,
    `Subscription Status`                            AS Subscription_Status,
    Loyalty_Tier,
    Satisfaction_Flag,
    COUNT(*)                                         AS Customer_Count,
    ROUND(AVG(`Previous Purchases`), 1)              AS Avg_Repeat_Purchases,
    ROUND(AVG(Customer_Value_Score), 3)              AS Avg_Value_Score
FROM customer_data
GROUP BY Gender, `Subscription Status`, Loyalty_Tier, Satisfaction_Flag
HAVING COUNT(*) >= 20
ORDER BY Avg_Repeat_Purchases DESC
LIMIT 10;
-- EXPECTED: 10 rows. Top rows = High Loyalty + Subscribed + Satisfied.

-- ============================
-- QUERY 2a
-- Which categories do low-tenure vs high-tenure customers buy?
-- Tenure proxy: Previous Purchases (median = 25)
-- =============================

SELECT
    CASE
        WHEN `Previous Purchases` >= 25 THEN 'High Tenure (>=25 purchases)'
        ELSE 'Low Tenure (<25 purchases)'
    END                                              AS Tenure_Group,
    Category,
    COUNT(*)                                         AS Customer_Count,
    ROUND(AVG(`Purchase Amount (USD)`), 2)           AS Avg_Spend,
    ROUND(AVG(`Review Rating`), 2)                   AS Avg_Rating,
    ROUND(AVG(Loyalty_Score), 3)                     AS Avg_Loyalty
FROM customer_data
GROUP BY
    CASE
        WHEN `Previous Purchases` >= 25 THEN 'High Tenure (>=25 purchases)'
        ELSE 'Low Tenure (<25 purchases)'
    END,
    Category
ORDER BY Tenure_Group, Customer_Count DESC;

-- EXPECTED: 8 rows. Clothing dominates both.
-- Outerwear higher in Low Tenure = entry category.
-- Accessories higher in High Tenure = retention category.


-- ===============================
-- QUERY 2b
-- Which purchase frequencies belong to low vs high tenure?
-- ===============================

SELECT
    CASE
        WHEN `Previous Purchases` >= 25 THEN 'High Tenure'
        ELSE 'Low Tenure'
    END                                              AS Tenure_Group,
    `Frequency of Purchases`                         AS Frequency_of_Purchases,
    COUNT(*)                                         AS Customer_Count,
    ROUND(AVG(`Purchase Amount (USD)`), 2)           AS Avg_Spend,
    ROUND(AVG(Loyalty_Score), 3)                     AS Avg_Loyalty,
    ROUND(AVG(`Previous Purchases`), 1)              AS Avg_Prev_Purchases
FROM customer_data
GROUP BY
    CASE
        WHEN `Previous Purchases` >= 25 THEN 'High Tenure'
        ELSE 'Low Tenure'
    END,
    `Frequency of Purchases`
ORDER BY Tenure_Group, Customer_Count DESC;

-- EXPECTED: 14 rows.
-- Weekly/Bi-Weekly cluster in High Tenure.
-- Annually/Quarterly cluster in Low Tenure.


-- ===========================
-- QUERY 2c
-- Category + frequency cross cut by tenure
-- ===========================

SELECT
    CASE
        WHEN `Previous Purchases` >= 25 THEN 'High Tenure'
        ELSE 'Low Tenure'
    END                                              AS Tenure_Group,
    Category,
    `Frequency of Purchases`                         AS Frequency_of_Purchases,
    COUNT(*)                                         AS Customer_Count,
    ROUND(AVG(`Previous Purchases`), 1)              AS Avg_Prev_Purchases,
    ROUND(AVG(Customer_Value_Score), 3)              AS Avg_Value_Score
FROM customer_data
GROUP BY
    CASE
        WHEN `Previous Purchases` >= 25 THEN 'High Tenure'
        ELSE 'Low Tenure'
    END,
    Category,
    `Frequency of Purchases`
HAVING COUNT(*) >= 15
ORDER BY Tenure_Group, Avg_Prev_Purchases DESC
LIMIT 20;

-- EXPECTED: up to 20 rows.
-- Clothing + Weekly in High Tenure = highest value scores.
-- Outerwear + Annually in Low Tenure = acquisition pattern.


-- =======================
-- QUERY 3a
-- Which states signal organic demand vs discount-driven volume?
-- Geo_Opportunity_Score = avg_spend x avg_discount_independence
-- =========================

SELECT
    Location                                         AS State,
    COUNT(*)                                         AS Total_Customers,
    ROUND(AVG(`Purchase Amount (USD)`), 2)           AS Avg_Spend_USD,
    ROUND(AVG(Discount_Independence), 3)             AS Avg_Disc_Independence,
    ROUND(AVG(Customer_Value_Score), 3)              AS Avg_Value_Score,
    ROUND(
        SUM(CASE WHEN `Discount Applied` = 'No' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 1
    )                                                AS Pct_No_Discount,
    ROUND(AVG(`Purchase Amount (USD)`) * AVG(Discount_Independence), 2)
                                                     AS Geo_Opportunity_Score,
    CASE
    WHEN AVG(Discount_Independence) >= 0.684
     AND AVG(`Purchase Amount (USD)`) >= 60.16  THEN 'Organic High Value'
    WHEN AVG(Discount_Independence) >= 0.665
     AND AVG(`Purchase Amount (USD)`) >= 60.16  THEN 'Organic Moderate'
    WHEN AVG(Discount_Independence) <  0.665
     AND AVG(`Purchase Amount (USD)`) >= 60.16  THEN 'Discount-Driven High Volume'
    ELSE                                             'Discount-Driven Low Spend'
END                                           AS Demand_Profile
FROM customer_data
GROUP BY Location
ORDER BY Geo_Opportunity_Score DESC;

-- EXPECTED: 50 rows, one per state.
-- Top rows = organic states (high spend + high independence). Bottom rows = discount dependent states.

-- ==================
-- QUERY 3b
-- Summary by demand profile type
-- USE THIS OUTPUT FOR POWER BI GEOGRAPHIC MAP
-- ===================

SELECT
    Demand_Profile,
    COUNT(*)                                         AS Total_Customers,
    COUNT(DISTINCT Location)                         AS Num_States,
    ROUND(AVG(Avg_Spend), 2)                         AS Avg_Spend,
    ROUND(AVG(Avg_Independence), 3)                  AS Avg_Independence,
    ROUND(AVG(Geo_Score), 2)                         AS Avg_Geo_Score
FROM (
    SELECT
        Location,
        COUNT(*)                                     AS Total_Customers,
        ROUND(AVG(`Purchase Amount (USD)`), 2)       AS Avg_Spend,
        ROUND(AVG(Discount_Independence), 3)         AS Avg_Independence,
        ROUND(AVG(`Purchase Amount (USD)`)
              * AVG(Discount_Independence), 2)       AS Geo_Score,
        CASE
    WHEN AVG(Discount_Independence) >= 0.684
     AND AVG(`Purchase Amount (USD)`) >= 60.16  THEN 'Organic High Value'
    WHEN AVG(Discount_Independence) >= 0.665
     AND AVG(`Purchase Amount (USD)`) >= 60.16  THEN 'Organic Moderate'
    WHEN AVG(Discount_Independence) <  0.665
     AND AVG(`Purchase Amount (USD)`) >= 60.16  THEN 'Discount-Driven High Volume'
    ELSE                                             'Discount-Driven Low Spend'
END                                          AS Demand_Profile
    FROM customer_data
    GROUP BY Location
) AS state_summary
GROUP BY Demand_Profile
ORDER BY Avg_Geo_Score DESC;

-- EXPECTED: 4 rows — Organic High Value (7 states), 
-- Organic Moderate (5), Discount-Driven High Volume (13), 
-- Discount-Driven Low Spend (25)

-- ===================
-- QUERY 3c Part 1 — Top 10 organic states (Priority markets for full-price campaigns)
-- ===================

SELECT
    'Top Organic'                                    AS Profile_Type,
    Location                                         AS State,
    COUNT(*)                                         AS Customers,
    ROUND(AVG(`Purchase Amount (USD)`), 2)           AS Avg_Spend,
    ROUND(AVG(Discount_Independence), 3)             AS Avg_Independence,
    ROUND(AVG(`Purchase Amount (USD)`)
          * AVG(Discount_Independence), 2)           AS Geo_Score
FROM customer_data
GROUP BY Location
ORDER BY Geo_Score DESC
LIMIT 10;

-- EXPECTED: 10 rows. Arizona (48.65), Alaska (47.39), Pennsylvania (45.00) lead. 
-- All Organic High Value or Organic Moderate states. 
-- Priority markets for full-price campaigns and promotional sunset.


-- =======================
-- QUERY 3c Part 2 — Bottom 10 discount dependent states
-- Run this separately after Part 1
-- Promo sunset candidates
-- =======================

SELECT
    'Discount Dependent'                             AS Profile_Type,
    Location                                         AS State,
    COUNT(*)                                         AS Customers,
    ROUND(AVG(`Purchase Amount (USD)`), 2)           AS Avg_Spend,
    ROUND(AVG(Discount_Independence), 3)             AS Avg_Independence,
    ROUND(AVG(`Purchase Amount (USD)`)
          * AVG(Discount_Independence), 2)           AS Geo_Score
FROM customer_data
GROUP BY Location
ORDER BY Geo_Score ASC
LIMIT 10;

-- EXPECTED: 10 rows. Wisconsin (33.96), Oregon (35.03), Indiana (35.06) are weakest. 
-- Lowest full-price rates and lowest loyalty scores. 
-- Handle with graduated discount reduction, not abrupt removal.