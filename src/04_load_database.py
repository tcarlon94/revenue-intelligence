
from pathlib import Path
import duckdb

# Project paths
PROJECT_ROOT = Path(__file__).resolve().parent.parent
DATA_DIR = PROJECT_ROOT / "data" / "raw"
DB_DIR = PROJECT_ROOT / "database"

DB_DIR.mkdir(exist_ok=True)

DB_PATH = DB_DIR / "revenue_intelligence.duckdb"

# Connect to DuckDB
con = duckdb.connect(str(DB_PATH))

# Create raw schema
con.execute("CREATE SCHEMA IF NOT EXISTS raw")

tables = [
    "sales_pipeline",
    "accounts",
    "products",
    "sales_teams"
]

# Load original CSV files into raw tables
for table in tables:
    file_path = DATA_DIR / f"{table}.csv"

    con.execute(
        f"""
        CREATE OR REPLACE TABLE raw.{table} AS
        SELECT *
        FROM read_csv_auto(?)
        """,
        [str(file_path)]
    )

    count = con.execute(
        f"SELECT COUNT(*) FROM raw.{table}"
    ).fetchone()[0]

    print(f"Loaded raw.{table}: {count:,} rows")

# Create a summary of opportunities by deal stage
result = con.execute("""
    SELECT
        deal_stage,
        COUNT(*) AS opportunities,
        SUM(close_value) AS total_close_value
    FROM raw.sales_pipeline
    GROUP BY deal_stage
    ORDER BY opportunities DESC
""").df()

print(result)

#Close the connection
con.close()

print("\nDatabase created successfully!")
