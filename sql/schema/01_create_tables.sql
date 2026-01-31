-- =====================================================
-- Schema: Funnel, Cohort & Revenue Analysis
-- Database: PostgreSQL
-- =====================================================

-- Drop tables if they already exist (safe reruns)
DROP TABLE IF EXISTS transactions;
DROP TABLE IF EXISTS events;
DROP TABLE IF EXISTS users;

-- =====================================================
-- USERS TABLE
-- =====================================================
CREATE TABLE users (
    user_id       INT PRIMARY KEY,
    signup_date   DATE NOT NULL,
    country       TEXT NOT NULL,
    device        TEXT NOT NULL
);

-- =====================================================
-- EVENTS TABLE
-- =====================================================
CREATE TABLE events (
    event_id      INT PRIMARY KEY,
    user_id       INT NOT NULL,
    event_type    TEXT NOT NULL,
    event_date    TIMESTAMP NOT NULL,
    CONSTRAINT fk_events_user
        FOREIGN KEY (user_id)
        REFERENCES users(user_id)
);

-- =====================================================
-- TRANSACTIONS TABLE
-- =====================================================
CREATE TABLE transactions (
    transaction_id  INT PRIMARY KEY,
    user_id         INT NOT NULL,
    purchase_date   DATE NOT NULL,
    revenue         NUMERIC(10,2) NOT NULL,
    CONSTRAINT fk_transactions_user
        FOREIGN KEY (user_id)
        REFERENCES users(user_id)
);
