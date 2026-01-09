/* ============================================================
   PROJECT: Retail Sales Business Analysis
   AUTHOR: Subhajit Mahapatra
   DATABASE: PostgreSQL
   PURPOSE: Industry-level SQL analytics for Data Analyst portfolio
   ============================================================ */

CREATE DATABASE projects_v2;

CREATE SCHEMA IF NOT EXISTS retail_sales;
SET search_path TO retail_sales;

-- ============================================================
-- TABLE CREATION
-- ============================================================

DROP TABLE IF EXISTS retail_sales;

CREATE TABLE retail_sales (
    transaction_id INT PRIMARY KEY,
    sale_date DATE,
    sale_time TIME,
    customer_id INT,
    gender VARCHAR(15),
    age INT,
    category VARCHAR(20),
    quantity INT,
    price_per_unit FLOAT,
    cogs FLOAT,
    total_sale FLOAT
);

-- ============================================================
-- DATA LOADING
-- ============================================================

COPY retail_sales
FROM 'D:\Subhajit-DataScience\My_Projects\3_Sql_Projects\Complete Project\retail_sales_analysis\retail_sales_dataset.csv'
DELIMITER ','
CSV HEADER;

SELECT * FROM retail_sales ORDER BY transaction_id LIMIT 10

-- ============================================================
-- DATA QUALITY CHECKS
-- ============================================================

SELECT *
FROM retail_sales
WHERE transaction_id IS NULL
   OR sale_date IS NULL
   OR sale_time IS NULL
   OR customer_id IS NULL
   OR gender IS NULL
   OR category IS NULL
   OR quantity IS NULL
   OR cogs IS NULL
   OR total_sale IS NULL;

-- ============================================================
-- REMOVE INVALID RECORDS
-- ============================================================

DELETE FROM retail_sales
WHERE transaction_id IS NULL
   OR sale_date IS NULL
   OR sale_time IS NULL
   OR customer_id IS NULL
   OR gender IS NULL
   OR category IS NULL
   OR quantity IS NULL
   OR cogs IS NULL
   OR total_sale IS NULL;
    
-- ============================================================
-- DATA EXPLORATION
-- ============================================================

-- Total transactions
SELECT COUNT(*) AS total_transactions
FROM retail_sales;

-- Unique customers
SELECT COUNT(DISTINCT customer_id) AS unique_customers
FROM retail_sales;

-- Categories available
SELECT DISTINCT category
FROM retail_sales;

-- Date range of data
SELECT
    MIN(sale_date) AS start_date,
    MAX(sale_date) AS end_date
FROM retail_sales;

/* =============================================================================================
--************************************DATA ANALYSIS on Retail Industry************************--
   ============================================================================================= */

/* ============================================================
   A. REVENUE & SALES PERFORMANCE
   Business Value: Sales leadership & revenue tracking
   ============================================================ */
 
SELECT * FROM retail_sales

-- 1. What is the total revenue, total quantity sold, and average order value by year and month?
SELECT EXTRACT(YEAR FROM sale_date) AS year,
	EXTRACT(MONTH FROM sale_date) AS month,
	SUM(quantity) AS total_quantity_sold,
	SUM(total_sale) AS total_revenue,
	ROUND(AVG(total_sale)::numeric,2) AS avg_order_value
FROM retail_sales
GROUP BY year, month
ORDER BY 1,2

-- 2. Which product categories contribute the highest and lowest revenue?
SELECT category,
	COUNT(*) AS total_transaction,
	SUM(quantity) AS total_quantity,
	SUM(total_sale) AS total_revenue
FROM retail_sales
GROUP BY category
ORDER BY total_revenue DESC
LIMIT 2
	
-- 3. Identify Top Revenue-Generating Transactions Grouped by Sales Value.
WITH trans_sales As(
	SELECT transaction_id,
		SUM(total_sale) AS total_revenue
	FROM retail_sales
	GROUP BY transaction_id, category
	ORDER BY SUM(total_sale) DESC
), sales_ranking AS
	(SELECT *,
		DENSE_RANK() OVER(ORDER BY total_revenue DESC) AS sales_rank
	FROM trans_sales)
SELECT total_revenue,
	COUNT(transaction_id) AS total_transactions,
	-- STRING_AGG(transaction_id::text, ',') AS transaction_ids
	JSON_AGG(transaction_id ORDER BY transaction_id) AS transaction_ids
