import pandas as pd
from pathlib import Path
import re

# -----------------------------
# Lookup tables
# -----------------------------
CERT_LOOKUP = {
    "Senior Adjuster": "Senior Adjuster",
    "Field Specialist": "Field Specialist",
    "Catastrophe Adjuster": "Catastrophe Adjuster",
    "Level 1": "Level 1",
    "Level 2": "Level 2",
    "Level 3": "Level 3",
    "Level 4": "Level 4",
    "Level 5": "Level 5",
    "Level 6": "Level 6",
    "Level 7": "Level 7",
    "Level 8": "Level 8",
    "Level 9": "Level 9",
    "Level 10": "Level 10"
}

ROMAN_MAP = {
    "I": 1,
    "II": 2,
    "III": 3,
    "IV": 4,
    "V": 5,
    "VI": 6,
    "VII": 7,
    "VIII": 8,
    "IX": 9,
    "X": 10
}

def convert_roman_numeral(text):
    if not isinstance(text, str):
        return text

    cleaned = text.strip().title()

    match = re.search(r"\b(I|Ii|Iii|Iv|V|Vi|Vii|Viii|Ix|X)\b", cleaned, flags=re.IGNORECASE)
    if match:
        roman = match.group(0).upper()
        number = ROMAN_MAP.get(roman)
        if number:
            return re.sub(match.group(0), str(number), cleaned, flags=re.IGNORECASE)

    return cleaned


def normalize_certification(text):
    """
    Roman numeral → integer
    Lookup table → standardized label
    Unknown → returned unchanged but flagged
    """
    if not isinstance(text, str):
        return text

    normalized = convert_roman_numeral(text)

    # If it matches lookup, return the canonical version
    if normalized in CERT_LOOKUP:
        return CERT_LOOKUP[normalized]

    # Otherwise return normalized but mark as unknown
    print(f"[WARNING] Unknown certification level encountered: '{text}' → '{normalized}'")
    return normalized


def normalize_region(region):
    """
    Converts Mo-South → MO-South
    """
    if not isinstance(region, str):
        return region

    parts = region.split("-", 1)
    if len(parts) != 2:
        print(f"[WARNING] Unexpected region format: '{region}'")
        return region.title()

    state, area = parts
    return f"{state.upper()}-{area.title()}"


# -----------------------------
# File paths
# -----------------------------
bronze_path = Path("data/bronze/adjusters.csv")
silver_path = Path("data/silver/adjusters_clean.csv")

print("Loading Bronze data...")
df = pd.read_csv(bronze_path, dtype=str)
print("Loaded", len(df), "rows.")

# -----------------------------
# Trim whitespace
# -----------------------------
df = df.apply(lambda col: col.map(lambda x: x.strip() if isinstance(x, str) else x))

# -----------------------------
# Normalize casing
# -----------------------------
df["service_region"] = df["service_region"].apply(normalize_region)
df["adjuster_name"] = df["adjuster_name"].str.title()
df["specialty"] = df["specialty"].str.title()

# -----------------------------
# Certification normalization
# -----------------------------
df["certification_level"] = df["certification_level"].str.title()
df["certification_level"] = df["certification_level"].apply(normalize_certification)

# -----------------------------
# Data validation warnings
# -----------------------------
for idx, row in df.iterrows():
    if pd.isna(row["adjuster_id"]) or row["adjuster_id"] == "":
        print(f"[WARNING] Row {idx}: Missing adjuster_id")

    if pd.isna(row["certification_level"]) or row["certification_level"] == "":
        print(f"[WARNING] Row {idx}: Missing certification_level")

    if not str(row["years_experience"]).isdigit():
        print(f"[WARNING] Row {idx}: Non-numeric years_experience → '{row['years_experience']}'")

# -----------------------------
# Silver v3 Flags
# -----------------------------
df["is_senior_adjuster"] = df["certification_level"].str.contains("Senior", case=False, na=False)
df["is_field_specialist"] = df["certification_level"].str.contains("Field", case=False, na=False)
df["is_high_experience"] = pd.to_numeric(df["years_experience"], errors="coerce").fillna(0) >= 20

# -----------------------------
# Save output
# -----------------------------
print("Saving to Silver layer...")
df.to_csv(silver_path, index=False)
print("Done.")




