variable "prefix" {
  type        = string
  default     = "example"
  description = "Prefix for the test names and the secure global variable name."
}

variable "orders_client_secret" {
  type        = string
  ephemeral   = true
  sensitive   = true
  description = "Client secret for the orders API. Set it with the TF_VAR_orders_client_secret environment variable."
}
