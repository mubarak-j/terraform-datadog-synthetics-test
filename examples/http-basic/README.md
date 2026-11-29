# http-basic

This example creates one HTTP test with a status code check and a response time check. It sets a retry policy and a 15 minute interval.

```bash
cd examples/http-basic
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
| <a name="input_prefix"></a> [prefix](#input\_prefix) | Prefix for the test name. | `string` | `"example"` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_test_id"></a> [test\_id](#output\_test\_id) | ID of the Synthetics test. |
<!-- END_TF_DOCS -->
