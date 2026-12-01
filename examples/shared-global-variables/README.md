# shared-global-variables

This example creates one secure global variable with the submodule. Two tests then share it through `config_variables`. Set `TF_VAR_orders_client_secret` before you run it.

```bash
cd examples/shared-global-variables
terraform init
terraform plan
```

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.11 |
| <a name="requirement_datadog"></a> [datadog](#requirement\_datadog) | >= 4.26.0 |

## Providers

No providers.

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_orders_detail"></a> [orders\_detail](#module\_orders\_detail) | ../.. | n/a |
| <a name="module_orders_list"></a> [orders\_list](#module\_orders\_list) | ../.. | n/a |
| <a name="module_shared_creds"></a> [shared\_creds](#module\_shared\_creds) | ../../modules/global-variables | n/a |

## Resources

No resources.

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_orders_client_secret"></a> [orders\_client\_secret](#input\_orders\_client\_secret) | Client secret for the orders API. Set it with the TF\_VAR\_orders\_client\_secret environment variable. | `string` | n/a | yes |
| <a name="input_prefix"></a> [prefix](#input\_prefix) | Prefix for the test names and the secure global variable name. | `string` | `"example"` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_test_ids"></a> [test\_ids](#output\_test\_ids) | IDs of the two Synthetics tests that share the global variable. |
<!-- END_TF_DOCS -->
