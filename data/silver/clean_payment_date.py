import pandas as pd
from datetime import datetime

# === 1. Load Bronze ===
bronze_path = "data/bronze/payment_date.csv"
df = pd.read_csv(bronze_path)

# === 2. Clean payment_amount ===
df["payment_amount"] = (
    df["payment_amount"]
    .astype(str)
    .str.replace("$", "", regex=False)
    .str.replace(",", "", regex=False)
    .str.strip()
    .astype(float)
)

# === 3. Clean payment_date ===
df["payment_date"] = pd.to_datetime(df["payment_date"], errors="coerce")

# === 4. Normalize payment_method ===
df["payment_method"] = df["payment_method"].fillna("Unknown")

valid_methods = ["ACH", "EFT", "Wire", "Check", "Debit Card"]
df["is_valid_payment_method"] = df["payment_method"].isin(valid_methods)

# === 5. Derived date fields ===
df["payment_year"] = df["payment_date"].dt.year
df["payment_month"] = df["payment_date"].dt.month
df["payment_day"] = df["payment_date"].dt.day

# === 6. Payment status flags ===
df["is_completed_payment"] = df["payment_status"].eq("Completed")

# === 7. High-value payment flag ===
df["is_high_value_payment"] = df["payment_amount"] > 100000

# === 8. Payment age ===
today = pd.Timestamp.today()
df["payment_age_days"] = (today - df["payment_date"]).dt.days

# === 9. Save to Silver ===
silver_path = "data/silver/payments_clean.csv"
df.to_csv(silver_path, index=False)


