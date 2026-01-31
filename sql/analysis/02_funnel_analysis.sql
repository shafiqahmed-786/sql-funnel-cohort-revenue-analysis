-- =====================================================
-- Funnel Analysis: Signup → Activation → Purchase
-- =====================================================

WITH signup_users AS (
    SELECT
        u.user_id,
        u.signup_date
    FROM users u
)

, activated_users AS (
    SELECT
        s.user_id,
        MIN(e.event_date) AS activation_date
    FROM signup_users s
    JOIN events e
        ON s.user_id = e.user_id
       AND e.event_type = 'activation'
       AND e.event_date <= s.signup_date + INTERVAL '7 days'
    GROUP BY s.user_id
)

, purchasing_users AS (
    SELECT
        s.user_id,
        MIN(t.purchase_date) AS first_purchase_date
    FROM signup_users s
    JOIN transactions t
        ON s.user_id = t.user_id
       AND t.purchase_date <= s.signup_date + INTERVAL '30 days'
    GROUP BY s.user_id
)

SELECT
    COUNT(DISTINCT s.user_id) AS signup_users,
    COUNT(DISTINCT a.user_id) AS activated_users,
    COUNT(DISTINCT p.user_id) AS purchasing_users
FROM signup_users s
LEFT JOIN activated_users a
    ON s.user_id = a.user_id
LEFT JOIN purchasing_users p
    ON s.user_id = p.user_id;

WITH funnel_counts AS (
    SELECT
        COUNT(DISTINCT s.user_id) AS signup_users,
        COUNT(DISTINCT a.user_id) AS activated_users,
        COUNT(DISTINCT p.user_id) AS purchasing_users
    FROM users s
    LEFT JOIN (
        SELECT DISTINCT user_id
        FROM events
        WHERE event_type = 'activation'
    ) a ON s.user_id = a.user_id
    LEFT JOIN transactions p
        ON s.user_id = p.user_id
)
SELECT
    signup_users,
    activated_users,
    purchasing_users,
    ROUND(activated_users::NUMERIC / signup_users * 100, 2) AS signup_to_activation_rate,
    ROUND(purchasing_users::NUMERIC / activated_users * 100, 2) AS activation_to_purchase_rate,
    ROUND(purchasing_users::NUMERIC / signup_users * 100, 2) AS signup_to_purchase_rate
FROM funnel_counts;

SELECT
    'Signup → Activation' AS funnel_step,
    COUNT(*) FILTER (WHERE a.user_id IS NULL) AS users_dropped
FROM users u
LEFT JOIN events a
    ON u.user_id = a.user_id
   AND a.event_type = 'activation'

UNION ALL

SELECT
    'Activation → Purchase' AS funnel_step,
    COUNT(*) FILTER (WHERE t.user_id IS NULL) AS users_dropped
FROM (
    SELECT DISTINCT user_id
    FROM events
    WHERE event_type = 'activation'
) a
LEFT JOIN transactions t
    ON a.user_id = t.user_id;
