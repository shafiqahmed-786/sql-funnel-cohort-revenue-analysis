import streamlit as st
import pandas as pd
from sqlalchemy import create_engine
import matplotlib.pyplot as plt
import seaborn as sns
from sqlalchemy import create_engine

# ----------------------------------------
# Page config
# ----------------------------------------
st.set_page_config(
    page_title="Funnel, Cohort & Revenue Analysis",
    layout="wide"
)

st.title("📊 SQL-Driven Funnel, Cohort & Revenue Analysis")

# ----------------------------------------
# Database connection
# ----------------------------------------
engine = create_engine(
    "postgresql+psycopg2://postgres@127.0.0.1:5432/funnel_analysis",
    connect_args={"password": "Amishkhan@123"}
)

# ----------------------------------------
# Load data
# ----------------------------------------
users = pd.read_sql("SELECT * FROM users", engine)
events = pd.read_sql("SELECT * FROM events", engine)
transactions = pd.read_sql("SELECT * FROM transactions", engine)

events["event_date"] = pd.to_datetime(events["event_date"])
users["signup_date"] = pd.to_datetime(users["signup_date"])
transactions["purchase_date"] = pd.to_datetime(transactions["purchase_date"])

st.header("🔄 Funnel Overview")

signup_users = users["user_id"].nunique()

activation = (
    events[events["event_type"] == "activation"]
    .merge(users, on="user_id")
)
activation["days_to_activation"] = (
    activation["event_date"] - activation["signup_date"]
).dt.days
activated_users = activation[activation["days_to_activation"] <= 7]["user_id"].nunique()

purchase = transactions.merge(users, on="user_id")
purchase["days_to_purchase"] = (
    purchase["purchase_date"] - purchase["signup_date"]
).dt.days
purchasing_users = purchase[purchase["days_to_purchase"] <= 30]["user_id"].nunique()

col1, col2, col3 = st.columns(3)
col1.metric("Signups", signup_users)
col2.metric("Activated Users", activated_users)
col3.metric("Paying Users", purchasing_users)

st.header("💰 Revenue Metrics")

total_revenue = transactions["revenue"].sum()
arpu = total_revenue / signup_users

col1, col2 = st.columns(2)
col1.metric("Total Revenue", f"${total_revenue:,.2f}")
col2.metric("ARPU", f"${arpu:.2f}")

st.subheader("Monthly Revenue Trend")

monthly_revenue = (
    transactions
    .assign(month=lambda x: x["purchase_date"].dt.to_period("M"))
    .groupby("month")["revenue"]
    .sum()
    .reset_index()
)

monthly_revenue["month"] = monthly_revenue["month"].astype(str)

fig, ax = plt.subplots()
ax.plot(monthly_revenue["month"], monthly_revenue["revenue"])
ax.set_xlabel("Month")
ax.set_ylabel("Revenue")
plt.xticks(rotation=45)

st.pyplot(fig)

st.subheader("Revenue by Country")

revenue_country = (
    transactions
    .merge(users, on="user_id")
    .groupby("country")["revenue"]
    .sum()
    .sort_values(ascending=False)
)

st.bar_chart(revenue_country)

st.header("📆 Cohort Retention")

cohort_query = """
WITH user_cohorts AS (
    SELECT user_id, DATE_TRUNC('month', signup_date) AS cohort_month
    FROM users
),
user_activity AS (
    SELECT user_id, DATE_TRUNC('month', event_date) AS activity_month
    FROM events
),
cohort_activity AS (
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
    JOIN user_activity ua ON uc.user_id = ua.user_id
),
cohort_counts AS (
    SELECT cohort_month, month_number, COUNT(DISTINCT user_id) AS users
    FROM cohort_activity
    WHERE month_number >= 0
    GROUP BY cohort_month, month_number
),
cohort_sizes AS (
    SELECT cohort_month, COUNT(DISTINCT user_id) AS cohort_size
    FROM user_cohorts
    GROUP BY cohort_month
)
SELECT
    cc.cohort_month,
    cc.month_number,
    ROUND(cc.users::NUMERIC / cs.cohort_size * 100, 2) AS retention_rate
FROM cohort_counts cc
JOIN cohort_sizes cs ON cc.cohort_month = cs.cohort_month
ORDER BY cc.cohort_month, cc.month_number;
"""

cohort_df = pd.read_sql(cohort_query, engine)

heatmap_df = cohort_df.pivot(
    index="cohort_month",
    columns="month_number",
    values="retention_rate"
)

fig, ax = plt.subplots(figsize=(10, 6))
sns.heatmap(heatmap_df, annot=True, fmt=".1f", cmap="Blues", ax=ax)
ax.set_xlabel("Months Since Signup")
ax.set_ylabel("Cohort Month")

st.pyplot(fig)

