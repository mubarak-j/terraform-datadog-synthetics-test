module "test" {
  source = "../.."

  name      = "${var.prefix}-ssl-certificate"
  subtype   = "ssl"
  locations = ["aws:us-east-1"]

  request_definition = {
    host = "example.com"
    port = "443"
  }

  assertions = [
    { type = "certificate", operator = "isInMoreThan", target = "30" },
  ]
}
