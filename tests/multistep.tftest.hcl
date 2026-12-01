mock_provider "datadog" {}

variables {
  name      = "tfmod-dev-case"
  locations = ["aws:us-east-1"]
}

run "multi_basic" {
  command = plan
  variables {
    subtype = "multi"
    api_steps = [
      {
        name               = "get token"
        request_definition = { method = "GET", url = "https://example.com/token" }
        assertions         = [{ type = "statusCode", operator = "is", target = "200" }]
        extracted_values = [{
          name   = "TOKEN"
          type   = "http_body"
          parser = { type = "json_path", value = "$.token" }
        }]
      },
      {
        name               = "use token"
        request_definition = { method = "GET", url = "https://example.com/orders" }
        request_headers    = { Authorization = "Bearer {{ TOKEN }}" }
      },
    ]
  }
  assert {
    condition     = length(datadog_synthetics_test.this.api_step) == 2
    error_message = "Both steps must reach the provider."
  }
  assert {
    condition     = datadog_synthetics_test.this.api_step[0].extracted_value[0].parser[0].type == "json_path"
    error_message = "The parser type must be json_path."
  }
}

run "multi_wait_subtest" {
  command = plan
  variables {
    subtype = "multi"
    api_steps = [
      { name = "pause", subtype = "wait", value = 5 },
      { name = "sub", subtype = "playSubTest", subtest_public_id = "abc-123-xyz" },
    ]
  }
  assert {
    condition     = datadog_synthetics_test.this.api_step[0].subtype == "wait"
    error_message = "Step 1 must be a wait step."
  }
  assert {
    condition     = datadog_synthetics_test.this.api_step[1].subtype == "playSubTest"
    error_message = "Step 2 must be a playSubTest step."
  }
}

run "multi_step_auth" {
  command = plan
  variables {
    subtype = "multi"
    api_steps = [{
      name               = "oauth"
      request_definition = { method = "GET", url = "https://example.com" }
      request_basicauth = {
        type             = "oauth-client"
        access_token_url = "https://example.com/token"
        client_id        = "id"
        client_secret    = "tfmod-dev-secret-unit"
      }
    }]
  }
  assert {
    condition     = datadog_synthetics_test.this.api_step[0].request_basicauth[0].type == "oauth-client"
    error_message = "The step auth type must be oauth-client."
  }
}

run "multi_no_steps" {
  command = plan
  variables {
    subtype = "multi"
  }
  expect_failures = [var.api_steps]
}

run "steps_on_http" {
  command = plan
  variables {
    subtype            = "http"
    request_definition = { method = "GET", url = "https://example.com" }
    api_steps          = [{ name = "x", request_definition = { url = "https://example.com" } }]
  }
  expect_failures = [var.api_steps]
}

run "multi_step_extras" {
  command = plan
  variables {
    subtype = "multi"
    api_steps = [{
      name               = "upload"
      request_definition = { method = "POST", url = "https://example.com/upload" }
      request_files      = [{ name = "a.txt", size = 5, type = "text/plain", content = "hello" }]
      retry              = { count = 2, interval = 300 }
      request_proxy      = { url = "https://proxy.example.com", headers = { "X-Proxy" = "1" } }
      request_client_certificate = {
        cert = { content = "placeholder-cert", filename = "client.crt" }
        key  = { content = "placeholder-key", filename = "client.key" }
      }
    }]
  }
  assert {
    condition     = datadog_synthetics_test.this.api_step[0].request_file[0].name == "a.txt"
    error_message = "The step file name must reach the provider."
  }
  assert {
    condition     = datadog_synthetics_test.this.api_step[0].retry[0].count == 2 && datadog_synthetics_test.this.api_step[0].retry[0].interval == 300
    error_message = "The step retry must reach the provider."
  }
  assert {
    condition     = datadog_synthetics_test.this.api_step[0].request_proxy[0].url == "https://proxy.example.com"
    error_message = "The step proxy url must reach the provider."
  }
  assert {
    condition     = datadog_synthetics_test.this.api_step[0].request_client_certificate[0].cert[0].filename == "client.crt"
    error_message = "The step certificate filename must reach the provider."
  }
}
