import pandas as pd
from pathlib import Path

bronze_path = Path("data/bronze/policies.csv")
silver_path = Path("data/silver/policies_clean.csv")

print("Loading Bronze policies data...")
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
    "policy_type",
    "risk_score",
    "policy_status",
    "property_location_type",
    "service_region"
]

for col in categorical_cols:
    df[col] = df[col].fillna("Unknown")

# ---------------------------------------------------------
# 3. NUMERIC CLEANING
# ---------------------------------------------------------

# Clean premium_amount: remove $, commas, convert to float
df["premium_amount"] = (
    df["premium_amount"]
    .str.replace("$", "", regex=False)
    .str.replace(",", "", regex=False)
    .astype(float)
)

# ---------------------------------------------------------
# 4. DATE CLEANING + DERIVED FEATURES
# ---------------------------------------------------------

df["start_date"] = pd.to_datetime(df["start_date"])
df["end_date"] = pd.to_datetime(df["end_date"])

# Policy duration in days
df["policy_duration_days"] = (df["end_date"] - df["start_date"]).dt.days

# Policy duration in years (rounded to 2 decimals)
df["policy_duration_years"] = df["policy_duration_days"] / 365.25

# Additional date features
df["policy_year_start"] = df["start_date"].dt.year
df["policy_year_end"] = df["end_date"].dt.year

# ---------------------------------------------------------
# 5. BUSINESS LOGIC FLAGS
# ---------------------------------------------------------

# Active policy flag
df["is_active_policy"] = df["policy_status"].str.lower() == "active"

# High-risk flag
df["is_high_risk"] = df["risk_score"].isin(["High", "Very High"])

# Long-term policy flag (more than 3 years)
df["is_long_term_policy"] = df["policy_duration_years"] > 3

# ---------------------------------------------------------
# 6. VALIDATION FLAGS
# ---------------------------------------------------------

df["has_valid_policy_type"] = df["policy_type"] != "Unknown"
df["has_valid_location_type"] = df["property_location_type"] != "Unknown"

# ---------------------------------------------------------
# 7. COLUMN ORDERING + SORTING
# ---------------------------------------------------------

desired_order = [
    "policy_id",
    "policy_type", "risk_score", "policy_status",
    "property_location_type", "service_region",
    "start_date", "end_date",
    "policy_duration_days", "policy_duration_years",
    "policy_year_start", "policy_year_end",
    "premium_amount",
    "is_active_policy", "is_high_risk", "is_long_term_policy",
    "has_valid_policy_type", "has_valid_location_type"
]

df = df[desired_order]
df = df.sort_values("start_date")

# ---------------------------------------------------------
# 8. SAVE OUTPUT
# ---------------------------------------------------------

print("Saving to Silver layer...")
df.to_csv(silver_path, index=False)
print("Done.")

