mock_provider "datadog" {}

variables {
  name               = "tfmod-dev-case"
  locations          = ["aws:us-east-1"]
  request_definition = { method = "GET", url = "https://example.com" }
}

run "auth_web" {
  command = plan
  variables {
    request_basicauth = { type = "web", username = "user", password = "placeholder-pass" }
  }
  assert {
    condition     = datadog_synthetics_test.this.request_basicauth[0].type == "web"
    error_message = "request_basicauth type must reach the provider."
  }
  assert {
    condition     = datadog_synthetics_test.this.request_basicauth[0].password == "placeholder-pass"
    error_message = "request_basicauth password must reach the provider."
  }
}

run "auth_sigv4" {
  command = plan
  variables {
    request_basicauth = { type = "sigv4", access_key = "placeholder-ak", secret_key = "placeholder-sk", region = "us-east-1", service_name = "execute-api" }
  }
  assert {
    condition     = datadog_synthetics_test.this.request_basicauth[0].type == "sigv4"
    error_message = "request_basicauth type must reach the provider."
  }
  assert {
    condition     = datadog_synthetics_test.this.request_basicauth[0].access_key == "placeholder-ak"
    error_message = "request_basicauth access_key must reach the provider."
  }
  assert {
    condition     = datadog_synthetics_test.this.request_basicauth[0].secret_key == "placeholder-sk"
    error_message = "request_basicauth secret_key must reach the provider."
  }
}

run "auth_ntlm" {
  command = plan
  variables {
    request_basicauth = { type = "ntlm", username = "user", password = "placeholder-pass", domain = "example", workstation = "ws1" }
  }
  assert {
    condition     = datadog_synthetics_test.this.request_basicauth[0].type == "ntlm"
    error_message = "request_basicauth type must reach the provider."
  }
  assert {
    condition     = datadog_synthetics_test.this.request_basicauth[0].password == "placeholder-pass"
    error_message = "request_basicauth password must reach the provider."
  }
}

run "auth_digest" {
  command = plan
  variables {
    request_basicauth = { type = "digest", username = "user", password = "placeholder-pass" }
  }
  assert {
    condition     = datadog_synthetics_test.this.request_basicauth[0].type == "digest"
    error_message = "request_basicauth type must reach the provider."
  }
  assert {
    condition     = datadog_synthetics_test.this.request_basicauth[0].password == "placeholder-pass"
    error_message = "request_basicauth password must reach the provider."
  }
}

run "auth_oauth_client" {
  command = plan
  variables {
    request_basicauth = { type = "oauth-client", access_token_url = "https://example.com/token", client_id = "id", client_secret = "placeholder-cs", token_api_authentication = "header" }
  }
  assert {
    condition     = datadog_synthetics_test.this.request_basicauth[0].type == "oauth-client"
    error_message = "request_basicauth type must reach the provider."
  }
  assert {
    condition     = datadog_synthetics_test.this.request_basicauth[0].client_secret == "placeholder-cs"
    error_message = "request_basicauth client_secret must reach the provider."
  }
}

run "auth_oauth_rop" {
  command = plan
  variables {
    request_basicauth = { type = "oauth-rop", access_token_url = "https://example.com/token", client_id = "id", client_secret = "placeholder-cs", username = "user", password = "placeholder-pass", token_api_authentication = "body" }
  }
  assert {
    condition     = datadog_synthetics_test.this.request_basicauth[0].type == "oauth-rop"
    error_message = "request_basicauth type must reach the provider."
  }
  assert {
    condition     = datadog_synthetics_test.this.request_basicauth[0].client_secret == "placeholder-cs"
    error_message = "request_basicauth client_secret must reach the provider."
  }
  assert {
    condition     = datadog_synthetics_test.this.request_basicauth[0].password == "placeholder-pass"
    error_message = "request_basicauth password must reach the provider."
  }
}

run "auth_jwt" {
  command = plan
  variables {
    request_basicauth = { type = "jwt", secret = "placeholder-jwt", algorithm = "HS256", payload = "{\"sub\":\"x\"}", add_claims_iat = true }
  }
  assert {
    condition     = datadog_synthetics_test.this.request_basicauth[0].type == "jwt"
    error_message = "request_basicauth type must reach the provider."
  }
  assert {
    condition     = datadog_synthetics_test.this.request_basicauth[0].secret == "placeholder-jwt"
    error_message = "request_basicauth secret must reach the provider."
  }
}

run "cert_proxy_files" {
  command = plan
  variables {
    request_client_certificate = {
      cert = { content = "placeholder-cert", filename = "client.crt" }
      key  = { content = "placeholder-key", filename = "client.key" }
    }
    request_proxy = { url = "https://proxy.example.com", headers = { "X-Proxy" = "1" } }
    request_files = [{ name = "a.txt", size = 5, type = "text/plain", content = "hello" }]
  }
  assert {
    condition     = datadog_synthetics_test.this.request_proxy[0].url == "https://proxy.example.com"
    error_message = "proxy url must reach the provider."
  }
  assert {
    condition     = datadog_synthetics_test.this.request_file[0].name == "a.txt"
    error_message = "file name must reach the provider."
  }
  assert {
    condition     = datadog_synthetics_test.this.request_client_certificate[0].cert[0].filename == "client.crt"
    error_message = "certificate filename must reach the provider."
  }
}
