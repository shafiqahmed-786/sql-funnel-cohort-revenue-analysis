# SQL-Driven Funnel, Cohort & Revenue Analysis

An end-to-end analytics project demonstrating how raw product data can be transformed into actionable business insights using **SQL, Python, PostgreSQL, and Streamlit**.

---

## 📌 Project Overview

This project simulates a real-world product analytics use case where user behavior data is analyzed to understand:

- User conversion funnel (Signup → Activation → Purchase)
- Revenue performance and trends
- User churn and lifetime value (LTV)
- Cohort-based retention patterns

The final insights are presented through an interactive **Streamlit dashboard**.

---

## 🛠️ Tech Stack

- **Database:** PostgreSQL  
- **Querying:** SQL (CTEs, joins, aggregations, time-based logic)  
- **Analysis & Validation:** Python, Pandas  
- **Visualization:** Streamlit, Matplotlib, Seaborn  

---

## 🧱 Data Model

Tables used in the analysis:

- `users` — signup date, country, device  
- `events` — activation & engagement events  
- `transactions` — purchase dates and revenue  

Data was synthetically generated to reflect realistic product behavior.

---

## 🔄 Funnel Analysis

Defined funnel stages with time constraints:
- **Signup** → user created
- **Activation** → activation event within 7 days
- **Purchase** → transaction within 30 days

Metrics calculated:
- Funnel counts
- Conversion rates
- Drop-off analysis

---

## 💰 Revenue Metrics

Key business KPIs:
- Total revenue
- ARPU (Average Revenue Per User)
- Monthly revenue trends
- Revenue by country and device
- LTV estimation

---

## 📉 Churn & Retention

- Churn defined as 30-day inactivity
- Churn rate and average user lifespan calculated
- **Cohort retention analysis** performed by signup month
- Retention decay visualized using a heatmap

---

## 📊 Dashboard

The Streamlit dashboard presents:
- Funnel KPIs
- Revenue metrics and trends
- Revenue by segment
- Cohort retention heatmap

Run locally:
```bash
streamlit run dashboard/app.py

👤 Author

Shafiq Ahmed Khan