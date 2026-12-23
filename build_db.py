import sqlite3
from pathlib import Path
import pandas as pd

data_dir = Path("data")
conn = sqlite3.connect("olist.db")

csv_files = sorted(data_dir.glob("*.csv"))
if not csv_files:
    print("Error: no CSV files found in data/")
else:
    for csv_file in csv_files:
        table_name = csv_file.stem.replace("olist_", "").replace("_dataset", "")
        df = pd.read_csv(csv_file)
        df.to_sql(table_name, conn, if_exists="replace", index=False)
        print(f"OK: {table_name} ({len(df):,} rows)")

conn.close()
print("Done! olist.db created.")
