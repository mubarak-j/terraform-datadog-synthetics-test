# global-variables

This submodule creates Datadog secure global variables from ephemeral values. If several tests share the same secrets, use it. It returns `config_variables`, which you pass to the root module.

```bash
terraform init
terraform validate
```

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.11 |
| <a name="requirement_datadog"></a> [datadog](#requirement\_datadog) | >= 4.26.0 |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [datadog_synthetics_global_variable.this](https://registry.terraform.io/providers/DataDog/datadog/latest/docs/resources/synthetics_global_variable) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Optional prefix for the Datadog variable names. The module uppercases it and turns each run of other characters into one `_`. Its first letter or digit must be a letter. | `string` | `null` | no |
| <a name="input_values"></a> [values](#input\_values) | Secret values, keyed exactly like `variables`. Terraform never stores these in state or plan. | `map(string)` | `{}` | no |
| <a name="input_variables"></a> [variables](#input\_variables) | Secure global variables to create, keyed by short name. Each key must use only uppercase letters, digits, and `_`. If you set `version`, the module sends the secret only when that version changes. | <pre>map(object({<br/>    description = optional(string, "")<br/>    tags        = optional(list(string), [])<br/>    version     = optional(string)<br/>  }))</pre> | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_config_variables"></a> [config\_variables](#output\_config\_variables) | Entries for a synthetics test config\_variable block. Each uses the short key as its name. |
| <a name="output_global_variables"></a> [global\_variables](#output\_global\_variables) | Created global variables, keyed by short name, with their Datadog name and id. |
<!-- END_TF_DOCS -->
