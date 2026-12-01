mock_provider "datadog" {}

variables {
  name               = "tfmod-dev-case"
  locations          = ["aws:us-east-1"]
  request_definition = { method = "GET", url = "https://example.com" }
  assertions         = [{ type = "statusCode", operator = "is", target = "200" }]
  request_headers    = { Authorization = "Bearer {{ API_TOKEN }}" }
}

run "secret_basic" {
  command = plan
  variables {
    secrets            = { API_TOKEN = {} }
    secret_values      = { API_TOKEN = "tfmod-dev-secret-root" }
    secret_name_prefix = "tfmod-dev"
  }
  assert {
    condition     = output.global_variables["API_TOKEN"].name == "TFMOD_DEV_API_TOKEN"
    error_message = "The global variable must use the prefixed name."
  }
  assert {
    condition     = datadog_synthetics_test.this.config_variable[0].name == "API_TOKEN"
    error_message = "The config_variable name must be the short key."
  }
  assert {
    condition     = datadog_synthetics_test.this.config_variable[0].type == "global"
    error_message = "The config_variable type must be global."
  }
}

run "secret_order" {
  command = plan
  variables {
    secrets            = { API_TOKEN = {} }
    secret_values      = { API_TOKEN = "tfmod-dev-secret-root" }
    secret_name_prefix = "tfmod-dev"
    config_variables   = [{ name = "REGION", type = "text" }]
  }
  assert {
    condition     = datadog_synthetics_test.this.config_variable[0].name == "API_TOKEN"
    error_message = "Secret variables must come first."
  }
  assert {
    condition     = datadog_synthetics_test.this.config_variable[1].name == "REGION"
    error_message = "Caller variables must follow secret variables."
  }
}

run "secret_no_prefix" {
  command = plan
  variables {
    secrets       = { API_TOKEN = {} }
    secret_values = { API_TOKEN = "tfmod-dev-secret-root" }
  }
  expect_failures = [var.secret_name_prefix]
}

run "secret_empty_prefix" {
  command = plan
  variables {
    secrets            = { API_TOKEN = {} }
    secret_values      = { API_TOKEN = "tfmod-dev-secret-root" }
    secret_name_prefix = ""
  }
  expect_failures = [var.secret_name_prefix]
}

run "secret_collision" {
  command = plan
  variables {
    secrets            = { API_TOKEN = {} }
    secret_values      = { API_TOKEN = "tfmod-dev-secret-root" }
    secret_name_prefix = "tfmod-dev"
    config_variables   = [{ name = "API_TOKEN", type = "text" }]
  }
  expect_failures = [var.config_variables]
}
