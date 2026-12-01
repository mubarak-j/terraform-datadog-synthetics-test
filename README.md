# terraform-datadog-synthetics-test

This module creates a Datadog Synthetic API test. It can also create the secure global variables that the test needs, and it takes their values from ephemeral inputs. Secrets then stay out of the Terraform plan and state.

## Usage

```hcl
module "test" {
  source  = "mubarak-j/synthetics-test/datadog"
  version = "~> 0.1"

  name      = "example-http-basic"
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
```

## Credentials

The module never reads secrets. You pass values in `secret_values`, and the module creates one secure global variable per key. You have three ways to supply a value, from safest to least safe.

### 1. Ephemeral resource of a secret provider

The secret enters neither the plan nor the state. Each snippet shows the minimum provider version that ships the ephemeral resource.

AWS Secrets Manager (provider `hashicorp/aws` 5.77.0 or later):

```hcl
ephemeral "aws_secretsmanager_secret_version" "api_token" {
  secret_id = "example/api-token"
}

module "test" {
  source  = "mubarak-j/synthetics-test/datadog"
  version = "~> 0.1"
  # ...
  secrets            = { API_TOKEN = {} }
  secret_values      = { API_TOKEN = ephemeral.aws_secretsmanager_secret_version.api_token.secret_string }
  secret_name_prefix = "example"
}
```

HashiCorp Vault (provider `hashicorp/vault` 5.0.0 or later):

```hcl
ephemeral "vault_kv_secret_v2" "api_token" {
  mount = "secret"
  name  = "example/api-token"
}

module "test" {
  source  = "mubarak-j/synthetics-test/datadog"
  version = "~> 0.1"
  # ...
  secrets            = { API_TOKEN = {} }
  secret_values      = { API_TOKEN = ephemeral.vault_kv_secret_v2.api_token.data.token }
  secret_name_prefix = "example"
}
```

Google Secret Manager (provider `hashicorp/google` 7.6.0 or later):

```hcl
ephemeral "google_secret_manager_secret_version" "api_token" {
  project = "example-project"
  secret  = "api-token"
}

module "test" {
  source  = "mubarak-j/synthetics-test/datadog"
  version = "~> 0.1"
  # ...
  secrets            = { API_TOKEN = {} }
  secret_values      = { API_TOKEN = ephemeral.google_secret_manager_secret_version.api_token.secret_data }
  secret_name_prefix = "example"
}
```

Azure Key Vault (provider `hashicorp/azurerm` 4.11.0 or later):

```hcl
ephemeral "azurerm_key_vault_secret" "api_token" {
  name         = "api-token"
  key_vault_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/example/providers/Microsoft.KeyVault/vaults/example"
}

module "test" {
  source  = "mubarak-j/synthetics-test/datadog"
  version = "~> 0.1"
  # ...
  secrets            = { API_TOKEN = {} }
  secret_values      = { API_TOKEN = ephemeral.azurerm_key_vault_secret.api_token.value }
  secret_name_prefix = "example"
}
```

### 2. Ephemeral input variable

Declare an ephemeral variable in your root module. A CI system or secret injector sets it through a `TF_VAR_` environment variable. The secret enters neither the plan nor the state. The [multistep-secrets](examples/multistep-secrets) example uses this path.

```hcl
variable "api_token" {
  type      = string
  ephemeral = true
  sensitive = true
}
```

### 3. Regular data source or plain variable

The module works with these sources. Your state then stores the secret in plain text. If you cannot use path 1 or 2, use this path and protect the state file.

## Secret names

The module builds each global variable name from `secret_name_prefix` and the secret key. It turns letters in the prefix into upper case and replaces each run of other characters with one `_`. It trims leading and trailing `_` and adds one trailing `_`. The first letter or digit of the prefix must be a letter. For example, prefix `example` and key `API_TOKEN` give the Datadog name `EXAMPLE_API_TOKEN`. Your test refers to the short key, such as `{{ API_TOKEN }}`.

Datadog global variable names are unique in the org. If you call the module with `for_each`, each instance needs its own `secret_name_prefix`.

## Secret updates

