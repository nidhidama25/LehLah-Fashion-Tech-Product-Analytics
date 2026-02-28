-- ============================================================
-- COHORT RETENTION ANALYSIS - LehLah Creator Commerce
-- ============================================================
-- Business Question: Are newer users retaining better than older ones?
-- Does onboarding completion affect long-term retention?
-- ============================================================


-- QUERY 1: Weekly Cohort Retention (D1, D7, D14, D30)
-- Groups users by signup week, measures return rates
WITH user_cohorts AS (
    SELECT 
        user_id,
        DATE_TRUNC('week', signup_date) AS cohort_week
    FROM users
),
user_activity AS (
    SELECT 
        e.user_id,
        uc.cohort_week,
        DATE(e.event_timestamp) AS activity_date,
        DATE(u.signup_date) AS signup_date
    FROM events e
    JOIN user_cohorts uc ON e.user_id = uc.user_id
    JOIN users u ON e.user_id = u.user_id
    WHERE e.event_name = 'app_opened'
)
SELECT 
    cohort_week,
    COUNT(DISTINCT user_id) AS cohort_size,
    ROUND(COUNT(DISTINCT CASE 
        WHEN activity_date = signup_date + INTERVAL '1 day' THEN user_id 
    END) * 100.0 / COUNT(DISTINCT user_id), 2) AS d1_retention,
    ROUND(COUNT(DISTINCT CASE 
        WHEN activity_date BETWEEN signup_date + INTERVAL '6 days' AND signup_date + INTERVAL '8 days' THEN user_id 
    END) * 100.0 / COUNT(DISTINCT user_id), 2) AS d7_retention,
    ROUND(COUNT(DISTINCT CASE 
        WHEN activity_date BETWEEN signup_date + INTERVAL '13 days' AND signup_date + INTERVAL '15 days' THEN user_id 
    END) * 100.0 / COUNT(DISTINCT user_id), 2) AS d14_retention,
    ROUND(COUNT(DISTINCT CASE 
        WHEN activity_date BETWEEN signup_date + INTERVAL '29 days' AND signup_date + INTERVAL '31 days' THEN user_id 
    END) * 100.0 / COUNT(DISTINCT user_id), 2) AS d30_retention
FROM user_activity
GROUP BY cohort_week
ORDER BY cohort_week;


-- QUERY 2: Retention - Onboarding Completed vs Not
-- Business Question: How much does onboarding impact long-term retention?
WITH retention_by_onboarding AS (
    SELECT 
        u.onboarding_completed,
        u.user_id,
        DATE(u.signup_date) AS signup_date,
        DATE(e.event_timestamp) AS activity_date
    FROM users u
    JOIN events e ON u.user_id = e.user_id
    WHERE e.event_name = 'app_opened'
)
SELECT 
    onboarding_completed,
    COUNT(DISTINCT user_id) AS total_users,
    ROUND(COUNT(DISTINCT CASE 
        WHEN activity_date BETWEEN signup_date + INTERVAL '6 days' AND signup_date + INTERVAL '8 days' THEN user_id 
    END) * 100.0 / COUNT(DISTINCT user_id), 2) AS d7_retention,
    ROUND(COUNT(DISTINCT CASE 
        WHEN activity_date BETWEEN signup_date + INTERVAL '29 days' AND signup_date + INTERVAL '31 days' THEN user_id 
    END) * 100.0 / COUNT(DISTINCT user_id), 2) AS d30_retention
FROM retention_by_onboarding
GROUP BY onboarding_completed;


-- QUERY 3: Retention by "3-Creator Threshold"
-- Business Question: Do users who follow 3+ creators in first session retain better?
WITH retention_by_follows AS (
    SELECT 
        CASE WHEN u.creators_followed_first_session >= 3 THEN '3+ creators' ELSE '0-2 creators' END AS follow_group,
        u.user_id,
        DATE(u.signup_date) AS signup_date,
        DATE(e.event_timestamp) AS activity_date
    FROM users u
    JOIN events e ON u.user_id = e.user_id
    WHERE e.event_name = 'app_opened'
)
SELECT 
    follow_group,
    COUNT(DISTINCT user_id) AS total_users,
    ROUND(COUNT(DISTINCT CASE 
        WHEN activity_date BETWEEN signup_date + INTERVAL '6 days' AND signup_date + INTERVAL '8 days' THEN user_id 
    END) * 100.0 / COUNT(DISTINCT user_id), 2) AS d7_retention,
    ROUND(COUNT(DISTINCT CASE 
        WHEN activity_date BETWEEN signup_date + INTERVAL '29 days' AND signup_date + INTERVAL '31 days' THEN user_id 
    END) * 100.0 / COUNT(DISTINCT user_id), 2) AS d30_retention
FROM retention_by_follows
GROUP BY follow_group;


-- QUERY 4: Retention by Acquisition Channel
-- Business Question: Which channels bring sticky users?
WITH retention_by_channel AS (
    SELECT 
        u.acquisition_channel,
        u.user_id,
        DATE(u.signup_date) AS signup_date,
        DATE(e.event_timestamp) AS activity_date
    FROM users u
    JOIN events e ON u.user_id = e.user_id
    WHERE e.event_name = 'app_opened'
)
SELECT 
    acquisition_channel,
    COUNT(DISTINCT user_id) AS total_users,
    ROUND(COUNT(DISTINCT CASE 
        WHEN activity_date = signup_date + INTERVAL '1 day' THEN user_id 
    END) * 100.0 / COUNT(DISTINCT user_id), 2) AS d1_retention,
    ROUND(COUNT(DISTINCT CASE 
        WHEN activity_date BETWEEN signup_date + INTERVAL '6 days' AND signup_date + INTERVAL '8 days' THEN user_id 
    END) * 100.0 / COUNT(DISTINCT user_id), 2) AS d7_retention,
    ROUND(COUNT(DISTINCT CASE 
        WHEN activity_date BETWEEN signup_date + INTERVAL '29 days' AND signup_date + INTERVAL '31 days' THEN user_id 
    END) * 100.0 / COUNT(DISTINCT user_id), 2) AS d30_retention
FROM retention_by_channel
GROUP BY acquisition_channel
ORDER BY d30_retention DESC;