FROM sales_ranking
WHERE sales_rank <= 10
GROUP BY total_revenue
ORDER BY total_revenue DESC, total_transactions DESC

-- 4. What is the daily sales trend, and are there any seasonal spikes?
SELECT sale_date,
    SUM(total_sale) AS daily_revenue
FROM retail_sales
GROUP BY sale_date
ORDER BY sale_date;

-- 5. Calculate average selling price per unit by category and compare across categories.
SELECT *,
	ROUND(100 * avg_selling_price_per_unit/SUM(avg_selling_price_per_unit) OVER(),2) AS share_prct
FROM
	(SELECT category,
	    ROUND((SUM(total_sale) / SUM(quantity))::numeric, 2) AS avg_selling_price_per_unit
	FROM retail_sales
	GROUP BY category)
ORDER BY avg_selling_price_per_unit DESC;

-- 6. Which days of the week generate maximum sales volume?
SELECT
    TO_CHAR(sale_date,'Day') AS weekday,
    SUM(quantity) AS total_quantity_sold
FROM retail_sales
GROUP BY weekday_number
ORDER BY total_quantity_sold DESC;

/* ============================================================
   B. PROFITABILITY & COST ANALYSIS
   Business Value: Pricing & sourcing optimization
   ============================================================ */
   
-- 7. Calculate gross profit and gross margin (%) for each transaction.
SELECT transaction_id, category, 
	SUM(cogs) AS total_cogs -- cogs -> cost of goods sold
	SUM(total_sale) AS total_revenue,
	(total_sale - cogs)::numeric AS gross_profit,
	ROUND(100 * (total_sale - cogs)::numeric/NULLIF(total_sale::numeric,0), 2) AS gross_margin_pct
FROM retail_sales
GROUP BY transaction_id, category
ORDER BY gross_profit DESC

-- 8. Which categories are most profitable, not just highest in revenue?
SELECT category,
    SUM(total_sale) AS total_revenue,
    SUM(quantity) AS total_quanity,
    SUM(total_sale - cogs)::numeric AS total_gross_profit,
    ROUND(SUM(total_sale - cogs)::numeric / NULLIF(SUM(total_sale)::numeric, 0) * 100, 2) AS gross_margin_pct
FROM retail_sales
GROUP BY category
ORDER BY total_gross_profit DESC;

-- 9. Identify transactions with negative or unusually low margins.

WITH gross_metric AS (
	SELECT transaction_id,
	    SUM(total_sale) AS total_revenue,
	    SUM(quantity) AS total_quanity,
	    SUM(total_sale - cogs)::numeric AS total_gross_profit,
	    ROUND(SUM(total_sale - cogs)::numeric / NULLIF(SUM(total_sale)::numeric, 0) * 100, 2) AS gross_margin_pct
	FROM retail_sales
	GROUP BY transaction_id)
SELECT * FROM gross_metric
WHERE total_gross_profit < 0
	OR gross_margin_pct < 0.5
ORDER BY total_gross_profit DESC;

-- 10. Compare average cost-to-sales ratio (COGS / total_sale) across categories.  (Higher ratio = weaker pricing power)
SELECT category,
	ROUND(SUM(cogs)::numeric, 2) AS total_cogs,
	SUM(total_sale) AS total_revenue,
	ROUND(SUM(cogs)::numeric/NULLIF(SUM(total_sale)::numeric,0), 2) AS cost_to_sale_ratio
FROM retail_sales
GROUP BY category
ORDER BY total_revenue DESC;

-- 11. Which categories have high revenue but low profitability, indicating pricing issues?
WITH category_metrics AS (
    SELECT category,
        SUM(total_sale) AS total_revenue,
        ROUND(SUM(total_sale - cogs)::numeric, 2) AS total_gross_profit,
        ROUND(SUM(total_sale - cogs)::numeric / NULLIF(SUM(total_sale)::numeric, 0) * 100, 2) AS gross_margin_pct
    FROM retail_sales
    GROUP BY category
)
SELECT * FROM category_metrics
WHERE total_revenue > (SELECT AVG(total_revenue) FROM category_metrics)
    AND gross_margin_pct < (SELECT AVG(gross_margin_pct) FROM category_metrics)
ORDER BY total_revenue DESC;


