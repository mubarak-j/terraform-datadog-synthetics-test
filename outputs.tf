output "id" {
  value       = datadog_synthetics_test.this.id
  description = "ID of the Synthetics test."
}

output "monitor_id" {
  value       = datadog_synthetics_test.this.monitor_id
  description = "ID of the monitor that Datadog creates for the test."
}
