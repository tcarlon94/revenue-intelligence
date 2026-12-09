from pathlib import Path
import pandas as pd

# Define the project root directory
PROJECT_ROOT = Path(__file__).resolve().parent.parent
DATA_DIR = PROJECT_ROOT / "data" / "raw"

files = [
    "sales_pipeline.csv",
    "accounts.csv",
    "products.csv",
    "sales_teams.csv"
]

# Print basic information about each dataset
for filename in files:
    df = pd.read_csv(DATA_DIR / filename)

    print(f"\n--- {filename} ---")
    print("Shape:", df.shape)
    print("Columns:", df.columns.tolist())
    print("Null counts:")
    print(df.isnull().sum())
    print("Duplicate rows:", df.duplicated().sum())

# Verification of primary keys for each dataset
primary_keys = {
    "sales_pipeline.csv": "opportunity_id",
    "accounts.csv": "account",
    "products.csv": "product",
    "sales_teams.csv": "sales_agent"
}

for filename, pk in primary_keys.items():
    df = pd.read_csv(DATA_DIR / filename)

    print("Primary key verification:")
    print(f"\n--- {filename} ---")
    print(f"Total rows: {len(df)}")
    print(f"Unique keys: {df[pk].nunique()}")
    print(f"Duplicate keys: {df[pk].duplicated().sum()}")
    print(f"Null keys: {df[pk].isna().sum()}")


pipeline = pd.read_csv(DATA_DIR / "sales_pipeline.csv")
accounts = pd.read_csv(DATA_DIR / "accounts.csv")
products = pd.read_csv(DATA_DIR / "products.csv")
teams = pd.read_csv(DATA_DIR / "sales_teams.csv")
# Verification of foreign key relationships
relationships = [
    ("account", accounts, "account"),
    ("product", products, "product"),
    ("sales_agent", teams, "sales_agent")
]

for fk, dimension, pk in relationships:
    unmatched = (
        pipeline[fk].dropna().unique()
    )
    unmatched = set(unmatched) - set(dimension[pk].dropna())
    print("Foreign key verification:")
    print(f"{fk}: {len(unmatched)} unmatched keys")
    print("Examples:", list(unmatched)[:5])
    print("Null foreign keys:", pipeline[fk].isna().sum())

# 1425 null foreign keys in accounts, GTXPro unmatched in products