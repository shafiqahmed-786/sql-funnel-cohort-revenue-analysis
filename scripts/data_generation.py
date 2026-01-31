# =====================================================
# Data Generation Script
# Project: SQL Funnel, Cohort & Revenue Analysis
# =====================================================

import pandas as pd
import numpy as np
from datetime import timedelta

# -------------------------------
# Reproducibility
# -------------------------------
np.random.seed(42)

# -------------------------------
# Configuration
# -------------------------------
NUM_USERS = 8000
START_DATE = pd.to_datetime("2024-01-01")
END_DATE = pd.to_datetime("2025-12-31")

COUNTRIES = ["India", "US", "UK", "Canada", "Germany"]
DEVICES = ["Mobile", "Desktop", "Tablet"]

# -------------------------------
# STEP 1: Generate USERS table
# -------------------------------
user_ids = np.arange(1, NUM_USERS + 1)

signup_dates = pd.to_datetime(
    np.random.choice(
        pd.date_range(START_DATE, END_DATE),
        size=NUM_USERS
    )
)

users_df = pd.DataFrame({
    "user_id": user_ids,
    "signup_date": signup_dates,
    "country": np.random.choice(COUNTRIES, size=NUM_USERS, p=[0.45, 0.2, 0.15, 0.1, 0.1]),
    "device": np.random.choice(DEVICES, size=NUM_USERS, p=[0.6, 0.3, 0.1])
})

# -------------------------------
# STEP 2: Generate EVENTS table
# Activation = first core event
# -------------------------------
events = []
event_id = 1

for _, row in users_df.iterrows():
    user_id = row["user_id"]
    signup_date = row["signup_date"]

    # Signup event (always exists)
    events.append({
        "event_id": event_id,
        "user_id": user_id,
        "event_type": "signup",
        "event_date": signup_date
    })
    event_id += 1

    # Activation probability (not everyone activates)
    if np.random.rand() < 0.65:  # 65% activation rate
        activation_delay = np.random.randint(1, 8)  # within 7 days
        activation_date = signup_date + timedelta(days=activation_delay)

        events.append({
            "event_id": event_id,
            "user_id": user_id,
            "event_type": "activation",
            "event_date": activation_date
        })
        event_id += 1

        # Extra engagement events (optional)
        extra_events = np.random.randint(0, 4)
        for _ in range(extra_events):
            events.append({
                "event_id": event_id,
                "user_id": user_id,
                "event_type": "engagement",
                "event_date": activation_date + timedelta(days=np.random.randint(1, 30))
            })
            event_id += 1

events_df = pd.DataFrame(events)

# -------------------------------
# STEP 3: Generate TRANSACTIONS table
# Purchase only if activated
# -------------------------------
transactions = []
transaction_id = 1

activated_users = events_df[events_df["event_type"] == "activation"]["user_id"].unique()

for user_id in activated_users:
    # Purchase probability after activation
    if np.random.rand() < 0.45:  # 45% of activated users purchase
        num_purchases = np.random.choice([1, 2, 3], p=[0.7, 0.2, 0.1])

        activation_date = events_df[
            (events_df["user_id"] == user_id) &
            (events_df["event_type"] == "activation")
        ]["event_date"].min()

        for _ in range(num_purchases):
            purchase_delay = np.random.randint(1, 31)  # within 30 days
            purchase_date = activation_date + timedelta(days=purchase_delay)
            revenue = np.random.choice([9.99, 19.99, 29.99])

            transactions.append({
                "transaction_id": transaction_id,
                "user_id": user_id,
                "purchase_date": purchase_date.date(),
                "revenue": revenue
            })
            transaction_id += 1

transactions_df = pd.DataFrame(transactions)

# -------------------------------
# STEP 4: Save to CSV
# -------------------------------
users_df.to_csv("data/raw/users.csv", index=False)
events_df.to_csv("data/raw/events.csv", index=False)
transactions_df.to_csv("data/raw/transactions.csv", index=False)

# -------------------------------
# STEP 5: Basic Validation Prints
# -------------------------------
print("DATA GENERATION COMPLETE")
print("------------------------")
print(f"Users: {users_df.shape[0]}")
print(f"Events: {events_df.shape[0]}")
print(f"Transactions: {transactions_df.shape[0]}")
print("\nActivation Rate:",
      events_df[events_df['event_type'] == 'activation']['user_id'].nunique()
      / users_df.shape[0])

print("Purchase Conversion Rate:",
      transactions_df['user_id'].nunique()
      / events_df[events_df['event_type'] == 'activation']['user_id'].nunique())
