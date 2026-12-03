-- ============================================================================
-- E-COMMERCE ANALYTICS (OLIST) - BUSINESS INTELLIGENCE & KPI QUERIES (CORRECTED)
-- Database: ecommerce_analytics (MySQL 8.0+)
-- ============================================================================

USE ecommerce_analytics;

-- ----------------------------------------------------------------------------
-- 1. EXECUTIVE KPI SUMMARY
-- ----------------------------------------------------------------------------
SELECT
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT c.customer_unique_id) AS unique_customers,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS gross_merchandise_value,
    ROUND(SUM(oi.price), 2) AS net_product_revenue,
    ROUND(SUM(oi.freight_value), 2) AS total_freight_revenue,
    ROUND(SUM(oi.price) / NULLIF(COUNT(DISTINCT o.order_id), 0), 2) AS avg_order_value
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered';

-- ----------------------------------------------------------------------------
-- 2. MONTHLY REVENUE TREND & MONTH-OVER-MONTH (MoM) GROWTH % (Window Function)
-- ----------------------------------------------------------------------------
WITH monthly_sales AS (
    SELECT
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS order_month,
        COUNT(DISTINCT o.order_id) AS total_orders,
        ROUND(SUM(oi.price), 2) AS product_revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
)
SELECT
    order_month,
    total_orders,
    product_revenue,
    LAG(product_revenue) OVER (ORDER BY order_month) AS prev_month_revenue,
    ROUND(
        (product_revenue - LAG(product_revenue) OVER (ORDER BY order_month))
        / NULLIF(LAG(product_revenue) OVER (ORDER BY order_month), 0) * 100,
        2
    ) AS mom_growth_pct
FROM monthly_sales
ORDER BY order_month;

-- ----------------------------------------------------------------------------
-- 3. TOP 10 PRODUCT CATEGORIES BY REVENUE (English Translated)
-- ----------------------------------------------------------------------------
SELECT
    COALESCE(ct.product_category_name_english, 'uncategorized') AS category_english,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(oi.order_item_id) AS items_sold,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(AVG(oi.price), 2) AS avg_item_price
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id
JOIN products p ON oi.product_id = p.product_id
LEFT JOIN category_translation ct ON p.product_category_name = ct.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY COALESCE(ct.product_category_name_english, 'uncategorized')
ORDER BY total_revenue DESC
LIMIT 10;

-- ----------------------------------------------------------------------------
-- 4. DELIVERY SLA PERFORMANCE BY CUSTOMER STATE (Actual vs. Estimated)
-- ----------------------------------------------------------------------------
SELECT
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS delivered_orders,
    ROUND(AVG(DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp)), 1) AS avg_delivery_days,
    ROUND(AVG(DATEDIFF(o.order_estimated_delivery_date, o.order_delivered_customer_date)), 1) AS avg_days_early,
    ROUND(
        SUM(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END)
        / NULLIF(COUNT(*), 0) * 100,
        2
    ) AS late_delivery_rate_pct
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY c.customer_state
ORDER BY delivered_orders DESC;

-- ----------------------------------------------------------------------------
-- 5. PAYMENT METHOD MIX & INSTALLMENT BEHAVIOR (Delivered Orders Only)
-- ----------------------------------------------------------------------------
SELECT
    p.payment_type,
    COUNT(DISTINCT p.order_id) AS total_orders,
    ROUND(SUM(p.payment_value), 2) AS total_payment_value,
    ROUND(SUM(p.payment_value) * 100.0 / SUM(SUM(p.payment_value)) OVER (), 2) AS pct_of_total_value,
    ROUND(AVG(p.payment_value), 2) AS avg_payment_value,
    ROUND(AVG(p.payment_installments), 1) AS avg_installments
FROM payments p
JOIN orders o ON p.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY p.payment_type
ORDER BY total_payment_value DESC;

-- ----------------------------------------------------------------------------
-- 6. CUSTOMER RETENTION: ONE-TIME VS. REPEAT BUYERS
-- ----------------------------------------------------------------------------
WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS order_count,
        ROUND(SUM(oi.price), 2) AS total_spend
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    CASE WHEN order_count = 1 THEN 'One-Time Buyer' ELSE 'Repeat Buyer' END AS customer_segment,
    COUNT(*) AS customer_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS pct_of_customers,
    ROUND(SUM(total_spend), 2) AS segment_revenue,
    ROUND(AVG(total_spend), 2) AS avg_lifetime_value
FROM customer_orders
GROUP BY CASE WHEN order_count = 1 THEN 'One-Time Buyer' ELSE 'Repeat Buyer' END;

-- ----------------------------------------------------------------------------
-- 7. RFM CUSTOMER SEGMENTATION (Recency, Frequency, Monetary)
-- ----------------------------------------------------------------------------
WITH max_date AS (
    SELECT MAX(order_purchase_timestamp) AS ref_date FROM orders
),
rfm_base AS (
    SELECT
        c.customer_unique_id,
        DATEDIFF((SELECT ref_date FROM max_date), MAX(o.order_purchase_timestamp)) AS recency_days,
        COUNT(DISTINCT o.order_id) AS frequency,
        ROUND(SUM(oi.price), 2) AS monetary
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),
rfm_scores AS (
    SELECT
        customer_unique_id,
        recency_days,
        frequency,
        monetary,
        NTILE(4) OVER (ORDER BY recency_days DESC) AS r_score,
        NTILE(4) OVER (ORDER BY monetary ASC) AS m_score
    FROM rfm_base
)
SELECT
    CASE
        WHEN frequency >= 2 AND r_score >= 3 THEN 'Champions (Repeat & Recent)'
        WHEN frequency >= 2 AND r_score < 3  THEN 'At-Risk Repeat Buyers'
        WHEN r_score >= 3 AND m_score >= 3   THEN 'High-Value Active'
        WHEN r_score >= 3 AND m_score < 3    THEN 'Recent Low-Spend'
        WHEN r_score < 3 AND m_score >= 3    THEN 'At-Risk High-Value'
        ELSE 'Dormant / Low-Value'
    END AS rfm_segment,
    COUNT(*) AS customers,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS pct_of_customers,
    ROUND(AVG(recency_days), 0) AS avg_recency_days,
    ROUND(AVG(monetary), 2) AS avg_spend
FROM rfm_scores
GROUP BY rfm_segment
ORDER BY avg_spend DESC;