Datadog never returns a secret value, so the module cannot compare it. If a secret has no `version`, every apply sends the secret again, and every plan shows one update for it. If you set `version`, plans stay clean until you change that value.

```hcl
secrets = { API_TOKEN = { version = "1" } }
```

## Plain values in test fields

If you put a plain value in a test field, that value reaches the state. This includes the `password` of `request_basicauth` and the value of a request header. The example below leaks the password to state.

```hcl
request_basicauth = {
  type     = "web"
  username = "example"
  password = "plain-text-password" # stored in state
}
```

To avoid this, create a secret and refer to it as `{{ KEY }}` in the field.

## Known limits

- If you put a plain value in a test field, that value reaches the state.
- The key content in `request_client_certificate` has no write-only form, so it reaches the state.
- If a secret has no `version`, every plan shows one update for it, because the module sends it again on each apply.

## Examples

- [http-basic](examples/http-basic): a simple HTTP test.
- [ssl-certificate](examples/ssl-certificate): a certificate expiry test.
- [multistep-secrets](examples/multistep-secrets): a multistep test with a secret from an ephemeral variable.
- [shared-global-variables](examples/shared-global-variables): one set of secure variables that several tests share.

## Tests

The unit tests use a mocked provider, so they need no Datadog keys. If you run them, you need Terraform 1.11.4 or later, because older versions make mock providers return no value for write-only arguments.

