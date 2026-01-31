-- =========================================
-- Cohort Retention Analysis
-- =========================================

-- Step 1: Assign each user to a signup cohort
WITH user_cohorts AS (
    SELECT
        user_id,
        DATE_TRUNC('month', signup_date) AS cohort_month
    FROM users
)

, user_activity AS (
    SELECT
        e.user_id,
        DATE_TRUNC('month', e.event_date) AS activity_month
    FROM events e
)

, cohort_activity AS (
    SELECT
        uc.cohort_month,
        ua.activity_month,
        (
            DATE_PART('year', ua.activity_month) - DATE_PART('year', uc.cohort_month)
        ) * 12
        +
        (
            DATE_PART('month', ua.activity_month) - DATE_PART('month', uc.cohort_month)
        ) AS month_number,
        uc.user_id
    FROM user_cohorts uc
    JOIN user_activity ua
        ON uc.user_id = ua.user_id
)

, cohort_counts AS (
    SELECT
        cohort_month,
        month_number,
        COUNT(DISTINCT user_id) AS active_users
    FROM cohort_activity
    WHERE month_number >= 0
    GROUP BY cohort_month, month_number
)

, cohort_sizes AS (
    SELECT
        cohort_month,
        COUNT(DISTINCT user_id) AS cohort_size
    FROM user_cohorts
    GROUP BY cohort_month
)

SELECT
    cc.cohort_month,
    cc.month_number,
    cc.active_users,
    cs.cohort_size,
    ROUND(
        cc.active_users::NUMERIC / cs.cohort_size * 100,
        2
    ) AS retention_rate
FROM cohort_counts cc
JOIN cohort_sizes cs
    ON cc.cohort_month = cs.cohort_month
ORDER BY cc.cohort_month, cc.month_number;

