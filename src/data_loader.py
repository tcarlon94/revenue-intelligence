
from pathlib import Path
import pandas as pd

PROJECT_ROOT = Path(__file__).resolve().parent.parent
DATA_DIR = PROJECT_ROOT / "data" / "raw"

def load_data():
    pipeline = pd.read_csv(DATA_DIR / "sales_pipeline.csv")
    accounts = pd.read_csv(DATA_DIR / "accounts.csv")
    products = pd.read_csv(DATA_DIR / "products.csv")
    teams = pd.read_csv(DATA_DIR / "sales_teams.csv")

    return pipeline, accounts, products, teams
