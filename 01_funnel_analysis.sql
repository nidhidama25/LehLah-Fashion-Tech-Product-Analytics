-- ============================================================
-- FUNNEL ANALYSIS - LehLah Creator Commerce
-- ============================================================
-- Business Question: Where do users drop off in the purchase journey?
-- Which devices and channels show the biggest conversion gaps?
-- ============================================================


-- QUERY 1: Overall Purchase Funnel
-- Shows conversion at each step from app open to purchase
SELECT 
    event_name,
    COUNT(DISTINCT user_id) AS unique_users,
    ROUND(
        COUNT(DISTINCT user_id) * 100.0 / 
        FIRST_VALUE(COUNT(DISTINCT user_id)) OVER (ORDER BY step_order),
        2
    ) AS conversion_pct
FROM (
    SELECT 
        user_id,
        event_name,
        CASE event_name
            WHEN 'app_opened' THEN 1
            WHEN 'feed_scrolled' THEN 2
            WHEN 'content_viewed' THEN 3
            WHEN 'product_tag_clicked' THEN 4
            WHEN 'affiliate_link_clicked' THEN 5
            WHEN 'purchase_completed' THEN 6
        END AS step_order
    FROM events
    WHERE event_name IN (
        'app_opened', 'feed_scrolled', 'content_viewed',
        'product_tag_clicked', 'affiliate_link_clicked', 'purchase_completed'
    )
) funnel
GROUP BY event_name, step_order
ORDER BY step_order;


-- QUERY 2: Funnel by Device Type (Android vs iOS)
-- Business Question: Is there a device-specific drop-off problem?
SELECT 
    device,
    COUNT(DISTINCT CASE WHEN event_name = 'app_opened' THEN user_id END) AS app_opened,
    COUNT(DISTINCT CASE WHEN event_name = 'content_viewed' THEN user_id END) AS content_viewed,
    COUNT(DISTINCT CASE WHEN event_name = 'product_tag_clicked' THEN user_id END) AS tag_clicked,
    COUNT(DISTINCT CASE WHEN event_name = 'affiliate_link_clicked' THEN user_id END) AS aff_clicked,
    COUNT(DISTINCT CASE WHEN event_name = 'purchase_completed' THEN user_id END) AS purchased,
    ROUND(
        COUNT(DISTINCT CASE WHEN event_name = 'purchase_completed' THEN user_id END) * 100.0 /
        NULLIF(COUNT(DISTINCT CASE WHEN event_name = 'affiliate_link_clicked' THEN user_id END), 0),
        2
    ) AS aff_to_purchase_rate
FROM events
GROUP BY device
ORDER BY device;


-- QUERY 3: Funnel by Acquisition Channel
-- Business Question: Which channels bring users who convert best?
SELECT 
    u.acquisition_channel,
    COUNT(DISTINCT CASE WHEN e.event_name = 'app_opened' THEN e.user_id END) AS app_opened,
    COUNT(DISTINCT CASE WHEN e.event_name = 'content_viewed' THEN e.user_id END) AS content_viewed,
    COUNT(DISTINCT CASE WHEN e.event_name = 'product_tag_clicked' THEN e.user_id END) AS tag_clicked,
    COUNT(DISTINCT CASE WHEN e.event_name = 'purchase_completed' THEN e.user_id END) AS purchased,
    ROUND(
        COUNT(DISTINCT CASE WHEN e.event_name = 'purchase_completed' THEN e.user_id END) * 100.0 /
        NULLIF(COUNT(DISTINCT CASE WHEN e.event_name = 'app_opened' THEN e.user_id END), 0),
        2
    ) AS overall_conversion_rate
FROM events e
JOIN users u ON e.user_id = u.user_id
GROUP BY u.acquisition_channel
ORDER BY overall_conversion_rate DESC;


-- QUERY 4: Weekly Funnel Trend
-- Business Question: Is our conversion improving or declining over time?
SELECT 
    DATE_TRUNC('week', event_timestamp) AS week,
    COUNT(DISTINCT CASE WHEN event_name = 'app_opened' THEN user_id END) AS app_opened,
    COUNT(DISTINCT CASE WHEN event_name = 'product_tag_clicked' THEN user_id END) AS tag_clicked,
    COUNT(DISTINCT CASE WHEN event_name = 'purchase_completed' THEN user_id END) AS purchased,
    ROUND(
        COUNT(DISTINCT CASE WHEN event_name = 'purchase_completed' THEN user_id END) * 100.0 /
        NULLIF(COUNT(DISTINCT CASE WHEN event_name = 'app_opened' THEN user_id END), 0),
        2
    ) AS weekly_conversion_rate
FROM events
GROUP BY DATE_TRUNC('week', event_timestamp)
ORDER BY week;


-- QUERY 5: Onboarding Funnel
-- Business Question: Where do users drop off during onboarding?
SELECT 
    onboarding_step_reached,
    COUNT(*) AS user_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS pct_of_total
FROM users
GROUP BY onboarding_step_reached
ORDER BY onboarding_step_reached;
