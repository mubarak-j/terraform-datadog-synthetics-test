locals {
  config_variables = var.config_variables
}

resource "datadog_synthetics_test" "this" {
  name      = var.name
  type      = var.type
  subtype   = var.subtype
  status    = var.status
  locations = var.locations
  message   = var.message
  tags      = var.tags

  request_headers  = var.request_headers
  request_query    = var.request_query
  request_metadata = var.request_metadata

  dynamic "request_definition" {
    for_each = var.request_definition == null ? [] : [var.request_definition]
    content {
      body                      = request_definition.value.body
      body_type                 = request_definition.value.body_type
      call_type                 = request_definition.value.call_type
      dns_server                = request_definition.value.dns_server
      dns_server_port           = request_definition.value.dns_server_port
      form                      = request_definition.value.form
      host                      = request_definition.value.host
      is_message_base64_encoded = request_definition.value.is_message_base64_encoded
      mcp_protocol_version      = request_definition.value.mcp_protocol_version
      message                   = request_definition.value.message
      method                    = request_definition.value.method
      no_saving_response_body   = request_definition.value.no_saving_response_body
      number_of_packets         = request_definition.value.number_of_packets
      persist_cookies           = request_definition.value.persist_cookies
      plain_proto_file          = request_definition.value.plain_proto_file
      port                      = request_definition.value.port
      servername                = request_definition.value.servername
      service                   = request_definition.value.service
      should_track_hops         = request_definition.value.should_track_hops
      timeout                   = request_definition.value.timeout
      tool_args                 = request_definition.value.tool_args
      tool_name                 = request_definition.value.tool_name
      url                       = request_definition.value.url
    }
  }

  dynamic "assertion" {
    for_each = var.assertions
    content {
      type          = assertion.value.type
      code          = assertion.value.code
      operator      = assertion.value.operator
      property      = assertion.value.property
      target        = assertion.value.target
      timings_scope = assertion.value.timings_scope

      dynamic "target_mcp_capabilities" {
        for_each = assertion.value.target_mcp_capabilities == null ? [] : [assertion.value.target_mcp_capabilities]
        content {
          capabilities = target_mcp_capabilities.value.capabilities
        }
      }

      dynamic "targetjsonpath" {
        for_each = assertion.value.targetjsonpath == null ? [] : [assertion.value.targetjsonpath]
        content {
          jsonpath         = targetjsonpath.value.jsonpath
          operator         = targetjsonpath.value.operator
          elementsoperator = targetjsonpath.value.elementsoperator
          targetvalue      = targetjsonpath.value.targetvalue
        }
      }

      dynamic "targetjsonschema" {
        for_each = assertion.value.targetjsonschema == null ? [] : [assertion.value.targetjsonschema]
        content {
          jsonschema = targetjsonschema.value.jsonschema
          metaschema = targetjsonschema.value.metaschema
        }
      }

      dynamic "targetxpath" {
        for_each = assertion.value.targetxpath == null ? [] : [assertion.value.targetxpath]
        content {
          operator    = targetxpath.value.operator
          xpath       = targetxpath.value.xpath
          targetvalue = targetxpath.value.targetvalue
        }
      }
    }
  }

  dynamic "config_variable" {
    for_each = local.config_variables
    content {
      name    = config_variable.value.name
      type    = config_variable.value.type
      id      = config_variable.value.id
      example = config_variable.value.example
      pattern = config_variable.value.pattern
      secure  = config_variable.value.secure
    }
  }

  options_list {
    accept_self_signed                = var.options_list.accept_self_signed
    allow_insecure                    = var.options_list.allow_insecure
    bits_ai_auto_investigate          = var.options_list.bits_ai_auto_investigate
    check_certificate_revocation      = var.options_list.check_certificate_revocation
    disable_aia_intermediate_fetching = var.options_list.disable_aia_intermediate_fetching
    follow_redirects                  = var.options_list.follow_redirects
    http_version                      = var.options_list.http_version
    ignore_certificate_validation     = var.options_list.ignore_certificate_validation
    min_failure_duration              = var.options_list.min_failure_duration
    min_location_failed               = var.options_list.min_location_failed
    monitor_name                      = var.options_list.monitor_name
    monitor_priority                  = var.options_list.monitor_priority
    tick_every                        = var.options_list.tick_every

    dynamic "ci" {
      for_each = var.options_list.ci == null ? [] : [var.options_list.ci]
      content {
        execution_rule = ci.value.execution_rule
      }
    }

    dynamic "monitor_options" {
      for_each = var.options_list.monitor_options == null ? [] : [var.options_list.monitor_options]
      content {
        escalation_message       = monitor_options.value.escalation_message
        notification_preset_name = monitor_options.value.notification_preset_name
        renotify_interval        = monitor_options.value.renotify_interval
        renotify_occurrences     = monitor_options.value.renotify_occurrences
      }
    }

    dynamic "retry" {
      for_each = var.options_list.retry == null ? [] : [var.options_list.retry]
      content {
        count    = retry.value.count
        interval = retry.value.interval
      }
    }

    dynamic "scheduling" {
      for_each = var.options_list.scheduling == null ? [] : [var.options_list.scheduling]
      content {
        timezone = scheduling.value.timezone
        dynamic "timeframes" {
          for_each = scheduling.value.timeframes
          content {
            day  = timeframes.value.day
            from = timeframes.value.from
            to   = timeframes.value.to
          }
        }
      }
    }
  }
}
