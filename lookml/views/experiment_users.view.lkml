view: experiment_users {
  sql_table_name: `experiments.fct_experiment_users` ;;

  dimension: user_id {
    primary_key: yes
    type: number
    sql: ${TABLE}.user_id ;;
  }

  dimension: variant {
    type: string
    sql: ${TABLE}.variant ;;
  }

  dimension_group: first_exposure {
    type: time
    timeframes: [date, week, day_of_week]
    datatype: date
    sql: ${TABLE}.first_exposure_date ;;
  }

  dimension: days_since_launch {
    description: "Days between 6 Nov 2026 launch and first exposure."
    type: number
    sql: DATE_DIFF(${TABLE}.first_exposure_date, DATE '2026-11-06', DAY) ;;
  }

  dimension: exposure_week_bucket {
    type: tier
    tiers: [7, 14]
    style: integer
    sql: ${days_since_launch} ;;
  }

  dimension: market {
    type: string
    sql: ${TABLE}.market ;;
  }

  dimension: device {
    type: string
    sql: ${TABLE}.device ;;
  }

  dimension: pre_lead_revenue_eur {
    hidden: yes
    type: number
    sql: ${TABLE}.pre_lead_revenue_eur ;;
  }

  dimension: is_converted {
    type: yesno
    sql: ${TABLE}.converted = 1 ;;
  }

  measure: users {
    type: count
    drill_fields: [user_id, variant, market, device]
  }

  measure: converted_users {
    type: count
    filters: [is_converted: "yes"]
  }

  measure: conversion_rate {
    type: number
    value_format_name: percent_2
    sql: 1.0 * ${converted_users} / NULLIF(${users}, 0) ;;
  }

  measure: total_sessions {
    type: sum
    sql: ${TABLE}.sessions ;;
  }

  measure: total_leads {
    type: sum
    sql: ${TABLE}.leads ;;
  }

  measure: total_lead_revenue_eur {
    type: sum
    value_format_name: eur_0
    sql: ${TABLE}.lead_revenue_eur ;;
  }

  measure: revenue_per_user_eur {
    type: number
    value_format_name: eur
    sql: ${total_lead_revenue_eur} / NULLIF(${users}, 0) ;;
  }

  measure: avg_pre_revenue_eur {
    description: "Pre-period revenue. Should match across variants if randomisation worked."
    type: average
    value_format_name: eur
    sql: ${pre_lead_revenue_eur} ;;
  }

  measure: share_of_users {
    description: "Use with variant to eyeball sample ratio. Expect about 50%."
    type: percent_of_total
    sql: ${users} ;;
  }
}
