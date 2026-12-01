variable "prefix" {
  type        = string
  default     = "example"
  description = "Prefix for the test name and the secure global variable name."
}

variable "api_token" {
  type        = string
  ephemeral   = true
  sensitive   = true
  description = "API token for the token endpoint. Set it with the TF_VAR_api_token environment variable."
}
