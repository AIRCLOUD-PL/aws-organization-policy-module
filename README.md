<p align="center">
  <a href="https://aircloud.com.pl"><img src=".github/assets/banner.png" alt="AIRCLOUD: DevOps, cloud and AI engineering" width="100%"></a>
</p>

# aws-organization-policy-module

**AWS Organizations policy Terraform module — parameterised, aws 5.x, CI-validated.**

[![CI](https://github.com/AIRCLOUD-PL/aws-organization-policy-module/actions/workflows/ci.yml/badge.svg)](https://github.com/AIRCLOUD-PL/aws-organization-policy-module/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Release](https://img.shields.io/github/v/release/AIRCLOUD-PL/aws-organization-policy-module?sort=semver)](https://github.com/AIRCLOUD-PL/aws-organization-policy-module/releases)

This Terraform module creates AWS Organizations policies — Service Control Policies, Resource Control Policies, Tag Policies, Backup Policies, and AI services opt-out policies — and attaches them to organizational units, accounts, or the organization root.

## Features

- **Policy Creation**: Create any of the 5 AWS Organizations policy types from caller-supplied JSON content
- **Flexible Attachment**: Attach each policy to one or many targets (OUs, accounts, or root) via a simple `target_ids` list
- **Bring Your Own JSON**: The module passes policy content through verbatim (e.g. `jsonencode(...)` or `file(...)`) — no hidden templating
- **Safe Destroy**: Per-policy `skip_destroy` to protect critical guardrails from accidental removal

## Usage

Pin the module to a release tag:

```hcl
module "organization_policies" {
  source = "git::https://github.com/AIRCLOUD-PL/aws-organization-policy-module.git?ref=v1.0.0"

  policies = {
    deny-outside-allowed-regions = {
      target_ids = ["ou-abcd-12345678"]
      content = jsonencode({
        Version = "2012-10-17"
        Statement = [
          {
            Sid       = "DenyOutsideAllowedRegions"
            Effect    = "Deny"
            NotAction = ["iam:*", "organizations:*"]
            Resource  = "*"
            Condition = {
              StringNotEquals = {
                "aws:RequestedRegion" = ["eu-west-1", "eu-central-1"]
              }
            }
          }
        ]
      })
    }
  }
}
```

All inputs and outputs are listed in the generated reference below ([Inputs](#inputs), [Outputs](#outputs)). Worked examples live in [`examples/`](examples/).

## Security Features

- **Explicit Targets Only**: Nothing is attached implicitly — every attachment requires an explicit target ID in `target_ids`
- **Least-Privilege by Design**: Policy JSON is entirely caller-supplied, encouraging narrowly-scoped statements reviewed in the calling module
- **Safe Destroy**: `skip_destroy` lets critical guardrail policies survive a `terraform destroy`
- **No Implicit Scope Expansion**: v1.0.0 only creates and attaches policies — it never creates or modifies OUs, accounts, or the organization itself

## Examples

See the [examples](./examples/) directory for complete usage examples:

- [Basic SCP](./examples/basic-scp/): a single deny-by-region Service Control Policy attached to one OU
- [Complete SCP](./examples/complete-scp/): multiple policies of different types attached to multiple targets

## Contributing

Please read our [contributing guidelines](CONTRIBUTING.md) before submitting pull requests.

## License

This module is licensed under the MIT License. See [LICENSE](LICENSE) for details.

## Reference

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.5.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | ~> 5.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | 5.100.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_organizations_policy.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/organizations_policy) | resource |
| [aws_organizations_policy_attachment.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/organizations_policy_attachment) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_policies"></a> [policies](#input\_policies) | Map of AWS Organizations policies to create and attach, keyed by a logical policy name.<br/><br/>Each object supports:<br/>- `description`  (optional) Human-readable description of the policy.<br/>- `type`          (optional, default "SERVICE\_CONTROL\_POLICY") One of SERVICE\_CONTROL\_POLICY,<br/>                  RESOURCE\_CONTROL\_POLICY, TAG\_POLICY, BACKUP\_POLICY, AISERVICES\_OPT\_OUT\_POLICY.<br/>- `content`       (required) The policy document as a JSON string (e.g. via `jsonencode(...)`<br/>                  or `file(...)` at the call site). This module does not template the policy<br/>                  JSON itself, it only passes it through.<br/>- `target_ids`    (required) List of target IDs (organizational unit IDs, account IDs, or the<br/>                  organization root ID) this policy should be attached to.<br/>- `skip_destroy`  (optional, default false) If true, the policy is not deleted on `terraform destroy`. | <pre>map(object({<br/>    description  = optional(string)<br/>    type         = optional(string, "SERVICE_CONTROL_POLICY")<br/>    content      = string<br/>    target_ids   = list(string)<br/>    skip_destroy = optional(bool, false)<br/>  }))</pre> | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_policy_arns"></a> [policy\_arns](#output\_policy\_arns) | Map of logical policy name to the AWS Organizations policy ARN. |
| <a name="output_policy_ids"></a> [policy\_ids](#output\_policy\_ids) | Map of logical policy name to the AWS Organizations policy ID. |
<!-- END_TF_DOCS -->

---

## Part of the AIRCLOUD Terraform module catalog

Browse all modules with usage snippets in the [module catalog](https://aircloud-pl.github.io/) or on [github.com/AIRCLOUD-PL](https://github.com/AIRCLOUD-PL). Built and maintained by [AIRCLOUD](https://aircloud.com.pl): DevOps, cloud and AI engineering. Need a hand with AWS landing zones or platform engineering? See [aircloud.com.pl/consulting](https://aircloud.com.pl/consulting).