/* ============================================================
   C. CUSTOMER SEGMENTATION & BEHAVIOR
   Business Value: Marketing & retention strategies
   ============================================================ */

-- 12. Segment customers into age groups and analyze sales contribution by group.
SELECT 
	CASE
        WHEN age < 18 THEN 'Under 18'
        WHEN age BETWEEN 18 AND 25 THEN '18-25'
        WHEN age BETWEEN 26 AND 35 THEN '26-35'
        WHEN age BETWEEN 36 AND 45 THEN '36-45'
        WHEN age BETWEEN 46 AND 60 THEN '46-60'
        ELSE '60+'
    END AS age_group,
	COUNT(DISTINCT customer_id) AS customer_count,
	SUM(total_sale) AS total_revenue,
	ROUND(SUM(total_sale)::numeric / SUM(NULLIF(SUM(total_sale)::numeric,0)) OVER() * 100,2) AS revenue_contributio_pct
FROM retail_sales
GROUP BY age_group ORDER BY revenue_contributio_pct DESC

-- 13. What is the average order value by gender?
SELECT gender,
    COUNT(*) AS total_orders,
	COUNT(DISTINCT customer_id) AS customer_count,
    ROUND(AVG(total_sale)::numeric, 2) AS avg_order_value
FROM retail_sales
GROUP BY gender
ORDER BY avg_order_value DESC;

-- 14. Which customer demographic (age + gender) generates highest lifetime value?
WITH customer_ltv AS (
    SELECT
        customer_id,
        gender,
        CASE
            WHEN age < 18 THEN 'Under 18'
            WHEN age BETWEEN 18 AND 25 THEN '18-25'
            WHEN age BETWEEN 26 AND 35 THEN '26-35'
            WHEN age BETWEEN 36 AND 45 THEN '36-45'
            WHEN age BETWEEN 46 AND 60 THEN '46-60'
            ELSE '60+'
        END AS age_group,
        SUM(total_sale) AS lifetime_value
    FROM retail_sales
    GROUP BY customer_id, gender, age_group
)
SELECT age_group, gender,
    ROUND(AVG(lifetime_value)::numeric, 2) AS avg_customer_ltv,
    SUM(lifetime_value) AS total_segment_revenue
FROM customer_ltv
GROUP BY age_group, gender
ORDER BY avg_customer_ltv DESC; 

-- 15. Identify repeat customers and calculate their average spend per visit.
WITH customer_visits AS (
    SELECT
        customer_id,
        COUNT(*) AS visit_count,
        SUM(total_sale)::numeric AS total_spend
    FROM retail_sales
    GROUP BY customer_id
)
SELECT customer_id, visit_count,
    ROUND(total_spend / visit_count, 2) AS avg_spend_per_visit
FROM customer_visits
WHERE visit_count > 1
ORDER BY total_spend DESC;

-- 16. What percentage of revenue comes from repeat vs one-time customers?
WITH customer_visits AS (
    SELECT customer_id,
        COUNT(*) AS visit_count,
        SUM(total_sale)::numeric AS total_spend
    FROM retail_sales
    GROUP BY customer_id
)
SELECT purchase_behaviour,
	SUM(total_spend) AS total_revenue,
	ROUND(SUM(total_spend)/SUM(SUM(total_spend)) OVER() *100,2) AS percentage_of_total_revenue
FROM
	(SELECT *,
		CASE WHEN visit_count = 1 THEN 'one-time customers' ELSE 'repeat customer' END AS purchase_behaviour
	FROM customer_visits)
GROUP BY purchase_behaviour

---***OR***---

WITH customer_type AS (
    SELECT customer_id,
        COUNT(*) AS order_count,
        SUM(total_sale)::numeric AS total_revenue
    FROM retail_sales
    GROUP BY customer_id)
SELECT
    CASE
        WHEN order_count = 1 THEN 'One-Time Customers'
        ELSE 'Repeat Customers'
    END AS customer_segment,
    ROUND(SUM(total_revenue), 2) AS segment_revenue,
    ROUND(
        SUM(total_revenue) / SUM(SUM(total_revenue)) OVER () * 100,
        2
    ) AS revenue_percentage
FROM customer_type
GROUP BY customer_segment;

/* ============================================================
   D. CATEGORY & PRODUCT MIX OPTIMIZATION
   Business Value: Inventory & merchandising planning
   ============================================================ */

