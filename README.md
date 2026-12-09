# Revenue Intelligence

An end-to-end B2B sales analytics project that turns CRM records into revenue reporting and an actionable pipeline-review workflow using **Python, DuckDB, dbt, SQL, and Tableau**.

**[Explore the Tableau dashboard](https://public.tableau.com:9443/views/RevenueIntelligenceDashboard_17967662023550/ExecutiveRevenueOverview?:showVizHome=no)** · **[Read the executive recommendations](reports/Executive_Recommendations_Formatted.pdf)**

## Business questions

- How does revenue performance vary across products, representatives, regions, and reporting periods?
- Which open opportunities warrant operational review?
- Where does incomplete CRM data limit pipeline visibility?

## Key findings

The analysis covers 8,800 historical CRM opportunities. The following figures were independently recalculated from the existing Tableau CSV exports during portfolio preparation.

| Metric | Result |
| --- | ---: |
| Won revenue | $10,005,534 |
| Won opportunities | 4,238 |
| Closed-deal win rate | 63.15% |
| Open opportunities | 2,089 |
| Open opportunities missing an account | 1,425 (68.2%) |
| Open opportunities flagged for aging review | 1,291 (61.8%) |

Quarter-ending months had an **80.65%** closed-deal win rate, compared with **52.26%** in other months. GTX Pro and GTX Plus Pro contributed approximately **61.4%** of won revenue. These patterns support further investigation of sales practices, product mix, and pipeline hygiene; they do not establish causal drivers or expected revenue uplift.

The executive report proposes pilots for account-data cleanup, aging-opportunity review, quarter-end process analysis, and premium-product qualification.

## Data and analytical approach

Four raw CSV tables describe sales opportunities, accounts, products, and sales teams. The executive report identifies the data as historical and synthetic. Source attribution and redistribution terms should be confirmed with the original dataset provider before redistributing the raw files.

```text
Raw CRM CSVs → Python profiling and loading → DuckDB raw tables
            → dbt staging and marts → validated CSV exports → Tableau
```

- **Data quality:** profile nulls, duplicates, primary keys, and foreign-key coverage. Standardize `GTXPro` to `GTX Pro` in dbt staging while preserving the raw inputs. Missing account associations remain null.
- **Modeling:** build one opportunity fact table, product/account/representative dimensions, a representative-performance mart, and an open-opportunity prioritization mart.
- **Validation:** dbt definitions include uniqueness, non-null, and relationship checks. The Tableau export script checks primary keys and expected row counts before exporting six datasets.
- **Analysis:** SQL explores revenue, product and regional performance, quarter-end timing, sales cycles, pipeline aging, and review priorities.

### Prioritization methodology

Open opportunities are scored as product reference price multiplied by a smoothed historical product win rate. Smoothing adds 100 observations at the overall closed-deal win rate to each product's historical counts.

Engagement age uses an assumed **December 31, 2017** snapshot. Engaging opportunities older than the provisional **138-day** threshold receive `Review Aging`; remaining opportunities with missing accounts receive `Complete Account Data`; others receive `Standard Review`. Aging takes precedence, so these categories are mutually exclusive even though aging and missing-account issues overlap.

The score is an operational review heuristic. It is **not a calibrated probability, revenue forecast, or validated predictive model**. Product reference-price pipeline value is distinct from realized revenue or a negotiated deal amount. The aging threshold is provisional, and the snapshot is historical.

## Repository guide

| Location | Contents |
| --- | --- |
| `src/` | Python profiling, validation, loading, query execution, and Tableau export scripts |
| `sql/` | Exploratory and validation queries |
| `dbt/models/staging/` | Source standardization |
| `dbt/models/marts/` | Fact, dimension, and analytical mart models and tests |
| `data/raw/` | Four original CRM CSV inputs; review attribution before publishing |
| `data/processed/tableau/` | Six existing Tableau CSV exports |
| `reports/` | Executive recommendations in PDF and Word formats |
| `tableau/` | Tableau workbook and packaged workbook |

Local virtual environments, generated dbt artifacts, local profiles, database files, and the unrelated `jaffle_shop/` tutorial project are excluded by `.gitignore`.

## Run locally

The Python scripts use project-relative paths. Existing environments contain pandas 3.0.6 and DuckDB 1.5.6 on Python 3.12. `requirements.txt` records those versions and the required dbt DuckDB adapter. The existing dbt manifest reports version 2.0.8; its original installation method and adapter version were not verified. The full environment installation and rebuild below have not been rerun during portfolio preparation.

From the repository root:

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt

python src/01_profile_data.py
python src/02_validate_data.py
python src/03_clean_data.py
python src/04_load_database.py
```

Ensure `data/raw/` contains `sales_pipeline.csv`, `accounts.csv`, `products.csv`, and `sales_teams.csv`. The cleaning script demonstrates validation on an in-memory copy; persistent product standardization occurs in dbt staging.

Copy the supplied example to a local profile and build the models:

```bash
cp dbt/profiles.example.yml dbt/profiles.yml
cd dbt
dbt debug --profiles-dir .
dbt build --profiles-dir .
cd ..
python src/05_run_queries.py
python src/06_export_tableau.py
```

The example's database path is relative to the `dbt/` working directory. The query runner currently executes `sql/17_review_priority_summary.sql`; change its `SQL_PATH` to run a different analysis. Tableau is installed separately from the Python dependencies. Open the packaged workbook in `tableau/` or connect to the six CSV exports; local connections in the unpackaged workbook may need to be updated.

## Validation status and limitations

Portfolio preparation verified the headline metrics against the existing exports and inspected the SQL implementation. The saved dbt run-results artifact contains five passing tests for the opportunity-prioritization mart; this does not certify a fresh full-project build. The public Tableau link was supplied by the project author, and live workbook availability was not rechecked in this preparation.

The executive PDF documents additional assumptions, overlap between pipeline issues, and proposed evaluation measures. No measured intervention results or revenue-uplift claims are made.
