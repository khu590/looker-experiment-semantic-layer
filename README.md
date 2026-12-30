# Looker semantic layer for an A/B test

LookML model, views and a dashboard for the search ranking experiment in
[product-experimentation-analytics](https://github.com/khu590/product-experimentation-analytics).
The data is synthetic.

## What is here

- `lookml/experiment.model.lkml`: connection, datagroup caching, two explores. The user-level explore has an `always_filter` on exposure date so nobody scans the full table by accident.
- `lookml/views/experiment_users.view.lkml`: one row per exposed user. Conversion rate, revenue per user, a pre-period revenue measure to check randomisation, and a percent-of-total measure for the sample ratio.
- `lookml/views/daily_variant_metrics.view.lkml`: leads per session by day, for spotting novelty effects.
- `lookml/dashboards/experiment_readout.dashboard.lookml`: five tiles and a market filter.
- `scripts/validate_lookml.py`: offline checks. Each view has one primary key, every `${ref}` resolves, every explore points at a real view, and every dashboard field, pivot and filter exists.
- `scripts/export_marts.py`: writes the dbt marts to CSV for BigQuery or Looker Studio.

## Ratios are built from sums

`conversion_rate` and `revenue_per_user_eur` are `type: number` measures that divide two aggregates. Averaging a per-row ratio would weight days or segments wrongly.

## Run it

```
pip install -r requirements.txt
python scripts/validate_lookml.py
pytest -q
python scripts/export_marts.py ../product-experimentation-analytics/data/warehouse.duckdb
```

## Running it in Looker

The SQL uses BigQuery syntax. Load the two CSVs from `exports/` into a BigQuery sandbox dataset named `experiments`, add a Looker connection called `bigquery_experiments`, and point a LookML project at this repo. Without a Looker licence, the same CSVs work in Looker Studio (free) to build the dashboard by hand.

## Limits

The validator does not run SQL. Looker's own IDE validator is the full check.
