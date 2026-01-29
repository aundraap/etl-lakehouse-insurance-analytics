import pandas as pd
from pathlib import Path

bronze_path = Path("data/bronze/claims.csv")
silver_path = Path("data/silver/claims_clean.csv")

print("Loading Bronze claims data...")
df = pd.read_csv(bronze_path)
print("Loaded", len(df), "rows.")

# ---------------------------------------------------------
# 1. BASIC CLEANING
# ---------------------------------------------------------

# Trim whitespace from all string columns
df = df.apply(lambda col: col.str.strip() if col.dtype == "object" else col)

# Replace empty strings with None
df = df.replace({"": None})

# ---------------------------------------------------------
# 2. CATEGORICAL STANDARDIZATION
# ---------------------------------------------------------

categorical_cols = [
    "incident_cause",
    "claim_type",
    "claim_status",
    "service_region"
]

for col in categorical_cols:
    df[col] = df[col].fillna("Unknown")

# ---------------------------------------------------------
# 3. NUMERIC CLEANING
# ---------------------------------------------------------

# Clean claim_amount: remove $, commas, convert to float
df["claim_amount"] = (
    df["claim_amount"]
    .str.replace("$", "", regex=False)
    .str.replace(",", "", regex=False)
    .astype(float)
)

# ---------------------------------------------------------
# 4. DATE CLEANING + DERIVED FEATURES
# ---------------------------------------------------------

df["incident_date"] = pd.to_datetime(df["incident_date"])
df["report_date"] = pd.to_datetime(df["report_date"])

# Reporting delay
df["report_delay_days"] = (df["report_date"] - df["incident_date"]).dt.days

# Additional date features
df["incident_year"] = df["incident_date"].dt.year
df["incident_month"] = df["incident_date"].dt.month
df["incident_quarter"] = df["incident_date"].dt.quarter

# ---------------------------------------------------------
# 5. BUSINESS LOGIC FLAGS
# ---------------------------------------------------------

# Late report = more than 7 days
df["is_late_report"] = df["report_delay_days"] > 7

# High-value claim = more than $200k
df["is_high_value"] = df["claim_amount"] > 200000

# Severe weather categories
severe_weather_terms = ["Hail", "Windstorm", "Severe Weather", "Flooding"]
df["is_severe_weather"] = df["incident_cause"].isin(severe_weather_terms)

# ---------------------------------------------------------
# 6. VALIDATION FLAGS
# ---------------------------------------------------------

df["has_valid_policy"] = df["policy_id"].notna()
df["has_valid_adjuster"] = df["adjuster_id"].notna()

# ---------------------------------------------------------
# 7. COLUMN ORDERING + SORTING
# ---------------------------------------------------------

desired_order = [
    "claim_id", "policy_id", "adjuster_id",
    "incident_date", "report_date", "report_delay_days",
    "incident_year", "incident_month", "incident_quarter",
    "incident_cause", "claim_type", "claim_status", "service_region",
    "claim_amount",
    "is_late_report", "is_high_value", "is_severe_weather",
    "has_valid_policy", "has_valid_adjuster"
]

df = df[desired_order]
df = df.sort_values("incident_date")

# ---------------------------------------------------------
# 8. SAVE OUTPUT
# ---------------------------------------------------------

print("Saving to Silver layer...")
df.to_csv(silver_path, index=False)
print("Done.")

