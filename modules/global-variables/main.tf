locals {
  prefix_core = var.name_prefix == null ? "" : trim(upper(replace(var.name_prefix, "/[^A-Za-z0-9]+/", "_")), "_")
  prefix      = local.prefix_core == "" ? "" : "${local.prefix_core}_"
}

resource "datadog_synthetics_global_variable" "this" {
  for_each = var.variables

  name             = "${local.prefix}${each.key}"
  description      = each.value.description
  tags             = each.value.tags
  secure           = true
  value_wo         = var.values[each.key]
  value_wo_version = coalesce(each.value.version, plantimestamp())
}
