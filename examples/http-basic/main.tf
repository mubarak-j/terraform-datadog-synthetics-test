module "test" {
  source = "../.."

  name      = "${var.prefix}-http-basic"
  locations = ["aws:us-east-1"]

  request_definition = {
    method = "GET"
    url    = "https://example.com"
  }

  assertions = [
    { type = "statusCode", operator = "is", target = "200" },
    { type = "responseTime", operator = "lessThan", target = "2000" },
  ]

  options_list = {
    tick_every = 900
    retry = {
      count    = 1
      interval = 300
    }
  }
}
