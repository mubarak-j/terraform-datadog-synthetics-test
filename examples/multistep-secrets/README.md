# multistep-secrets

This example creates a multistep test that requests a token and then calls a second endpoint. The API token comes from an ephemeral variable, so set `TF_VAR_api_token` before you run it.

```bash
cd examples/multistep-secrets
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
| <a name="module_test"></a> [test](#module\_test) | ../.. | n/a |

## Resources

No resources.

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_api_token"></a> [api\_token](#input\_api\_token) | API token for the token endpoint. Set it with the TF\_VAR\_api\_token environment variable. | `string` | n/a | yes |
| <a name="input_prefix"></a> [prefix](#input\_prefix) | Prefix for the test name and the secure global variable name. | `string` | `"example"` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_test_id"></a> [test\_id](#output\_test\_id) | ID of the Synthetics test. |
<!-- END_TF_DOCS -->
