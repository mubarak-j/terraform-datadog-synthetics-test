variable "name" {
  type        = string
  description = "Name of the Datadog Synthetics test."
}

variable "type" {
  type        = string
  default     = "api"
  description = "Type of the Synthetics test. Only `api` is supported."

  validation {
    condition     = contains(["api"], var.type)
    error_message = "type must be \"api\"."
  }
}

variable "subtype" {
  type        = string
  default     = null
  description = "Subtype of the API test. If null, the provider uses `http`."

  validation {
    condition     = var.subtype == null || contains(["http", "ssl", "tcp", "dns", "icmp", "udp", "websocket", "grpc", "multi"], coalesce(var.subtype, "http"))
    error_message = "subtype must be null or one of http, ssl, tcp, dns, icmp, udp, websocket, grpc, multi."
  }
}

variable "status" {
  type        = string
  default     = "live"
  description = "Whether the test runs (`live`) or is paused (`paused`)."

  validation {
    condition     = contains(["live", "paused"], var.status)
    error_message = "status must be \"live\" or \"paused\"."
  }
}

variable "locations" {
  type        = list(string)
  description = "Datadog location IDs that run the test, for example `aws:us-east-1`."
}

variable "message" {
  type        = string
  default     = ""
  description = "Notification message for the test."
}

variable "tags" {
  type        = list(string)
  default     = []
  nullable    = false
  description = "Tags to attach to the test."
}

variable "request_definition" {
  type = object({
    body                      = optional(string)
    body_type                 = optional(string)
    call_type                 = optional(string)
    dns_server                = optional(string)
    dns_server_port           = optional(string)
    form                      = optional(map(string))
    host                      = optional(string)
    is_message_base64_encoded = optional(bool)
    mcp_protocol_version      = optional(string)
    message                   = optional(string)
    method                    = optional(string)
    no_saving_response_body   = optional(bool)
    number_of_packets         = optional(number)
    persist_cookies           = optional(bool)
    plain_proto_file          = optional(string)
    port                      = optional(string)
    servername                = optional(string)
    service                   = optional(string)
    should_track_hops         = optional(bool)
    timeout                   = optional(number)
    tool_args                 = optional(string)
    tool_name                 = optional(string)
    url                       = optional(string)
  })
  default     = null
  description = "The request of the test. Required unless `subtype` is `multi`, where it must be null."

  validation {
    condition     = var.subtype == "multi" ? var.request_definition == null : var.request_definition != null
    error_message = "request_definition must be null if subtype is \"multi\" and set otherwise."
  }
}

variable "request_headers" {
  type        = map(string)
  default     = null
  description = "Request header names and values."
}

variable "request_query" {
  type        = map(string)
  default     = null
  description = "Request query argument names and values."
}

variable "request_metadata" {
  type        = map(string)
  default     = null
  description = "Metadata to send with a gRPC request."
}

variable "assertions" {
  type = list(object({
    type     = string
    code     = optional(string)
    operator = optional(string)
    property = optional(string)
    target   = optional(string)
    target_mcp_capabilities = optional(object({
      capabilities = list(string)
    }))
    targetjsonpath = optional(object({
      jsonpath         = string
      operator         = string
      elementsoperator = optional(string)
      targetvalue      = optional(string)
    }))
    targetjsonschema = optional(object({
      jsonschema = string
      metaschema = optional(string)
    }))
    targetxpath = optional(object({
      operator    = string
      xpath       = string
      targetvalue = optional(string)
    }))
    timings_scope = optional(string)
  }))
  default     = []
  nullable    = false
  description = "Assertions the test checks. Must be empty if `subtype` is `multi`."

  validation {
    condition     = var.subtype != "multi" || length(var.assertions) == 0
    error_message = "assertions must be empty if subtype is \"multi\"."
  }
}

variable "config_variables" {
  type = list(object({
    name    = string
    type    = string
    id      = optional(string)
    example = optional(string)
    pattern = optional(string)
    secure  = optional(bool)
  }))
  default     = []
  nullable    = false
  description = "Variables for the test configuration."
}

variable "options_list" {
  type = object({
    accept_self_signed                = optional(bool)
    allow_insecure                    = optional(bool)
    bits_ai_auto_investigate          = optional(bool)
    check_certificate_revocation      = optional(bool)
    disable_aia_intermediate_fetching = optional(bool)
    follow_redirects                  = optional(bool)
    http_version                      = optional(string)
    ignore_certificate_validation     = optional(bool)
    min_failure_duration              = optional(number)
    min_location_failed               = optional(number)
    monitor_name                      = optional(string)
    monitor_priority                  = optional(number)
    tick_every                        = optional(number, 300)
    ci = optional(object({
      execution_rule = optional(string)
    }))
    monitor_options = optional(object({
      escalation_message       = optional(string)
      notification_preset_name = optional(string)
      renotify_interval        = optional(number)
      renotify_occurrences     = optional(number)
    }))
    retry = optional(object({
      count    = optional(number)
      interval = optional(number)
    }))
    scheduling = optional(object({
      timezone = string
      timeframes = list(object({
        day  = number
        from = string
        to   = string
      }))
    }))
  })
  default     = {}
  nullable    = false
  description = "Scheduling and alerting options. `tick_every` defaults to 300 seconds."
}
