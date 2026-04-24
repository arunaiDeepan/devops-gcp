resource "google_monitoring_uptime_check_config" "health_check" {
  display_name = "${local.name_prefix}-uptime-check"
  timeout      = "10s"
  period       = "60s"

  http_check {
    path         = "/health"
    port         = 80
    use_ssl      = false
    validate_ssl = false
  }

  monitored_resource {
    type = "uptime_url"
    labels = {
      project_id = var.project_id
      host       = google_compute_global_address.lb_ip.address
    }
  }
}

resource "google_monitoring_notification_channel" "email" {
  display_name = "${local.name_prefix}-email"
  type         = "email"

  labels = {
    email_address = var.alert_email
  }
}

resource "google_monitoring_alert_policy" "uptime_failure" {
  display_name = "${local.name_prefix}-uptime-failure"
  combiner     = "OR"

  conditions {
    display_name = "Uptime check failed twice"

    condition_threshold {
      filter          = "metric.type=\"monitoring.googleapis.com/uptime_check/check_passed\" AND resource.type=\"uptime_url\" AND metric.label.\"check_id\"=\"${google_monitoring_uptime_check_config.health_check.uptime_check_id}\""
      comparison      = "COMPARISON_LT"
      threshold_value = 1
      duration        = "120s"

      aggregations {
        alignment_period   = "60s"
        per_series_aligner = "ALIGN_NEXT_OLDER"
      }

      trigger {
        count = 1
      }
    }
  }

  notification_channels = [google_monitoring_notification_channel.email.id]
}

# -----------------------------------------------------------------------------
# MongoDB VM Monitoring (metrics from Cloud Ops Agent)
# -----------------------------------------------------------------------------

# Alert: MongoDB VM CPU > 80% for 5 minutes
resource "google_monitoring_alert_policy" "mongo_cpu_high" {
  display_name = "${local.name_prefix}-mongo-cpu-high"
  combiner     = "OR"

  conditions {
    display_name = "MongoDB VM CPU > 80%"

    condition_threshold {
      filter          = "metric.type=\"compute.googleapis.com/instance/cpu/utilization\" AND resource.type=\"gce_instance\" AND resource.label.\"instance_id\"=\"${google_compute_instance.mongo_vm.instance_id}\""
      comparison      = "COMPARISON_GT"
      threshold_value = 0.8
      duration        = "300s"

      aggregations {
        alignment_period   = "60s"
        per_series_aligner = "ALIGN_MEAN"
      }

      trigger {
        count = 1
      }
    }
  }

  notification_channels = [google_monitoring_notification_channel.email.id]
}

# Alert: MongoDB VM disk usage > 85%
resource "google_monitoring_alert_policy" "mongo_disk_high" {
  display_name = "${local.name_prefix}-mongo-disk-high"
  combiner     = "OR"

  conditions {
    display_name = "MongoDB VM disk usage > 85%"

    condition_threshold {
      filter          = "metric.type=\"agent.googleapis.com/disk/percent_used\" AND resource.type=\"gce_instance\" AND resource.label.\"instance_id\"=\"${google_compute_instance.mongo_vm.instance_id}\" AND metric.label.\"state\"=\"used\""
      comparison      = "COMPARISON_GT"
      threshold_value = 85
      duration        = "300s"

      aggregations {
        alignment_period   = "60s"
        per_series_aligner = "ALIGN_MEAN"
      }

      trigger {
        count = 1
      }
    }
  }

  notification_channels = [google_monitoring_notification_channel.email.id]
}

# Alert: MongoDB VM memory usage > 90%
resource "google_monitoring_alert_policy" "mongo_memory_high" {
  display_name = "${local.name_prefix}-mongo-memory-high"
  combiner     = "OR"

  conditions {
    display_name = "MongoDB VM memory > 90%"

    condition_threshold {
      filter          = "metric.type=\"agent.googleapis.com/memory/percent_used\" AND resource.type=\"gce_instance\" AND resource.label.\"instance_id\"=\"${google_compute_instance.mongo_vm.instance_id}\" AND metric.label.\"state\"=\"used\""
      comparison      = "COMPARISON_GT"
      threshold_value = 90
      duration        = "300s"

      aggregations {
        alignment_period   = "60s"
        per_series_aligner = "ALIGN_MEAN"
      }

      trigger {
        count = 1
      }
    }
  }

  notification_channels = [google_monitoring_notification_channel.email.id]
}

resource "google_logging_metric" "sync_service_5xx_rate" {
  name   = "sync_service_5xx_rate"
  filter = "resource.type=\"cloud_run_revision\" AND http_request.status>=500"

  metric_descriptor {
    metric_kind = "DELTA"
    value_type  = "INT64"
    unit        = "1"
  }
}

resource "google_monitoring_alert_policy" "high_5xx" {
  display_name = "${local.name_prefix}-5xx-alert"
  combiner     = "OR"

  conditions {
    display_name = "5xx errors > 5 in 5m"

    condition_threshold {
      filter          = "metric.type=\"logging.googleapis.com/user/${google_logging_metric.sync_service_5xx_rate.name}\" AND resource.type=\"cloud_run_revision\""
      comparison      = "COMPARISON_GT"
      threshold_value = 5
      duration        = "300s"

      aggregations {
        alignment_period     = "300s"
        per_series_aligner   = "ALIGN_SUM"
        cross_series_reducer = "REDUCE_SUM"
      }

      trigger {
        count = 1
      }
    }
  }

  notification_channels = [google_monitoring_notification_channel.email.id]
}
