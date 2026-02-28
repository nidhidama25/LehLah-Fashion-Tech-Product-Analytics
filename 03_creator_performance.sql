-- ============================================================
-- CREATOR PERFORMANCE & SEGMENTATION - LehLah Creator Commerce
-- ============================================================
-- Business Question: Who are the top creators? Is the power law real?
-- Are micro creators undervalued?
-- ============================================================


-- QUERY 1: Top 20 Creators by GMV
SELECT 
    c.creator_id,
    c.creator_name,
    c.tier,
    c.follower_count,
    c.primary_category,
    COUNT(DISTINCT p.purchase_id) AS total_purchases,
    ROUND(SUM(p.order_value), 2) AS total_gmv,
    COUNT(DISTINCT ct.content_id) AS content_count
FROM creators c
LEFT JOIN purchases p ON c.creator_id = p.creator_id
LEFT JOIN content ct ON c.creator_id = ct.creator_id
GROUP BY c.creator_id, c.creator_name, c.tier, c.follower_count, c.primary_category
ORDER BY total_gmv DESC
LIMIT 20;


-- QUERY 2: GMV Distribution by Creator Tier (Validate Power Law)
SELECT 
    c.tier,
    COUNT(DISTINCT c.creator_id) AS creator_count,
    ROUND(SUM(p.order_value), 2) AS total_gmv,
    ROUND(SUM(p.order_value) * 100.0 / SUM(SUM(p.order_value)) OVER (), 2) AS gmv_share_pct,
    ROUND(AVG(p.order_value), 2) AS avg_order_value
FROM creators c
LEFT JOIN purchases p ON c.creator_id = p.creator_id
GROUP BY c.tier
ORDER BY total_gmv DESC;


-- QUERY 3: Creator Efficiency - GMV per Content Piece by Tier
-- Business Question: Who gets the most revenue per post?
SELECT 
    c.tier,
    COUNT(DISTINCT c.creator_id) AS creators,
    COUNT(DISTINCT ct.content_id) AS total_posts,
    ROUND(SUM(p.order_value), 2) AS total_gmv,
    ROUND(SUM(p.order_value) / NULLIF(COUNT(DISTINCT ct.content_id), 0), 2) AS gmv_per_post,
    ROUND(
        COUNT(DISTINCT CASE WHEN e.event_name = 'product_tag_clicked' THEN e.event_id END) * 1.0 /
        NULLIF(COUNT(DISTINCT CASE WHEN e.event_name = 'content_viewed' THEN e.event_id END), 0),
        4
    ) AS engagement_rate
FROM creators c
LEFT JOIN content ct ON c.creator_id = ct.creator_id
LEFT JOIN purchases p ON c.creator_id = p.creator_id
LEFT JOIN events e ON c.creator_id = e.creator_id
GROUP BY c.tier
ORDER BY gmv_per_post DESC;


-- QUERY 4: Creator Churn Analysis
-- Creators who stopped posting in the last 30 days
SELECT 
    c.creator_id,
    c.creator_name,
    c.tier,
    MAX(ct.post_date) AS last_post_date,
    COUNT(ct.content_id) AS total_posts,
    CURRENT_DATE - MAX(ct.post_date)::date AS days_since_last_post
FROM creators c
LEFT JOIN content ct ON c.creator_id = ct.creator_id
GROUP BY c.creator_id, c.creator_name, c.tier
HAVING MAX(ct.post_date) < CURRENT_DATE - INTERVAL '30 days'
    OR MAX(ct.post_date) IS NULL
ORDER BY days_since_last_post DESC;


-- QUERY 5: Brand Partner Performance
SELECT 
    p.brand_partner,
    COUNT(DISTINCT p.purchase_id) AS total_purchases,
    ROUND(SUM(p.order_value), 2) AS total_gmv,
    ROUND(AVG(p.order_value), 2) AS avg_order_value,
    ROUND(AVG(p.commission_rate) * 100, 1) AS avg_commission_pct,
    ROUND(SUM(p.commission_earned), 2) AS total_commission
FROM purchases p
GROUP BY p.brand_partner
ORDER BY total_gmv DESC;
