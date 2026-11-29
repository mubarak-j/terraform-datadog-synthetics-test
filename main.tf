module "secrets" {
  source = "./modules/global-variables"

  variables   = var.secrets
  values      = var.secret_values
  name_prefix = var.secret_name_prefix
}

locals {
  secret_config_variables = [
    for c in module.secrets.config_variables : {
      name    = c.name
      type    = c.type
      id      = c.id
      example = null
      pattern = null
      secure  = null
    }
  ]
  config_variables = concat(local.secret_config_variables, var.config_variables)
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

  variables_from_script     = var.variables_from_script
  force_delete_dependencies = var.force_delete_dependencies

  dynamic "request_basicauth" {
    for_each = var.request_basicauth == null ? [] : [var.request_basicauth]
    content {
      access_key               = request_basicauth.value.access_key
      access_token_url         = request_basicauth.value.access_token_url
      add_claims_exp           = request_basicauth.value.add_claims_exp
      add_claims_iat           = request_basicauth.value.add_claims_iat
      algorithm                = request_basicauth.value.algorithm
      audience                 = request_basicauth.value.audience
      client_id                = request_basicauth.value.client_id
      client_secret            = request_basicauth.value.client_secret
      domain                   = request_basicauth.value.domain
      expires_in               = request_basicauth.value.expires_in
      header                   = request_basicauth.value.header
      password                 = request_basicauth.value.password
      payload                  = request_basicauth.value.payload
      region                   = request_basicauth.value.region
      resource                 = request_basicauth.value.resource
      scope                    = request_basicauth.value.scope
      secret                   = request_basicauth.value.secret
      secret_key               = request_basicauth.value.secret_key
      service_name             = request_basicauth.value.service_name
      session_token            = request_basicauth.value.session_token
      token_api_authentication = request_basicauth.value.token_api_authentication
      token_prefix             = request_basicauth.value.token_prefix
      type                     = request_basicauth.value.type
      username                 = request_basicauth.value.username
      workstation              = request_basicauth.value.workstation
    }
  }

  dynamic "request_client_certificate" {
    for_each = var.request_client_certificate == null ? [] : [var.request_client_certificate]
    content {
      cert {
        content  = request_client_certificate.value.cert.content
        filename = request_client_certificate.value.cert.filename
      }
      key {
        content  = request_client_certificate.value.key.content
        filename = request_client_certificate.value.key.filename
      }
    }
  }

  dynamic "request_proxy" {
    for_each = var.request_proxy == null ? [] : [var.request_proxy]
    content {
      url     = request_proxy.value.url
      headers = request_proxy.value.headers
    }
  }

  dynamic "request_file" {
    for_each = var.request_files
    content {
      name               = request_file.value.name
      size               = request_file.value.size
      type               = request_file.value.type
      content            = request_file.value.content
      encoding           = request_file.value.encoding
      original_file_name = request_file.value.original_file_name
    }
  }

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

  dynamic "api_step" {
    for_each = var.api_steps
    content {
      name                         = api_step.value.name
      allow_failure                = api_step.value.allow_failure
      exit_if_succeed              = api_step.value.exit_if_succeed
      extracted_values_from_script = api_step.value.extracted_values_from_script
      is_critical                  = api_step.value.is_critical
      request_headers              = api_step.value.request_headers
      request_metadata             = api_step.value.request_metadata
      request_query                = api_step.value.request_query
      subtest_public_id            = api_step.value.subtest_public_id
      subtype                      = api_step.value.subtype
      value                        = api_step.value.value

      dynamic "assertion" {
        for_each = api_step.value.assertions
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

      dynamic "extracted_value" {
        for_each = api_step.value.extracted_values
        content {
          name   = extracted_value.value.name
          type   = extracted_value.value.type
          field  = extracted_value.value.field
          secure = extracted_value.value.secure

          parser {
            type  = extracted_value.value.parser.type
            value = extracted_value.value.parser.value
          }
        }
      }

      dynamic "request_basicauth" {
        for_each = api_step.value.request_basicauth == null ? [] : [api_step.value.request_basicauth]
        content {
          access_key               = request_basicauth.value.access_key
          access_token_url         = request_basicauth.value.access_token_url
          add_claims_exp           = request_basicauth.value.add_claims_exp
          add_claims_iat           = request_basicauth.value.add_claims_iat
          algorithm                = request_basicauth.value.algorithm
          audience                 = request_basicauth.value.audience
          client_id                = request_basicauth.value.client_id
          client_secret            = request_basicauth.value.client_secret
          domain                   = request_basicauth.value.domain
          expires_in               = request_basicauth.value.expires_in
          header                   = request_basicauth.value.header
          password                 = request_basicauth.value.password
          payload                  = request_basicauth.value.payload
          region                   = request_basicauth.value.region
          resource                 = request_basicauth.value.resource
          scope                    = request_basicauth.value.scope
          secret                   = request_basicauth.value.secret
          secret_key               = request_basicauth.value.secret_key
          service_name             = request_basicauth.value.service_name
          session_token            = request_basicauth.value.session_token
          token_api_authentication = request_basicauth.value.token_api_authentication
          token_prefix             = request_basicauth.value.token_prefix
          type                     = request_basicauth.value.type
          username                 = request_basicauth.value.username
          workstation              = request_basicauth.value.workstation
        }
      }

      dynamic "request_client_certificate" {
        for_each = api_step.value.request_client_certificate == null ? [] : [api_step.value.request_client_certificate]
        content {
          cert {
            content  = request_client_certificate.value.cert.content
            filename = request_client_certificate.value.cert.filename
          }
          key {
            content  = request_client_certificate.value.key.content
            filename = request_client_certificate.value.key.filename
          }
        }
      }

      dynamic "request_definition" {
        for_each = api_step.value.request_definition == null ? [] : [api_step.value.request_definition]
        content {
          accept_self_signed                = request_definition.value.accept_self_signed
          allow_insecure                    = request_definition.value.allow_insecure
          body                              = request_definition.value.body
          body_type                         = request_definition.value.body_type
          call_type                         = request_definition.value.call_type
          check_certificate_revocation      = request_definition.value.check_certificate_revocation
          disable_aia_intermediate_fetching = request_definition.value.disable_aia_intermediate_fetching
          dns_server                        = request_definition.value.dns_server
          dns_server_port                   = request_definition.value.dns_server_port
          follow_redirects                  = request_definition.value.follow_redirects
          form                              = request_definition.value.form
          host                              = request_definition.value.host
          http_version                      = request_definition.value.http_version
          is_message_base64_encoded         = request_definition.value.is_message_base64_encoded
          mcp_protocol_version              = request_definition.value.mcp_protocol_version
          message                           = request_definition.value.message
          method                            = request_definition.value.method
          no_saving_response_body           = request_definition.value.no_saving_response_body
          number_of_packets                 = request_definition.value.number_of_packets
          persist_cookies                   = request_definition.value.persist_cookies
          plain_proto_file                  = request_definition.value.plain_proto_file
          port                              = request_definition.value.port
          servername                        = request_definition.value.servername
          service                           = request_definition.value.service
          should_track_hops                 = request_definition.value.should_track_hops
          timeout                           = request_definition.value.timeout
          tool_args                         = request_definition.value.tool_args
          tool_name                         = request_definition.value.tool_name
          url                               = request_definition.value.url
        }
      }

      dynamic "request_file" {
        for_each = api_step.value.request_files
        content {
          name               = request_file.value.name
          size               = request_file.value.size
          type               = request_file.value.type
          content            = request_file.value.content
          encoding           = request_file.value.encoding
          original_file_name = request_file.value.original_file_name
        }
      }

      dynamic "request_proxy" {
        for_each = api_step.value.request_proxy == null ? [] : [api_step.value.request_proxy]
        content {
          url     = request_proxy.value.url
          headers = request_proxy.value.headers
        }
      }

      dynamic "retry" {
        for_each = api_step.value.retry == null ? [] : [api_step.value.retry]
        content {
          count    = retry.value.count
          interval = retry.value.interval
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
