output "global_variables" {
  description = "Created global variables, keyed by short name, with their Datadog name and id."
  value       = { for k, v in datadog_synthetics_global_variable.this : k => { name = v.name, id = v.id } }
}

output "config_variables" {
  description = "Entries for a synthetics test config_variable block. Each uses the short key as its name."
  value       = [for k, v in datadog_synthetics_global_variable.this : { type = "global", name = k, id = v.id }]
}
