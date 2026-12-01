output "test_ids" {
  value       = [module.orders_list.id, module.orders_detail.id]
  description = "IDs of the two Synthetics tests that share the global variable."
}
