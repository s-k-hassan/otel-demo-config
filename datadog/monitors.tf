resource "datadog_monitor_json" "monitor_json" {
  monitor = templatefile("${path.module}/monitors.json.tftpl", {
    envTag                 = var.envTag,
    otel-store-team-handle = local.otel-store-team-handle
  })
}

resource "datadog_monitor" "bookRecommendationComparison" {
  name                   = "High Number of Book Recommendations Compared to Assembly"
  type                   = "log alert"
  query                  = "formula(\"(query1 / (query + query1)) * 100\").last(\"5m\") > 60"
  message                = <<-EOT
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
  tags                   = ["service:ad", "env:${var.envTag}", "team:${local.otel-store-team-handle}", "terraform:true"]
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
        query = "service:ad @ad.targetedItem:books env:${var.envTag}"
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
        query = "service:ad @ad.targetedItem:assembly env:${var.envTag}"
      }
      indexes = ["*"]
    }
  }
}

resource "datadog_monitor" "frontendProxyChangeInThroughput" {
  name                     = "Service frontend-proxy has an abnormal change in throughput"
  type                     = "query alert"
  query                    = "change(avg(last_5m),last_1d):sum:trace.http.server.request.hits{env:${var.envTag},service:frontend-proxy,span.kind:server} by {http.status_code}.as_rate() > 1"
  message                  = <<-EOT
                            `frontend-proxy` throughput has deviated compared to the same time period yesterday

                            @team-otel-store-team
                            EOT
  tags                     = ["team:${local.otel-store-team-handle}", "service:frontend-proxy", "env:${var.envTag}", "terraform:true"]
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
