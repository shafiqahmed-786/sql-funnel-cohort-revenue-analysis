-- =========================================
-- Revenue Metrics
-- =========================================

-- Total revenue and paying users
SELECT
    COUNT(DISTINCT user_id) AS paying_users,
    ROUND(SUM(revenue), 2) AS total_revenue
FROM transactions;

-- ARPU: Average Revenue Per User
SELECT
    ROUND(SUM(t.revenue) / COUNT(DISTINCT u.user_id), 2) AS arpu
FROM users u
LEFT JOIN transactions t
    ON u.user_id = t.user_id;

-- Monthly revenue trend
SELECT
    DATE_TRUNC('month', purchase_date) AS revenue_month,
    ROUND(SUM(revenue), 2) AS monthly_revenue
FROM transactions
GROUP BY 1
ORDER BY 1;

-- Revenue by country
SELECT
    u.country,
    ROUND(SUM(t.revenue), 2) AS revenue
FROM users u
JOIN transactions t
    ON u.user_id = t.user_id
GROUP BY u.country
ORDER BY revenue DESC;

-- Revenue by device
SELECT
    u.device,
    ROUND(SUM(t.revenue), 2) AS revenue
FROM users u
JOIN transactions t
    ON u.user_id = t.user_id
GROUP BY u.device
ORDER BY revenue DESC;

-- Revenue per user
SELECT
    user_id,
    ROUND(SUM(revenue), 2) AS total_user_revenue
FROM transactions
GROUP BY user_id
ORDER BY total_user_revenue DESC;

-- Average LTV (simple definition)
SELECT
    ROUND(SUM(revenue) / COUNT(DISTINCT user_id), 2) AS avg_ltv
FROM transactions;
