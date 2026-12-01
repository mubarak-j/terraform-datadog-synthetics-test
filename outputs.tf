output "id" {
  value       = datadog_synthetics_test.this.id
  description = "ID of the Synthetics test."
}

output "monitor_id" {
  value       = datadog_synthetics_test.this.monitor_id
  description = "ID of the monitor that Datadog creates for the test."
}

output "global_variables" {
  value       = module.secrets.global_variables
  description = "Global variables the module created from `secrets`, keyed by short name."
}
