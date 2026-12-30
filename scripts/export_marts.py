"""Copy the two marts from the experiment project's DuckDB file to CSV.

The CSVs load straight into BigQuery (sandbox is free) for the LookML,
or into Looker Studio as a file upload.
Usage: python scripts/export_marts.py ../product-experimentation-analytics/data/warehouse.duckdb
"""
import sys
from pathlib import Path

import duckdb

out = Path(__file__).resolve().parents[1] / "exports"
out.mkdir(exist_ok=True)
con = duckdb.connect(sys.argv[1], read_only=True)
for table in ["fct_experiment_users", "fct_daily_variant_metrics"]:
    target = out / f"{table}.csv"
    con.execute(f"COPY (SELECT * FROM {table}) TO '{target.as_posix()}' (HEADER)")
    print("wrote", target)
