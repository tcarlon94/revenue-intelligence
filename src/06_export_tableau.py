
from pathlib import Path
import duckdb

# Project paths
PROJECT_ROOT = Path(__file__).resolve().parent.parent
DB_PATH = PROJECT_ROOT / "database" / "revenue_intelligence.duckdb"
OUTPUT_DIR = PROJECT_ROOT / "data" / "processed" / "tableau"

OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

# DuckDB model locations
TABLES = {
    "fact_opportunities": "main.fact_opportunities",
    "dim_products": "main.dim_products",
    "dim_accounts": "main.dim_accounts",
    "dim_sales_reps": "main.dim_sales_reps",
    "mart_rep_performance": "main.mart_rep_performance",
    "mart_opportunity_prioritization":
        "main.mart_opportunity_prioritization",
}

EXPECTED_COUNTS = {
    "fact_opportunities": 8800,
    "dim_products": 7,
    "dim_accounts": 85,
    "dim_sales_reps": 35,
    "mart_opportunity_prioritization": 2089,
}

PRIMARY_KEYS = {
    "fact_opportunities": "opportunity_id",
    "dim_products": "product",
    "dim_accounts": "account",
    "dim_sales_reps": "sales_agent",
    "mart_rep_performance": "sales_agent",
    "mart_opportunity_prioritization": "opportunity_id",
}


def main():
    if not DB_PATH.exists():
        raise FileNotFoundError(
            f"DuckDB database not found: {DB_PATH}"
        )

    con = duckdb.connect(str(DB_PATH), read_only=True)

    try:
        for name, table in TABLES.items():
            # Check source row count and primary key uniqueness
            pk = PRIMARY_KEYS[name]

            rows, unique_keys, null_keys = con.execute(
                f"""
                SELECT
                    COUNT(*),
                    COUNT(DISTINCT {pk}),
                    COUNT(*) FILTER (WHERE {pk} IS NULL)
                FROM {table}
                """
            ).fetchone()

            if rows != unique_keys or null_keys > 0:
                raise ValueError(
                    f"{name} failed primary-key validation"
                )

            if name in EXPECTED_COUNTS:
                if rows != EXPECTED_COUNTS[name]:
                    raise ValueError(
                        f"{name}: expected "
                        f"{EXPECTED_COUNTS[name]} rows, got {rows}"
                    )

            output_file = OUTPUT_DIR / f"{name}.csv"

            # Export directly from DuckDB to CSV
            con.execute(
                f"""
                COPY (
                    SELECT * FROM {table}
                )
                TO '{output_file.as_posix()}'
                (HEADER, DELIMITER ',')
                """
            )

            print(f"Exported {name}: {rows:,} rows")

        print(f"\nAll exports completed: {OUTPUT_DIR}")

    finally:
        con.close()


if __name__ == "__main__":
    main()
