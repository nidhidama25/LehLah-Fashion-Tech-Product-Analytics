-- ============================================================
-- ANOMALY DETECTION - LehLah Creator Commerce
-- ============================================================
-- Business Question: Are there unusual drops or spikes in metrics?
-- What caused the anomalous week?
-- ============================================================


-- QUERY 1: Identify Anomalous Weeks (Significant DAU Drops)
WITH weekly_dau AS (
    SELECT 
        DATE_TRUNC('week', event_timestamp) AS week,
        COUNT(DISTINCT user_id) AS weekly_active_users
    FROM events
    WHERE event_name = 'app_opened'
    GROUP BY DATE_TRUNC('week', event_timestamp)
),
with_stats AS (
    SELECT 
        week,
        weekly_active_users,
        LAG(weekly_active_users) OVER (ORDER BY week) AS prev_week_users,
        AVG(weekly_active_users) OVER (ORDER BY week ROWS BETWEEN 4 PRECEDING AND 1 PRECEDING) AS rolling_avg,
        STDDEV(weekly_active_users) OVER (ORDER BY week ROWS BETWEEN 4 PRECEDING AND 1 PRECEDING) AS rolling_stddev
    FROM weekly_dau
)
SELECT 
    week,
    weekly_active_users,
    prev_week_users,
    ROUND(rolling_avg, 0) AS rolling_4wk_avg,
    ROUND((weekly_active_users - rolling_avg) / NULLIF(rolling_stddev, 0), 2) AS z_score,
    ROUND((weekly_active_users - prev_week_users) * 100.0 / NULLIF(prev_week_users, 0), 2) AS wow_change_pct,
    CASE 
        WHEN (weekly_active_users - rolling_avg) / NULLIF(rolling_stddev, 0) < -1.5 THEN 'ANOMALY - SIGNIFICANT DROP'
        WHEN (weekly_active_users - rolling_avg) / NULLIF(rolling_stddev, 0) > 1.5 THEN 'ANOMALY - SIGNIFICANT SPIKE'
        ELSE 'NORMAL'
    END AS status
FROM with_stats
ORDER BY week;


-- QUERY 2: Root Cause Investigation - Device Breakdown During Anomaly
-- (Anomaly week: Oct 13-19, 2025)
SELECT 
    device,
    COUNT(DISTINCT CASE 
        WHEN event_timestamp >= '2025-10-06' AND event_timestamp < '2025-10-13' THEN user_id 
    END) AS users_week_before,
    COUNT(DISTINCT CASE 
        WHEN event_timestamp >= '2025-10-13' AND event_timestamp < '2025-10-20' THEN user_id 
    END) AS users_anomaly_week,
    ROUND(
        (COUNT(DISTINCT CASE WHEN event_timestamp >= '2025-10-13' AND event_timestamp < '2025-10-20' THEN user_id END) -
         COUNT(DISTINCT CASE WHEN event_timestamp >= '2025-10-06' AND event_timestamp < '2025-10-13' THEN user_id END)) * 100.0 /
        NULLIF(COUNT(DISTINCT CASE WHEN event_timestamp >= '2025-10-06' AND event_timestamp < '2025-10-13' THEN user_id END), 0),
        2
    ) AS change_pct
FROM events
WHERE event_name = 'app_opened'
GROUP BY device;


-- QUERY 3: Root Cause - Channel Breakdown During Anomaly
SELECT 
    u.acquisition_channel,
    COUNT(DISTINCT CASE 
        WHEN e.event_timestamp >= '2025-10-06' AND e.event_timestamp < '2025-10-13' THEN e.user_id 
    END) AS users_week_before,
    COUNT(DISTINCT CASE 
        WHEN e.event_timestamp >= '2025-10-13' AND e.event_timestamp < '2025-10-20' THEN e.user_id 
    END) AS users_anomaly_week
FROM events e
JOIN users u ON e.user_id = u.user_id
WHERE e.event_name = 'app_opened'
GROUP BY u.acquisition_channel
ORDER BY users_week_before DESC;
