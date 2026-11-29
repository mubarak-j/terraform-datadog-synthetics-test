module "shared_creds" {
  source = "../../modules/global-variables"

  name_prefix = var.prefix
  variables   = { ORDERS_CLIENT_SECRET = {} }
  values      = { ORDERS_CLIENT_SECRET = var.orders_client_secret }
}

module "orders_list" {
  source = "../.."

  name             = "${var.prefix}-orders-list"
  locations        = ["aws:us-east-1"]
  config_variables = module.shared_creds.config_variables

  request_definition = { method = "GET", url = "https://example.com/orders" }
  request_headers    = { Authorization = "Bearer {{ ORDERS_CLIENT_SECRET }}" }
  assertions         = [{ type = "statusCode", operator = "is", target = "200" }]
}

module "orders_detail" {
  source = "../.."

  name             = "${var.prefix}-orders-detail"
  locations        = ["aws:us-east-1"]
  config_variables = module.shared_creds.config_variables

  request_definition = { method = "GET", url = "https://example.com/orders/1" }
  request_headers    = { Authorization = "Bearer {{ ORDERS_CLIENT_SECRET }}" }
  assertions         = [{ type = "statusCode", operator = "is", target = "200" }]
}