-- 17. What is the sales mix percentage of each product category?
SELECT category,
    ROUND(SUM(total_sale)::numeric, 2) AS category_revenue,
    ROUND(SUM(total_sale)::numeric / SUM(SUM(total_sale)::numeric) OVER () * 100, 2) AS sales_mix_pct
FROM retail_sales
GROUP BY category
ORDER BY sales_mix_pct DESC;

-- 18. Which category has highest quantity sold but lowest revenue per unit? 
            -- (High volume + low revenue/unit → pricing pressure or discount dependency)
WITH category_metrics AS
	(SELECT category,
		SUM(quantity) AS total_quantity,
	    ROUND(SUM(total_sale)::numeric/NULLIF(SUM(quantity)::numeric, 0), 2) AS revenue_per_unit
	FROM retail_sales
	GROUP BY category)
SELECT * FROM category_metrics
-- WHERE total_quantity = (SELECT MAX(total_quantity) FROM category_metrics)
-- 	AND revenue_per_unit = (SELECT MIN(total_quantity) FROM category_metrics);
	
--**OR**--

SELECT category,
    SUM(quantity) AS total_quantity_sold,
    ROUND(SUM(total_sale)::numeric / NULLIF(SUM(quantity)::numeric, 0), 2) AS revenue_per_unit
FROM retail_sales
GROUP BY category
ORDER BY total_quantity_sold DESC, revenue_per_unit ASC;

-- 19. Compare price sensitivity across categories using price vs quantity trends.
             -- Higher ratio → more price-sensitive category
SELECT category,
    ROUND(AVG(price_per_unit)::numeric, 2) AS avg_price,
    SUM(quantity) AS total_quantity_sold,
    ROUND(SUM(quantity)::numeric / NULLIF(AVG(price_per_unit)::numeric, 0), 2) AS quantity_to_price_ratio
FROM retail_sales
GROUP BY category
ORDER BY quantity_to_price_ratio DESC;


-- 20. Which categories perform better among younger vs older customers?
SELECT category,
    CASE
        WHEN age < 35 THEN 'Younger Customers'
        ELSE 'Older Customers'
    END AS age_segment,
    SUM(total_sale) AS total_revenue,
    SUM(quantity) AS total_quantity
FROM retail_sales
GROUP BY category, age_segment
ORDER BY category, total_revenue DESC;

--**OR**--

SELECT category,
    SUM(CASE WHEN age < 35 THEN total_sale ELSE 0 END) AS younger_customers_revenue,
    SUM(CASE WHEN age >= 35 THEN total_sale ELSE 0 END) AS older_customers_revenue
FROM retail_sales
GROUP BY category
ORDER BY older_customers_revenue DESC;

/* ============================================================
   E. TIME-BASED & OPERATIONAL ANALYSIS
   Business Value: Staffing & store operations
   ============================================================ */

-- 21. Identify busiest hours of the day based on transaction volume.
SELECT
    EXTRACT(HOUR FROM sale_time) AS hour_of_day,
    COUNT(transaction_id) AS transaction_count
FROM retail_sales
GROUP BY hour_of_day
ORDER BY transaction_count DESC;

-- 22. What is the revenue distribution across different time slots (morning, afternoon, evening, late night)?
SELECT
    CASE
        WHEN EXTRACT(HOUR FROM sale_time) BETWEEN 6 AND 11 THEN 'Morning'
        WHEN EXTRACT(HOUR FROM sale_time) BETWEEN 12 AND 17 THEN 'Afternoon'
        WHEN EXTRACT(HOUR FROM sale_time) BETWEEN 18 AND 22 THEN 'Evening'
        ELSE 'Late Night'
    END AS time_slot,
    SUM(total_sale) AS total_revenue,
    COUNT(transaction_id) AS transaction_count
FROM retail_sales
GROUP BY time_slot
ORDER BY total_revenue DESC;


-- 23. Compare weekday vs weekend performance in terms of revenue and quantity sold.
SELECT
    CASE
        WHEN EXTRACT(DOW FROM sale_date) IN (0, 6) THEN 'Weekend'
        ELSE 'Weekday'
    END AS day_type,
    SUM(total_sale) AS total_revenue,
    SUM(quantity) AS total_quantity_sold,
    COUNT(transaction_id) AS total_transactions
