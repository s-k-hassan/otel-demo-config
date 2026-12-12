resource "datadog_monitor_json" "monitor_json" {
  monitor = file("${path.module}/monitors.json")
}

resource "datadog_monitor" "bookRecommendationComparison" {
  name                   = "High Number of Book Recommendations Compared to Assembly"
  type                   = "log alert"
  query                  = <<EOT
formula("(query1 / (query + query1)) * 100").last("5m") > 60
EOT
  message                = <<EOT
Hi @team-otel-store-team

{{#is_alert}}
There has been a high number of recommendations for Books compared to Assembly from the Ads service. You should check if the system is providing correct ads to users as this is unexpected.
{{/is_alert}}

{{#is_alert_to_warning}}
The Book recommendations compared to Assembly is elevated but reducing.
{{/is_alert_to_warning}}

{{#is_warning}}
The Book recommendations compared to Assembly is elevated but within expected bounds.
{{/is_warning}}

{{#is_alert_recovery}}
The Book recommendations compared to Assembly is back to expected levels
{{/is_alert_recovery}}
EOT
  tags                   = ["service:ad", "env:demo", "team:otel-store-team", "terraform:true"]
  priority               = 4
  draft_status           = "published"
  groupby_simple_monitor = false
  include_tags           = false
  on_missing_data        = "show_no_data"
  renotify_interval      = 30
  renotify_occurrences   = 0
  renotify_statuses      = ["alert", "no data"]
  require_full_window    = false
  monitor_thresholds {
    critical = 60
    warning  = 50
  }
  variables {
    event_query {
      compute {
        aggregation = "count"
        metric      = "@ad.targetedItem"
      }
      data_source = "logs"
      name        = "query1"
      search {
        query = <<EOT
service:ad @ad.targetedItem:books env:demo
EOT
      }
      indexes = ["*"]
    }
    event_query {
      compute {
        aggregation = "count"
        metric      = "@ad.targetedItem"
      }
      data_source = "logs"
      name        = "query"
      search {
        query = <<EOT
service:ad @ad.targetedItem:assembly env:demo
EOT
      }
      indexes = ["*"]
    }
  }
}

resource "datadog_monitor" "frontendProxyChangeInThroughput" {
  name                     = "Service frontend-proxy has an abnormal change in throughput"
  type                     = "query alert"
  query                    = <<EOT
change(avg(last_5m),last_1d):sum:trace.http.server.request.hits{env:demo,service:frontend-proxy,span.kind:server} by {http.status_code}.as_rate() > 1
EOT
  message                  = <<EOT
`frontend-proxy` throughput has deviated compared to the same time period yesterday

@team-otel-store-team
EOT
  tags                     = ["team:otel-store-team", "service:frontend-proxy", "env:demo", "terraform:true"]
  draft_status             = "published"
  escalation_message       = <<EOT

EOT
  notification_preset_name = "show_all"
  require_full_window      = false
  monitor_thresholds {
    critical = 1
    warning  = 0.7
  }
}
