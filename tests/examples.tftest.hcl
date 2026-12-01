mock_provider "datadog" {}

run "shared_example" {
  command = plan
  module {
    source = "./examples/shared-global-variables"
  }
  variables {
    prefix               = "tfmod-dev"
    orders_client_secret = "tfmod-dev-secret-shared"
  }
  assert {
    condition     = length(module.shared_creds.global_variables) == 1
    error_message = "The shared module must create one global variable."
  }
  assert {
    condition     = module.shared_creds.config_variables[0].name == "ORDERS_CLIENT_SECRET"
    error_message = "The config variable must use the short key name."
  }
}
