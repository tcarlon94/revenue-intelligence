from data_loader import load_data

pipeline, accounts, products, teams = load_data()

# Preserve raw data and create a working copy
clean_pipeline = pipeline.copy()

# Standardize the known product naming mismatch
clean_pipeline["product"] = clean_pipeline["product"].replace({
    "GTXPro": "GTX Pro"
})

# Preserve missing account values as null
# Reporting will handle these as "Unknown"

# Validate product relationships after correction
unmatched = (
    set(clean_pipeline["product"].dropna())
    - set(products["product"].dropna())
)

print("Unmatched products:", unmatched)

print("Missing accounts:",
      clean_pipeline["account"].isna().sum())

print("Total opportunities:", len(clean_pipeline))