FROM retail_sales
GROUP BY day_type;

-- 24. Which hour generates highest revenue per transaction?
SELECT 
	EXTRACT(HOUR FROM sale_time) AS hour_of_day,
	ROUND(SUM(total_sale)::numeric/NULLIF(COUNT(transaction_id),0),2) AS avg_revenue_per_transaction
FROM retail_sales
GROUP BY hour_of_day
ORDER BY avg_revenue_per_transaction DESC;

/* ============================================================
   F. ADVANCED SQL (CTEs & WINDOW FUNCTIONS)
   Business Value: Advance level business problem query
   ============================================================ */

-- 25. Rank categories by monthly revenue using window functions.
WITH monthly_revenue AS (
    SELECT DATE_TRUNC('month', sale_date)::date AS month,
        category,
        SUM(total_sale) AS monthly_revenue
    FROM retail_sales
    GROUP BY month, category
)
SELECT category, month, monthly_revenue,
    RANK() OVER (PARTITION BY month ORDER BY monthly_revenue DESC
    ) AS revenue_rank
FROM monthly_revenue
ORDER BY month, revenue_rank;

-- 26. Calculate month-over-month sales growth for each category.
WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', sale_date)::date AS month,
        category,
        SUM(total_sale) AS monthly_revenue
    FROM retail_sales
    GROUP BY month, category
)
SELECT month, category, monthly_revenue,
    ROUND(
        (monthly_revenue - LAG(monthly_revenue) OVER (PARTITION BY category ORDER BY month ))::numeric
			/ NULLIF(LAG(monthly_revenue) OVER (PARTITION BY category ORDER BY month)::numeric, 0) * 100, 2) AS mom_growth_pct
FROM monthly_sales
ORDER BY category, month;

-- 27. Identify top 3 customers per category based on total spending.
WITH cat_cus_spend AS
	(SELECT category, customer_id,
		SUM(total_sale)::numeric AS total_spend
	FROM retail_sales
	GROUP BY category, customer_id)
SELECT * FROM
	(SELECT *,
		DENSE_RANK() OVER(PARTITION BY category ORDER BY total_spend DESC) As spend_rank
	FROM cat_cus_spend)
WHERE spend_rank<=3;

-- 28. Find customers whose purchase frequency is above the category average.
WITH customer_frequency AS (
    SELECT
        category,
        customer_id,
        COUNT(transaction_id) AS purchase_count
    FROM retail_sales
    GROUP BY category, customer_id
),
category_avg_frequency AS (
    SELECT
        category,
        ROUNd(AVG(purchase_count),2) AS avg_purchase_count
    FROM customer_frequency
    GROUP BY category
)
SELECT cf.category, cf.customer_id, cf.purchase_count, ca.avg_purchase_count FROM customer_frequency cf
JOIN category_avg_frequency ca ON cf.category = ca.category
WHERE cf.purchase_count > ca.avg_purchase_count
ORDER BY cf.category, cf.purchase_count DESC;


-- 29. Detect outlier transactions where sales are significantly higher than the daily average.
WITH daily_avg AS (
    SELECT
        sale_date,
        transaction_id,
        total_sale,
        AVG(total_sale) OVER(PARTITION BY sale_date) AS daily_avg_sale
    FROM retail_sales
)
SELECT
    sale_date,
    transaction_id,
    total_sale,
    ROUND(daily_avg_sale::numeric, 2) AS daily_avg_sale
FROM daily_avg
WHERE total_sale > daily_avg_sale * 2  -- consider double of average sales of a day as a significantly high
ORDER BY sale_date, total_sale DESC;


-- 30. Compute rolling 7-day average revenue to smooth sales volatility.
WITH daily_revenue AS (
    SELECT
        sale_date,
        SUM(total_sale)::numeric AS daily_total_revenue
    FROM retail_sales
    GROUP BY sale_date
)
SELECT *,
    ROUND(
        AVG(daily_total_revenue) OVER (ORDER BY sale_date ROWS BETWEEN 6  PRECEDING AND CURRENT ROW), 2) AS rolling_7_day_avg_revenue
FROM daily_revenue
ORDER BY sale_date;


/* ============================================================
   G. EXECUTIVE & STRATEGY ANALYSIS
   Business Value: Senior management decision-making
   ============================================================ */

