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
  description = "Assertions the test checks. If `subtype` is `multi`, this list must be empty."

  validation {
    condition     = var.subtype != "multi" || length(var.assertions) == 0
    error_message = "assertions must be empty if subtype is \"multi\"."
  }
}

variable "api_steps" {
  type = list(object({
    name                         = string
    allow_failure                = optional(bool)
    exit_if_succeed              = optional(bool)
    extracted_values_from_script = optional(string)
    is_critical                  = optional(bool)
    request_headers              = optional(map(string))
    request_metadata             = optional(map(string))
    request_query                = optional(map(string))
    subtest_public_id            = optional(string)
    subtype                      = optional(string)
    value                        = optional(number)
    assertions = optional(list(object({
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
    })), [])
    extracted_values = optional(list(object({
      name = string
      type = string
      parser = object({
        type  = string
        value = optional(string)
      })
      field  = optional(string)
      secure = optional(bool)
    })), [])
    request_basicauth = optional(object({
      access_key               = optional(string)
      access_token_url         = optional(string)
      add_claims_exp           = optional(bool)
      add_claims_iat           = optional(bool)
      algorithm                = optional(string)
      audience                 = optional(string)
      client_id                = optional(string)
      client_secret            = optional(string)
      domain                   = optional(string)
      expires_in               = optional(number)
      header                   = optional(string)
      password                 = optional(string)
      payload                  = optional(string)
      region                   = optional(string)
      resource                 = optional(string)
      scope                    = optional(string)
      secret                   = optional(string)
      secret_key               = optional(string)
      service_name             = optional(string)
      session_token            = optional(string)
      token_api_authentication = optional(string)
      token_prefix             = optional(string)
      type                     = optional(string)
      username                 = optional(string)
      workstation              = optional(string)
    }))
    request_client_certificate = optional(object({
      cert = object({
        content  = optional(string)
        filename = optional(string)
      })
      key = object({
        content  = optional(string)
        filename = optional(string)
      })
    }))
    request_definition = optional(object({
      accept_self_signed                = optional(bool)
      allow_insecure                    = optional(bool)
      body                              = optional(string)
      body_type                         = optional(string)
      call_type                         = optional(string)
      check_certificate_revocation      = optional(bool)
      disable_aia_intermediate_fetching = optional(bool)
      dns_server                        = optional(string)
      dns_server_port                   = optional(string)
      follow_redirects                  = optional(bool)
      form                              = optional(map(string))
      host                              = optional(string)
      http_version                      = optional(string)
      is_message_base64_encoded         = optional(bool)
      mcp_protocol_version              = optional(string)
      message                           = optional(string)
      method                            = optional(string)
      no_saving_response_body           = optional(bool)
      number_of_packets                 = optional(number)
      persist_cookies                   = optional(bool)
      plain_proto_file                  = optional(string)
      port                              = optional(string)
      servername                        = optional(string)
      service                           = optional(string)
      should_track_hops                 = optional(bool)
      timeout                           = optional(number)
      tool_args                         = optional(string)
      tool_name                         = optional(string)
      url                               = optional(string)
    }))
    request_files = optional(list(object({
      name               = string
      size               = number
      type               = string
      content            = optional(string)
      encoding           = optional(string)
      original_file_name = optional(string)
    })), [])
    request_proxy = optional(object({
      url     = string
      headers = optional(map(string))
    }))
    retry = optional(object({
      count    = optional(number)
      interval = optional(number)
    }))
  }))
  default     = []
  nullable    = false
  description = "Steps of a multistep test. If `subtype` is `multi`, this list must hold at least one step. Otherwise it must be empty."

  validation {
    condition     = var.subtype == "multi" ? length(var.api_steps) > 0 : length(var.api_steps) == 0
    error_message = "api_steps must hold at least one step if subtype is \"multi\" and be empty otherwise."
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
  description = "Extra variables for the test. They come after the variables that the module creates from `secrets`. No name can match a key of `secrets`."

  validation {
    condition     = alltrue([for c in var.config_variables : !contains(keys(var.secrets), c.name)])
    error_message = "No config_variables name can match a key of secrets."
  }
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

variable "request_basicauth" {
  type = object({
    access_key               = optional(string)
    access_token_url         = optional(string)
    add_claims_exp           = optional(bool)
    add_claims_iat           = optional(bool)
    algorithm                = optional(string)
    audience                 = optional(string)
    client_id                = optional(string)
    client_secret            = optional(string)
    domain                   = optional(string)
    expires_in               = optional(number)
    header                   = optional(string)
    password                 = optional(string)
    payload                  = optional(string)
    region                   = optional(string)
    resource                 = optional(string)
    scope                    = optional(string)
    secret                   = optional(string)
    secret_key               = optional(string)
    service_name             = optional(string)
    session_token            = optional(string)
    token_api_authentication = optional(string)
    token_prefix             = optional(string)
    type                     = optional(string)
    username                 = optional(string)
    workstation              = optional(string)
  })
  default     = null
  description = "Authentication for the request. `type` is one of web, sigv4, ntlm, digest, oauth-client, oauth-rop, or jwt. The provider defaults it to web."
}

variable "request_client_certificate" {
  type = object({
    cert = object({
      content  = optional(string)
      filename = optional(string)
    })
    key = object({
      content  = optional(string)
      filename = optional(string)
    })
  })
  default     = null
  description = "Client certificate for the request. The key content reaches Terraform state."
}

variable "request_proxy" {
  type = object({
    url     = string
    headers = optional(map(string))
  })
  default     = null
  description = "Proxy for the request."
}

variable "request_files" {
  type = list(object({
    name               = string
    size               = number
    type               = string
    content            = optional(string)
    encoding           = optional(string)
    original_file_name = optional(string)
  }))
  default     = []
  nullable    = false
  description = "Files to send as part of the request."
}

variable "variables_from_script" {
  type        = string
  default     = null
  description = "JavaScript code that defines variables for an HTTP test."
}

variable "force_delete_dependencies" {
  type        = bool
  default     = null
  description = "If true, Terraform can delete the test even if SLOs or composite monitors reference it."
}

variable "secrets" {
  type = map(object({
    description = optional(string, "")
    tags        = optional(list(string), [])
    version     = optional(string)
  }))
  default     = {}
  nullable    = false
  description = "Secure global variables to create, keyed by short name. Each key becomes a `config_variable` that the test uses as `{{ KEY }}`. If you set `version`, the module sends the secret only when that version changes."
}

variable "secret_values" {
  type        = map(string)
  default     = {}
  nullable    = false
  ephemeral   = true
  sensitive   = true
  description = "Secret values, keyed exactly like `secrets`. Terraform never stores these in state or plan."
}

variable "secret_name_prefix" {
  type        = string
  default     = null
  description = "Prefix for the Datadog global variable names, unique in the org. If `secrets` is not empty, this input is required."

  validation {
    condition     = length(var.secrets) == 0 || (var.secret_name_prefix != null && var.secret_name_prefix != "")
    error_message = "secret_name_prefix must be set and not empty when secrets is not empty."
  }
}
