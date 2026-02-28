-- ============================================================
-- PRODUCT HEALTH METRICS - LehLah Creator Commerce
-- ============================================================
-- Business Question: How healthy is the product? DAU/MAU trends?
-- ============================================================


-- QUERY 1: DAU, WAU, MAU Over Time
SELECT 
    DATE_TRUNC('week', event_timestamp) AS week,
    COUNT(DISTINCT user_id) AS wau,
    COUNT(DISTINCT CASE 
        WHEN DATE(event_timestamp) = DATE_TRUNC('week', event_timestamp) THEN user_id 
    END) AS sample_dau
FROM events
WHERE event_name = 'app_opened'
GROUP BY DATE_TRUNC('week', event_timestamp)
ORDER BY week;


-- QUERY 2: DAU/MAU Stickiness Ratio
WITH daily_users AS (
    SELECT 
        DATE(event_timestamp) AS day,
        COUNT(DISTINCT user_id) AS dau
    FROM events
    WHERE event_name = 'app_opened'
    GROUP BY DATE(event_timestamp)
),
monthly_users AS (
    SELECT 
        DATE_TRUNC('month', event_timestamp) AS month,
        COUNT(DISTINCT user_id) AS mau
    FROM events
    WHERE event_name = 'app_opened'
    GROUP BY DATE_TRUNC('month', event_timestamp)
)
SELECT 
    m.month,
    m.mau,
    ROUND(AVG(d.dau), 0) AS avg_dau,
    ROUND(AVG(d.dau) * 100.0 / m.mau, 2) AS stickiness_ratio
FROM monthly_users m
JOIN daily_users d ON DATE_TRUNC('month', d.day) = m.month
GROUP BY m.month, m.mau
ORDER BY m.month;


-- QUERY 3: Revenue Metrics Over Time
SELECT 
    DATE_TRUNC('week', purchase_date) AS week,
    COUNT(DISTINCT purchase_id) AS total_orders,
    ROUND(SUM(order_value), 2) AS total_gmv,
    ROUND(AVG(order_value), 2) AS avg_order_value,
    COUNT(DISTINCT user_id) AS unique_buyers,
    ROUND(SUM(commission_earned), 2) AS total_commission
FROM purchases
GROUP BY DATE_TRUNC('week', purchase_date)
ORDER BY week;


-- QUERY 4: Revenue Per User by Channel
SELECT 
    u.acquisition_channel,
    COUNT(DISTINCT u.user_id) AS total_users,
    COUNT(DISTINCT p.user_id) AS paying_users,
    ROUND(SUM(p.order_value), 2) AS total_gmv,
    ROUND(SUM(p.order_value) / NULLIF(COUNT(DISTINCT u.user_id), 0), 2) AS revenue_per_user,
    ROUND(SUM(p.order_value) / NULLIF(COUNT(DISTINCT p.user_id), 0), 2) AS revenue_per_paying_user
FROM users u
LEFT JOIN purchases p ON u.user_id = p.user_id
GROUP BY u.acquisition_channel
ORDER BY revenue_per_user DESC;