-- 31. Which customer segments should be prioritized for retention campaigns based on revenue and frequency?
WITH customer_metrics AS 
	(SELECT customer_id,
		COUNT(*) AS purchase_frequency,
		SUM(total_sale) AS total_revenue
	FROM retail_sales GROUP BY customer_id),
customer_scored AS
	(SELECT *,
		NTILE(4) OVER(ORDER BY purchase_frequency DESC) AS frequency_quartile,
		NTILE(4) OVER(ORDER BY total_revenue DESC) AS revenue_quartile
	FROM customer_metrics)
SELECt customer_id, purchase_frequency, total_revenue 
FROM customer_scored 
WHERE frequency_quartile = 1
	AND revenue_quartile = 1
ORDER BY total_revenue DESC;

-- 32. Which categories show declining sales trends despite stable customer count?
WITH revenue_change_trend AS
	(SELECT *,
		LAG(total_revenue) OVER(PARTITION BY category ORDER BY month) AS previous_month_revenue,
		(total_revenue - LAG(total_revenue) OVER(PARTITION BY category ORDER BY month)::numeric) AS change_in_revenue
	FROM 
		(SELECT DATE_TRUNC('Month',sale_date)::date AS month,
			-- EXTRACT(MONTH FROM sale_date) AS month, 
			-- EXTRACT(YEAR FROM sale_date) AS year,
			category,
			COUNT(DISTINCT customer_id) AS customer_count,
			SUM(total_sale)::numeric AS total_revenue
		FROM retail_sales
		GROUP BY month, category))
SELECT * FROM revenue_change_trend
WHERE change_in_revenue < 0 
	AND customer_count IS NOT NULL

--**OR**--

WITH monthly_metrics AS (
    SELECT category,
		DATE_TRUNC('month', sale_date)::date AS month, 
        COUNT(DISTINCT customer_id) AS customer_count,
        SUM(total_sale)::numeric AS revenue
    FROM retail_sales
    GROUP BY month, category
),
revenue_changes AS (
    SELECT *,
        (revenue - LAG(revenue) OVER (PARTITION BY category ORDER BY month)) AS revenue_change
    FROM monthly_metrics
),
category_stats AS (
    SELECT
        category, month,
        ROUND(AVG(customer_count),2) AS avg_customer_count,
        ROUND(AVG(revenue_change),2) AS avg_revenue_change
    FROM revenue_changes
    GROUP BY category,month
) 
SELECT
    category, month,
    avg_customer_count,
    avg_revenue_change
FROM category_stats
WHERE
    avg_revenue_change < 0
ORDER BY avg_revenue_change;

-- 33. If inventory investment is limited, which category gives the highest profit per unit sold?
SELECT category,
    ROUND(SUM(total_sale - cogs)::numeric / NULLIF(SUM(quantity), 0),2) AS profit_per_unit
FROM retail_sales
GROUP BY category
ORDER BY profit_per_unit DESC;

-- 34. What is the 80/20 rule (Pareto analysis) for customers contributing to revenue?
WITH customer_revenue AS (
    SELECT customer_id,
        SUM(total_sale) AS revenue
    FROM retail_sales
    GROUP BY customer_id
),
ranked_customers AS (
    SELECT
        customer_id,
        revenue,
        SUM(revenue) OVER (ORDER BY revenue DESC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cumulative_revenue,
		SUM(revenue) OVER () AS total_revenue
    FROM customer_revenue
)
SELECT *,
    ROUND(cumulative_revenue::numeric / total_revenue::numeric * 100,2 ) AS cumulative_revenue_pct
FROM ranked_customers
WHERE cumulative_revenue <= total_revenue * 0.8;


-- 35. Which time periods should be targeted for flash sales to maximize revenue uplift?
WITH daily_revenue AS (
    SELECT
        sale_date,EXTRACT(HOUR FROM sale_time) as hour_of_day,
        SUM(total_sale) AS daily_revenue
    FROM retail_sales
    GROUP BY sale_date,hour_of_day
),
benchmarked_days AS (
    SELECT *,
        AVG(daily_revenue) OVER () AS avg_daily_revenue
    FROM daily_revenue
)
SELECT sale_date, hour_of_day, daily_revenue
FROM benchmarked_days
WHERE daily_revenue > avg_daily_revenue
ORDER BY daily_revenue DESC;
