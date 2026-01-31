-- =========================================
-- Data Validation Queries
-- =========================================

-- Row count checks
SELECT COUNT(*) AS users_count FROM users;
SELECT COUNT(*) AS events_count FROM events;
SELECT COUNT(*) AS transactions_count FROM transactions;

-- Check event types
SELECT event_type, COUNT(*)
FROM events
GROUP BY event_type;

-- Ensure all events map to valid users
SELECT COUNT(*) AS orphan_events
FROM events e
LEFT JOIN users u ON e.user_id = u.user_id
WHERE u.user_id IS NULL;

-- Ensure all transactions map to valid users
SELECT COUNT(*) AS orphan_transactions
FROM transactions t
LEFT JOIN users u ON t.user_id = u.user_id
WHERE u.user_id IS NULL;
