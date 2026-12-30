connection: "bigquery_experiments"

include: "/lookml/views/*.view.lkml"
include: "/lookml/dashboards/*.dashboard.lookml"

datagroup: daily_refresh {
  sql_trigger: SELECT CURRENT_DATE() ;;
  max_cache_age: "24 hours"
}

persist_with: daily_refresh

explore: experiment_users {
  label: "Search ranking A/B test"
  description: "One row per exposed user. Use for conversion and revenue by variant."
  always_filter: {
    filters: [experiment_users.first_exposure_date: "after 2026/11/01"]
  }
}

explore: daily_variant_metrics {
  label: "Daily metrics by variant"
  description: "Leads per session by day. Use to check for novelty effects."
}
