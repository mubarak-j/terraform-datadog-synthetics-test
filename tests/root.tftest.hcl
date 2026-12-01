mock_provider "datadog" {}

variables {
  name      = "tfmod-dev-case"
  locations = ["aws:us-east-1"]
}

run "root_http" {
  command = plan
  variables {
    request_definition = { method = "GET", url = "https://example.com" }
    assertions         = [{ type = "statusCode", operator = "is", target = "200" }]
  }
  assert {
    condition     = datadog_synthetics_test.this.request_definition[0].url == "https://example.com"
    error_message = "url must reach the provider."
  }
  assert {
    condition     = datadog_synthetics_test.this.options_list[0].tick_every == 300
    error_message = "tick_every must default to 300."
  }
}

run "root_ssl" {
  command = plan
  variables {
    subtype            = "ssl"
    request_definition = { host = "example.com", port = "443" }
    assertions         = [{ type = "certificate", operator = "isInMoreThan", target = "30" }]
  }
  assert {
    condition     = datadog_synthetics_test.this.subtype == "ssl"
    error_message = "subtype must be ssl."
  }
  assert {
    condition     = datadog_synthetics_test.this.request_definition[0].port == "443"
    error_message = "port must be 443."
  }
}

run "root_jsonschema" {
  command = plan
  variables {
    request_definition = { method = "GET", url = "https://example.com" }
    assertions = [{
      type             = "body"
      operator         = "validatesJSONSchema"
      targetjsonschema = { jsonschema = "{}" }
    }]
  }
  assert {
    condition     = datadog_synthetics_test.this.assertion[0].targetjsonschema[0].metaschema == null || datadog_synthetics_test.this.assertion[0].targetjsonschema[0].metaschema == "draft-07"
    error_message = "metaschema must be null (mock) or draft-07 (real provider)."
  }
}

run "root_nulls" {
  command = plan
  variables {
    request_definition = { method = "GET", url = "https://example.com" }
    assertions         = null
    options_list       = null
    tags               = null
    config_variables   = null
  }
  assert {
    condition     = datadog_synthetics_test.this.options_list[0].tick_every == 300
    error_message = "tick_every must default to 300."
  }
}

run "root_no_request" {
  command = plan
  variables {
    subtype = "http"
  }
  expect_failures = [var.request_definition]
}

run "root_bad_subtype" {
  command = plan
  variables {
    subtype            = "soap"
    request_definition = { host = "example.com" }
  }
  expect_failures = [var.subtype]
}

run "root_bad_type" {
  command = plan
  variables {
    type               = "browser"
    request_definition = { host = "example.com" }
  }
  expect_failures = [var.type]
}

run "root_multi_assertions" {
  command = plan
  variables {
    subtype    = "multi"
    assertions = [{ type = "statusCode", operator = "is", target = "200" }]
    api_steps  = [{ name = "s", request_definition = { url = "https://example.com" } }]
  }
  expect_failures = [var.assertions]
}

run "root_null_maps" {
  command = plan
  variables {
    request_definition = { method = "GET", url = "https://example.com" }
  }
  assert {
    condition     = datadog_synthetics_test.this.request_headers == null
    error_message = "request_headers must reach the provider as null."
  }
  assert {
    condition     = datadog_synthetics_test.this.request_query == null
    error_message = "request_query must reach the provider as null."
  }
  assert {
    condition     = datadog_synthetics_test.this.request_metadata == null
    error_message = "request_metadata must reach the provider as null."
  }
}

run "root_config_retry_scheduling" {
  command = plan
  variables {
    request_definition = { method = "GET", url = "https://example.com" }
    config_variables   = [{ name = "REGION", type = "text", example = "us", pattern = "us" }]
    options_list = {
      retry = { count = 2, interval = 300 }
      scheduling = {
        timezone   = "America/New_York"
        timeframes = [{ day = 1, from = "07:00", to = "16:00" }]
      }
    }
  }
  assert {
    condition     = datadog_synthetics_test.this.config_variable[0].name == "REGION" && datadog_synthetics_test.this.config_variable[0].type == "text" && datadog_synthetics_test.this.config_variable[0].pattern == "us"
    error_message = "config_variables must reach the provider."
  }
  assert {
    condition     = datadog_synthetics_test.this.options_list[0].retry[0].count == 2 && datadog_synthetics_test.this.options_list[0].retry[0].interval == 300
    error_message = "options_list.retry must reach the provider."
  }
  assert {
    condition     = datadog_synthetics_test.this.options_list[0].scheduling[0].timezone == "America/New_York"
    error_message = "options_list.scheduling timezone must reach the provider."
  }
  assert {
    condition     = one([for t in datadog_synthetics_test.this.options_list[0].scheduling[0].timeframes : t.from]) == "07:00"
    error_message = "options_list.scheduling timeframes must reach the provider."
  }
}
