
from pathlib import Path
import duckdb

PROJECT_ROOT = Path(__file__).resolve().parent.parent

DB_PATH = (
    PROJECT_ROOT
    / "database"
    / "revenue_intelligence.duckdb"
)

SQL_PATH = (
    PROJECT_ROOT
    / "sql"
    / "17_review_priority_summary.sql"
)

# Connect to the existing database
con = duckdb.connect(str(DB_PATH), read_only=True)

try:
    # Read SQL query
    query = SQL_PATH.read_text().strip()

    print("Executing:", SQL_PATH.name)

    # Execute SQL
    result = con.execute(query)

    # Display results
    if result is None:
        raise RuntimeError(
            "Query execution returned None. "
            "Verify the SQL file contains a SELECT statement."
        )

    df = result.fetchdf()
    print(df.to_string(index=False))

finally:
    con.close()

