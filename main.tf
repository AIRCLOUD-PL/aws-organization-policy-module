# AWS Organizations Policy Module
# Creates AWS Organizations policies (SCPs, RCPs, Tag Policies, Backup Policies,
# AI services opt-out policies) and attaches them to organizational units,
# accounts, or the organization root.

locals {
  # Flatten {policy_key => {target_ids = [...]}} into a per-(policy, target) map
  # so each attachment resource instance maps 1:1 onto one policy/target pair.
  attachments = merge([
    for policy_key, policy in var.policies : {
      for target_id in policy.target_ids : "${policy_key}-${target_id}" => {
        policy_key = policy_key
        target_id  = target_id
      }
    }
  ]...)
}

resource "aws_organizations_policy" "this" {
  for_each = var.policies

  name        = each.key
  description = each.value.description
  type        = each.value.type
  content     = each.value.content

  skip_destroy = each.value.skip_destroy
}

resource "aws_organizations_policy_attachment" "this" {
  for_each = local.attachments

  policy_id = aws_organizations_policy.this[each.value.policy_key].id
  target_id = each.value.target_id
}