```bash
terraform init -backend=false
terraform test
terraform -chdir=modules/global-variables init -backend=false
terraform -chdir=modules/global-variables test
```

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.11 |
| <a name="requirement_datadog"></a> [datadog](#requirement\_datadog) | >= 4.26.0 |

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_secrets"></a> [secrets](#module\_secrets) | ./modules/global-variables | n/a |

## Resources

| Name | Type |
|------|------|
| [datadog_synthetics_test.this](https://registry.terraform.io/providers/DataDog/datadog/latest/docs/resources/synthetics_test) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_api_steps"></a> [api\_steps](#input\_api\_steps) | Steps of a multistep test. If `subtype` is `multi`, this list must hold at least one step. Otherwise it must be empty. | <pre>list(object({<br/>    name                         = string<br/>    allow_failure                = optional(bool)<br/>    exit_if_succeed              = optional(bool)<br/>    extracted_values_from_script = optional(string)<br/>    is_critical                  = optional(bool)<br/>    request_headers              = optional(map(string))<br/>    request_metadata             = optional(map(string))<br/>    request_query                = optional(map(string))<br/>    subtest_public_id            = optional(string)<br/>    subtype                      = optional(string)<br/>    value                        = optional(number)<br/>    assertions = optional(list(object({<br/>      type     = string<br/>      code     = optional(string)<br/>      operator = optional(string)<br/>      property = optional(string)<br/>      target   = optional(string)<br/>      target_mcp_capabilities = optional(object({<br/>        capabilities = list(string)<br/>      }))<br/>      targetjsonpath = optional(object({<br/>        jsonpath         = string<br/>        operator         = string<br/>        elementsoperator = optional(string)<br/>        targetvalue      = optional(string)<br/>      }))<br/>      targetjsonschema = optional(object({<br/>        jsonschema = string<br/>        metaschema = optional(string)<br/>      }))<br/>      targetxpath = optional(object({<br/>        operator    = string<br/>        xpath       = string<br/>        targetvalue = optional(string)<br/>      }))<br/>      timings_scope = optional(string)<br/>    })), [])<br/>    extracted_values = optional(list(object({<br/>      name = string<br/>      type = string<br/>      parser = object({<br/>        type  = string<br/>        value = optional(string)<br/>      })<br/>      field  = optional(string)<br/>      secure = optional(bool)<br/>    })), [])<br/>    request_basicauth = optional(object({<br/>      access_key               = optional(string)<br/>      access_token_url         = optional(string)<br/>      add_claims_exp           = optional(bool)<br/>      add_claims_iat           = optional(bool)<br/>      algorithm                = optional(string)<br/>      audience                 = optional(string)<br/>      client_id                = optional(string)<br/>      client_secret            = optional(string)<br/>      domain                   = optional(string)<br/>      expires_in               = optional(number)<br/>      header                   = optional(string)<br/>      password                 = optional(string)<br/>      payload                  = optional(string)<br/>      region                   = optional(string)<br/>      resource                 = optional(string)<br/>      scope                    = optional(string)<br/>      secret                   = optional(string)<br/>      secret_key               = optional(string)<br/>      service_name             = optional(string)<br/>      session_token            = optional(string)<br/>      token_api_authentication = optional(string)<br/>      token_prefix             = optional(string)<br/>      type                     = optional(string)<br/>      username                 = optional(string)<br/>      workstation              = optional(string)<br/>    }))<br/>    request_client_certificate = optional(object({<br/>      cert = object({<br/>        content  = optional(string)<br/>        filename = optional(string)<br/>      })<br/>      key = object({<br/>        content  = optional(string)<br/>        filename = optional(string)<br/>      })<br/>    }))<br/>    request_definition = optional(object({<br/>      accept_self_signed                = optional(bool)<br/>      allow_insecure                    = optional(bool)<br/>      body                              = optional(string)<br/>      body_type                         = optional(string)<br/>      call_type                         = optional(string)<br/>      check_certificate_revocation      = optional(bool)<br/>      disable_aia_intermediate_fetching = optional(bool)<br/>      dns_server                        = optional(string)<br/>      dns_server_port                   = optional(string)<br/>      follow_redirects                  = optional(bool)<br/>      form                              = optional(map(string))<br/>      host                              = optional(string)<br/>      http_version                      = optional(string)<br/>      is_message_base64_encoded         = optional(bool)<br/>      mcp_protocol_version              = optional(string)<br/>      message                           = optional(string)<br/>      method                            = optional(string)<br/>      no_saving_response_body           = optional(bool)<br/>      number_of_packets                 = optional(number)<br/>      persist_cookies                   = optional(bool)<br/>      plain_proto_file                  = optional(string)<br/>      port                              = optional(string)<br/>      servername                        = optional(string)<br/>      service                           = optional(string)<br/>      should_track_hops                 = optional(bool)<br/>      timeout                           = optional(number)<br/>      tool_args                         = optional(string)<br/>      tool_name                         = optional(string)<br/>      url                               = optional(string)<br/>    }))<br/>    request_files = optional(list(object({<br/>      name               = string<br/>      size               = number<br/>      type               = string<br/>      content            = optional(string)<br/>      encoding           = optional(string)<br/>      original_file_name = optional(string)<br/>    })), [])<br/>    request_proxy = optional(object({<br/>      url     = string<br/>      headers = optional(map(string))<br/>    }))<br/>    retry = optional(object({<br/>      count    = optional(number)<br/>      interval = optional(number)<br/>    }))<br/>  }))</pre> | `[]` | no |
| <a name="input_assertions"></a> [assertions](#input\_assertions) | Assertions the test checks. If `subtype` is `multi`, this list must be empty. | <pre>list(object({<br/>    type     = string<br/>    code     = optional(string)<br/>    operator = optional(string)<br/>    property = optional(string)<br/>    target   = optional(string)<br/>    target_mcp_capabilities = optional(object({<br/>      capabilities = list(string)<br/>    }))<br/>    targetjsonpath = optional(object({<br/>      jsonpath         = string<br/>      operator         = string<br/>      elementsoperator = optional(string)<br/>      targetvalue      = optional(string)<br/>    }))<br/>    targetjsonschema = optional(object({<br/>      jsonschema = string<br/>      metaschema = optional(string)<br/>    }))<br/>    targetxpath = optional(object({<br/>      operator    = string<br/>      xpath       = string<br/>      targetvalue = optional(string)<br/>    }))<br/>    timings_scope = optional(string)<br/>  }))</pre> | `[]` | no |
| <a name="input_config_variables"></a> [config\_variables](#input\_config\_variables) | Extra variables for the test. They come after the variables that the module creates from `secrets`. No name can match a key of `secrets`. | <pre>list(object({<br/>    name    = string<br/>    type    = string<br/>    id      = optional(string)<br/>    example = optional(string)<br/>    pattern = optional(string)<br/>    secure  = optional(bool)<br/>  }))</pre> | `[]` | no |
| <a name="input_force_delete_dependencies"></a> [force\_delete\_dependencies](#input\_force\_delete\_dependencies) | If true, Terraform can delete the test even if SLOs or composite monitors reference it. | `bool` | `null` | no |
| <a name="input_locations"></a> [locations](#input\_locations) | Datadog location IDs that run the test, for example `aws:us-east-1`. | `list(string)` | n/a | yes |
| <a name="input_message"></a> [message](#input\_message) | Notification message for the test. | `string` | `""` | no |
| <a name="input_name"></a> [name](#input\_name) | Name of the Datadog Synthetics test. | `string` | n/a | yes |
| <a name="input_options_list"></a> [options\_list](#input\_options\_list) | Scheduling and alerting options. `tick_every` defaults to 300 seconds. | <pre>object({<br/>    accept_self_signed                = optional(bool)<br/>    allow_insecure                    = optional(bool)<br/>    bits_ai_auto_investigate          = optional(bool)<br/>    check_certificate_revocation      = optional(bool)<br/>    disable_aia_intermediate_fetching = optional(bool)<br/>    follow_redirects                  = optional(bool)<br/>    http_version                      = optional(string)<br/>    ignore_certificate_validation     = optional(bool)<br/>    min_failure_duration              = optional(number)<br/>    min_location_failed               = optional(number)<br/>    monitor_name                      = optional(string)<br/>    monitor_priority                  = optional(number)<br/>    tick_every                        = optional(number, 300)<br/>    ci = optional(object({<br/>      execution_rule = optional(string)<br/>    }))<br/>    monitor_options = optional(object({<br/>      escalation_message       = optional(string)<br/>      notification_preset_name = optional(string)<br/>      renotify_interval        = optional(number)<br/>      renotify_occurrences     = optional(number)<br/>    }))<br/>    retry = optional(object({<br/>      count    = optional(number)<br/>      interval = optional(number)<br/>    }))<br/>    scheduling = optional(object({<br/>      timezone = string<br/>      timeframes = list(object({<br/>        day  = number<br/>        from = string<br/>        to   = string<br/>      }))<br/>    }))<br/>  })</pre> | `{}` | no |
| <a name="input_request_basicauth"></a> [request\_basicauth](#input\_request\_basicauth) | Authentication for the request. `type` is one of web, sigv4, ntlm, digest, oauth-client, oauth-rop, or jwt. The provider defaults it to web. | <pre>object({<br/>    access_key               = optional(string)<br/>    access_token_url         = optional(string)<br/>    add_claims_exp           = optional(bool)<br/>    add_claims_iat           = optional(bool)<br/>    algorithm                = optional(string)<br/>    audience                 = optional(string)<br/>    client_id                = optional(string)<br/>    client_secret            = optional(string)<br/>    domain                   = optional(string)<br/>    expires_in               = optional(number)<br/>    header                   = optional(string)<br/>    password                 = optional(string)<br/>    payload                  = optional(string)<br/>    region                   = optional(string)<br/>    resource                 = optional(string)<br/>    scope                    = optional(string)<br/>    secret                   = optional(string)<br/>    secret_key               = optional(string)<br/>    service_name             = optional(string)<br/>    session_token            = optional(string)<br/>    token_api_authentication = optional(string)<br/>    token_prefix             = optional(string)<br/>    type                     = optional(string)<br/>    username                 = optional(string)<br/>    workstation              = optional(string)<br/>  })</pre> | `null` | no |
| <a name="input_request_client_certificate"></a> [request\_client\_certificate](#input\_request\_client\_certificate) | Client certificate for the request. The key content reaches Terraform state. | <pre>object({<br/>    cert = object({<br/>      content  = optional(string)<br/>      filename = optional(string)<br/>    })<br/>    key = object({<br/>      content  = optional(string)<br/>      filename = optional(string)<br/>    })<br/>  })</pre> | `null` | no |
| <a name="input_request_definition"></a> [request\_definition](#input\_request\_definition) | The request of the test. Required unless `subtype` is `multi`, where it must be null. | <pre>object({<br/>    body                      = optional(string)<br/>    body_type                 = optional(string)<br/>    call_type                 = optional(string)<br/>    dns_server                = optional(string)<br/>    dns_server_port           = optional(string)<br/>    form                      = optional(map(string))<br/>    host                      = optional(string)<br/>    is_message_base64_encoded = optional(bool)<br/>    mcp_protocol_version      = optional(string)<br/>    message                   = optional(string)<br/>    method                    = optional(string)<br/>    no_saving_response_body   = optional(bool)<br/>    number_of_packets         = optional(number)<br/>    persist_cookies           = optional(bool)<br/>    plain_proto_file          = optional(string)<br/>    port                      = optional(string)<br/>    servername                = optional(string)<br/>    service                   = optional(string)<br/>    should_track_hops         = optional(bool)<br/>    timeout                   = optional(number)<br/>    tool_args                 = optional(string)<br/>    tool_name                 = optional(string)<br/>    url                       = optional(string)<br/>  })</pre> | `null` | no |
| <a name="input_request_files"></a> [request\_files](#input\_request\_files) | Files to send as part of the request. | <pre>list(object({<br/>    name               = string<br/>    size               = number<br/>    type               = string<br/>    content            = optional(string)<br/>    encoding           = optional(string)<br/>    original_file_name = optional(string)<br/>  }))</pre> | `[]` | no |
| <a name="input_request_headers"></a> [request\_headers](#input\_request\_headers) | Request header names and values. | `map(string)` | `null` | no |
| <a name="input_request_metadata"></a> [request\_metadata](#input\_request\_metadata) | Metadata to send with a gRPC request. | `map(string)` | `null` | no |
| <a name="input_request_proxy"></a> [request\_proxy](#input\_request\_proxy) | Proxy for the request. | <pre>object({<br/>    url     = string<br/>    headers = optional(map(string))<br/>  })</pre> | `null` | no |
| <a name="input_request_query"></a> [request\_query](#input\_request\_query) | Request query argument names and values. | `map(string)` | `null` | no |
| <a name="input_secret_name_prefix"></a> [secret\_name\_prefix](#input\_secret\_name\_prefix) | Prefix for the Datadog global variable names, unique in the org. If `secrets` is not empty, this input is required. | `string` | `null` | no |
| <a name="input_secret_values"></a> [secret\_values](#input\_secret\_values) | Secret values, keyed exactly like `secrets`. Terraform never stores these in state or plan. | `map(string)` | `{}` | no |
| <a name="input_secrets"></a> [secrets](#input\_secrets) | Secure global variables to create, keyed by short name. Each key becomes a `config_variable` that the test uses as `{{ KEY }}`. If you set `version`, the module sends the secret only when that version changes. | <pre>map(object({<br/>    description = optional(string, "")<br/>    tags        = optional(list(string), [])<br/>    version     = optional(string)<br/>  }))</pre> | `{}` | no |
| <a name="input_status"></a> [status](#input\_status) | Whether the test runs (`live`) or is paused (`paused`). | `string` | `"live"` | no |
| <a name="input_subtype"></a> [subtype](#input\_subtype) | Subtype of the API test. If null, the provider uses `http`. | `string` | `null` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags to attach to the test. | `list(string)` | `[]` | no |
| <a name="input_type"></a> [type](#input\_type) | Type of the Synthetics test. Only `api` is supported. | `string` | `"api"` | no |
| <a name="input_variables_from_script"></a> [variables\_from\_script](#input\_variables\_from\_script) | JavaScript code that defines variables for an HTTP test. | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_global_variables"></a> [global\_variables](#output\_global\_variables) | Global variables the module created from `secrets`, keyed by short name. |
| <a name="output_id"></a> [id](#output\_id) | ID of the Synthetics test. |
| <a name="output_monitor_id"></a> [monitor\_id](#output\_monitor\_id) | ID of the monitor that Datadog creates for the test. |
<!-- END_TF_DOCS -->
