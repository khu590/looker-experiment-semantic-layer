- dashboard: experiment_readout
  title: Search ranking A/B test readout
  layout: newspaper
  preferred_viewer: dashboards-next
  filters:
  - name: market
    title: Market
    type: field_filter
    model: experiment
    explore: experiment_users
    field: experiment_users.market
  elements:
  - name: sample_ratio
    title: Users by variant (sample ratio check)
    model: experiment
    explore: experiment_users
    type: looker_column
    fields: [experiment_users.variant, experiment_users.users, experiment_users.share_of_users]
    listen:
      market: experiment_users.market
    row: 0
    col: 0
    width: 8
    height: 6
  - name: conversion
    title: Conversion rate by variant
    model: experiment
    explore: experiment_users
    type: looker_bar
    fields: [experiment_users.variant, experiment_users.conversion_rate]
    listen:
      market: experiment_users.market
    row: 0
    col: 8
    width: 8
    height: 6
  - name: revenue
    title: Revenue per user by variant
    model: experiment
    explore: experiment_users
    type: looker_bar
    fields: [experiment_users.variant, experiment_users.revenue_per_user_eur, experiment_users.avg_pre_revenue_eur]
    listen:
      market: experiment_users.market
    row: 0
    col: 16
    width: 8
    height: 6
  - name: by_market
    title: Conversion by market and variant
    model: experiment
    explore: experiment_users
    type: looker_grid
    fields: [experiment_users.market, experiment_users.variant, experiment_users.users, experiment_users.conversion_rate]
    pivots: [experiment_users.variant]
    row: 6
    col: 0
    width: 12
    height: 8
  - name: novelty
    title: Leads per session by day
    model: experiment
    explore: daily_variant_metrics
    type: looker_line
    fields: [daily_variant_metrics.metric_date, daily_variant_metrics.variant, daily_variant_metrics.leads_per_session]
    pivots: [daily_variant_metrics.variant]
    row: 6
    col: 12
    width: 12
    height: 8
