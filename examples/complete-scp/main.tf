# Complete example: multiple policies of different types attached to multiple
# targets, demonstrating the target_ids fan-out.

terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

module "organization_policies" {
  source = "../.."

  policies = {
    deny-root-user-actions = {
      description = "Deny all actions performed by the root account user."
      type        = "SERVICE_CONTROL_POLICY"
      target_ids  = ["r-abcd", "ou-abcd-11111111", "ou-abcd-22222222"]

      content = jsonencode({
        Version = "2012-10-17"
        Statement = [
          {
            Sid      = "DenyRootUser"
            Effect   = "Deny"
            Action   = "*"
            Resource = "*"
            Condition = {
              StringLike = {
                "aws:PrincipalArn" = "arn:aws:iam::*:root"
              }
            }
          }
        ]
      })
    }

    require-cost-center-tag = {
      description  = "Require a CostCenter tag on EC2 instances and S3 buckets."
      type         = "TAG_POLICY"
      target_ids   = ["ou-abcd-11111111", "123456789012"]
      skip_destroy = true

      content = jsonencode({
        tags = {
          CostCenter = {
            tag_key = {
              "@@assign" = "CostCenter"
            }
            enforced_for = {
              "@@assign" = [
                "ec2:instance",
                "s3:bucket",
              ]
            }
          }
        }
      })
    }
  }
}
