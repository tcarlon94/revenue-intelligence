from data_loader import load_data

# Load all four datasets
pipeline, accounts, products, teams = load_data()

# Investigate missing account records
missing_accounts = pipeline[pipeline["account"].isna()]

print("Missing accounts by deal stage:")
print(missing_accounts["deal_stage"].value_counts(dropna=False))

print("\nMissing accounts by sales rep:")
print(missing_accounts["sales_agent"].value_counts().head(10))
#Every opportunity with a missing account is still open.


# Investigate unmatched products
gtxpro = pipeline[pipeline["product"] == "GTXPro"]

print("\nNumber of GTXPro opportunities:", len(gtxpro))

print("\nGTXPro opportunity stages:")
print(gtxpro["deal_stage"].value_counts(dropna=False))

print("\nAvailable product names:")
print(products["product"].tolist())
#Most likely due to a typo in the product name, as "GTXPro" is not listed in the products dataset.
