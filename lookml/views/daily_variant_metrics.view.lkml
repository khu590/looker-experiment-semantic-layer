view: daily_variant_metrics {
  sql_table_name: `experiments.fct_daily_variant_metrics` ;;

  dimension: pk {
    primary_key: yes
    hidden: yes
    type: string
    sql: CONCAT(CAST(${TABLE}.metric_date AS STRING), ${TABLE}.variant) ;;
  }

  dimension_group: metric {
    type: time
    timeframes: [date, week]
    datatype: date
    sql: ${TABLE}.metric_date ;;
  }

  dimension: variant {
    type: string
    sql: ${TABLE}.variant ;;
  }

  measure: sessions {
    type: sum
    sql: ${TABLE}.sessions ;;
  }

  measure: leads {
    type: sum
    sql: ${TABLE}.leads ;;
  }

  measure: leads_per_session {
    type: number
    value_format_name: decimal_4
    sql: 1.0 * ${leads} / NULLIF(${sessions}, 0) ;;
  }
}
