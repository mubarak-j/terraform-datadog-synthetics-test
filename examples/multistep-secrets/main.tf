module "test" {
  source = "../.."

  name      = "${var.prefix}-multistep-secrets"
  subtype   = "multi"
  locations = ["aws:us-east-1"]

  secrets            = { API_TOKEN = {} }
  secret_values      = { API_TOKEN = var.api_token }
  secret_name_prefix = var.prefix

  api_steps = [
    {
      name               = "Get access token"
      request_definition = { method = "POST", url = "https://example.com/token" }
      request_headers    = { Authorization = "Bearer {{ API_TOKEN }}" }
      extracted_values = [{
        name   = "ACCESS_TOKEN"
        type   = "http_body"
        parser = { type = "json_path", value = "$.access_token" }
      }]
    },
    {
      name               = "List orders"
      request_definition = { method = "GET", url = "https://example.com/orders" }
      request_headers    = { Authorization = "Bearer {{ ACCESS_TOKEN }}" }
      assertions         = [{ type = "statusCode", operator = "is", target = "200" }]
    },
  ]
}
