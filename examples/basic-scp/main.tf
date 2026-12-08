# Basic example: a single "deny outside allowed regions" SCP attached to one OU.

terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

locals {
  allowed_regions = ["eu-west-1", "eu-central-1", "us-east-1"]
}

module "deny_outside_allowed_regions" {
  source = "../.."

  policies = {
    deny-outside-allowed-regions = {
      description = "Deny all actions outside the allowed AWS regions."
      type        = "SERVICE_CONTROL_POLICY"
      target_ids  = ["ou-abcd-12345678"]

      content = jsonencode({
        Version = "2012-10-17"
        Statement = [
          {
            Sid    = "DenyOutsideAllowedRegions"
            Effect = "Deny"
            NotAction = [
              "iam:*",
              "organizations:*",
              "route53:*",
              "budgets:*",
              "waf:*",
              "cloudfront:*",
              "support:*",
            ]
            Resource = "*"
            Condition = {
              StringNotEquals = {
                "aws:RequestedRegion" = local.allowed_regions
              }
            }
          }
        ]
      })
    }
  }
}
