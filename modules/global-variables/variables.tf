variable "variables" {
  description = "Secure global variables to create, keyed by short name, where each key must be uppercase letters, digits, and underscores. Set `version` to send the secret only when that version changes."
  type = map(object({
    description = optional(string, "")
    tags        = optional(list(string), [])
    version     = optional(string)
  }))
  default  = {}
  nullable = false

  validation {
    condition     = alltrue([for k in keys(var.variables) : can(regex("^[A-Z][A-Z0-9_]*$", k))])
    error_message = "Every key in variables must be uppercase letters, digits, and underscores, and must start with a letter."
  }
}

variable "values" {
  description = "Secret values, keyed exactly like `variables`. Terraform never stores these in state or plan."
  type        = map(string)
  default     = {}
  nullable    = false
  ephemeral   = true
  sensitive   = true

  validation {
    condition     = toset(keys(var.values)) == toset(keys(var.variables))
    error_message = "The keys of values must match the keys of variables exactly."
  }
}

variable "name_prefix" {
  description = "Optional prefix for the Datadog variable names. It is uppercased with runs of other characters turned into one underscore, and its first letter or digit must be a letter."
  type        = string
  default     = null

  validation {
    condition     = var.name_prefix == null || var.name_prefix == "" || can(regex("^[^A-Za-z0-9]*[A-Za-z]", var.name_prefix))
    error_message = "name_prefix must be null, empty, or start with a letter after any leading symbols."
  }
}
