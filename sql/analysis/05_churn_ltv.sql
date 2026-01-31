-- =========================================
-- Churn & LTV Analysis
-- =========================================

-- Step 1: Last activity per user
WITH last_activity AS (
    SELECT
        u.user_id,
        MAX(e.event_date) AS last_event_date
    FROM users u
    LEFT JOIN events e
        ON u.user_id = e.user_id
    GROUP BY u.user_id
)

, reference_date AS (
    SELECT MAX(event_date) AS as_of_date
    FROM events
)
, churn_flags AS (
    SELECT
        la.user_id,
        la.last_event_date,
        rd.as_of_date,
        CASE
            WHEN la.last_event_date < rd.as_of_date - INTERVAL '30 days'
                 OR la.last_event_date IS NULL
            THEN 1
            ELSE 0
        END AS is_churned
    FROM last_activity la
    CROSS JOIN reference_date rd
)

SELECT
    COUNT(*) AS total_users,
    SUM(is_churned) AS churned_users,
    ROUND(SUM(is_churned)::NUMERIC / COUNT(*) * 100, 2) AS churn_rate_pct
FROM churn_flags;

last_activity_date − signup_date

-- User lifespan in days
SELECT
    ROUND(AVG(lifespan_days), 2) AS avg_lifespan_days
FROM (
    SELECT
        u.user_id,
        COALESCE(
            DATE_PART('day', la.last_event_date - u.signup_date),
            0
        ) AS lifespan_days
    FROM users u
    LEFT JOIN last_activity la
        ON u.user_id = la.user_id
) t;

-- LTV based on total revenue per user
SELECT
    ROUND(AVG(total_revenue), 2) AS avg_ltv
FROM (
    SELECT
        u.user_id,
        COALESCE(SUM(t.revenue), 0) AS total_revenue
    FROM users u
    LEFT JOIN transactions t
        ON u.user_id = t.user_id
    GROUP BY u.user_id
) r;

-- LTV using ARPU × lifespan
WITH arpu AS (
    SELECT
        SUM(revenue) / COUNT(DISTINCT user_id) AS arpu
    FROM transactions
),
lifespan AS (
    SELECT
        AVG(
            COALESCE(
                DATE_PART('day', la.last_event_date - u.signup_date),
                0
            )
        ) AS avg_lifespan_days
    FROM users u
    LEFT JOIN last_activity la
        ON u.user_id = la.user_id
)
SELECT
    ROUND(arpu * avg_lifespan_days / 30, 2) AS estimated_ltv
FROM arpu, lifespan;
