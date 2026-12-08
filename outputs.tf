output "policy_ids" {
  description = "Map of logical policy name to the AWS Organizations policy ID."
  value       = { for k, v in aws_organizations_policy.this : k => v.id }
}

output "policy_arns" {
  description = "Map of logical policy name to the AWS Organizations policy ARN."
  value       = { for k, v in aws_organizations_policy.this : k => v.arn }
}
