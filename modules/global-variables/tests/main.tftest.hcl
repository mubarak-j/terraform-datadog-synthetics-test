mock_provider "datadog" {}

variables {
  variables = { API_TOKEN = {} }
  values    = { API_TOKEN = "tfmod-dev-secret-gv" }
}

run "gv_basic" {
  command = plan
  variables {
    name_prefix = "orders-api-prod"
  }
  assert {
    condition     = length(datadog_synthetics_global_variable.this) == 1
    error_message = "expected one variable"
  }
  assert {
    condition     = datadog_synthetics_global_variable.this["API_TOKEN"].name == "ORDERS_API_PROD_API_TOKEN"
    error_message = "bad name"
  }
  assert {
    condition     = datadog_synthetics_global_variable.this["API_TOKEN"].secure
    error_message = "must be secure"
  }
  assert {
    condition     = can(timeadd(datadog_synthetics_global_variable.this["API_TOKEN"].value_wo_version, "0s"))
    error_message = "version must be a timestamp"
  }
}

run "gv_prefix_spaces" {
  command = plan
  variables {
    name_prefix = "Orders API (prod)"
  }
  assert {
    condition     = datadog_synthetics_global_variable.this["API_TOKEN"].name == "ORDERS_API_PROD_API_TOKEN"
    error_message = "bad name"
  }
}

run "gv_prefix_null" {
  command = plan
  assert {
    condition     = datadog_synthetics_global_variable.this["API_TOKEN"].name == "API_TOKEN"
    error_message = "bad name"
  }
}

run "gv_prefix_empty" {
  command = plan
  variables {
    name_prefix = ""
  }
  assert {
    condition     = datadog_synthetics_global_variable.this["API_TOKEN"].name == "API_TOKEN"
    error_message = "bad name"
  }
}

run "gv_version" {
  command = plan
  variables {
    variables = { API_TOKEN = { version = "3" } }
  }
  assert {
    condition     = datadog_synthetics_global_variable.this["API_TOKEN"].value_wo_version == "3"
    error_message = "bad version"
  }
}

run "gv_prefix_dashes" {
  command = plan
  variables {
    name_prefix = "--"
  }
  expect_failures = [var.name_prefix]
}

run "gv_prefix_digit" {
  command = plan
  variables {
    name_prefix = "1abc"
  }
  expect_failures = [var.name_prefix]
}

run "gv_bad_key" {
  command = plan
  variables {
    variables = { api_token = {} }
    values    = { api_token = "tfmod-dev-secret-gv" }
  }
  expect_failures = [var.variables]
}

run "gv_missing_value" {
  command = plan
  variables {
    values = {}
  }
  expect_failures = [var.values]
}

run "gv_extra_value" {
  command = plan
  variables {
    values = { API_TOKEN = "tfmod-dev-secret-gv", OTHER = "tfmod-dev-secret-x" }
  }
  expect_failures = [var.values]
}
