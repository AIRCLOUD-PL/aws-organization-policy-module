variable "policies" {
  description = <<-EOT
    Map of AWS Organizations policies to create and attach, keyed by a logical policy name.

    Each object supports:
    - `description`  (optional) Human-readable description of the policy.
    - `type`          (optional, default "SERVICE_CONTROL_POLICY") One of SERVICE_CONTROL_POLICY,
                      RESOURCE_CONTROL_POLICY, TAG_POLICY, BACKUP_POLICY, AISERVICES_OPT_OUT_POLICY.
    - `content`       (required) The policy document as a JSON string (e.g. via `jsonencode(...)`
                      or `file(...)` at the call site). This module does not template the policy
                      JSON itself, it only passes it through.
    - `target_ids`    (required) List of target IDs (organizational unit IDs, account IDs, or the
                      organization root ID) this policy should be attached to.
    - `skip_destroy`  (optional, default false) If true, the policy is not deleted on `terraform destroy`.
  EOT
  type = map(object({
    description  = optional(string)
    type         = optional(string, "SERVICE_CONTROL_POLICY")
    content      = string
    target_ids   = list(string)
    skip_destroy = optional(bool, false)
  }))

  validation {
    condition = alltrue([
      for p in var.policies : contains(
        [
          "SERVICE_CONTROL_POLICY",
          "RESOURCE_CONTROL_POLICY",
          "TAG_POLICY",
          "BACKUP_POLICY",
          "AISERVICES_OPT_OUT_POLICY",
        ],
        p.type
      )
    ])
    error_message = "Each policy's \"type\" must be one of: SERVICE_CONTROL_POLICY, RESOURCE_CONTROL_POLICY, TAG_POLICY, BACKUP_POLICY, AISERVICES_OPT_OUT_POLICY."
  }

  validation {
    condition     = alltrue([for p in var.policies : length(p.target_ids) > 0])
    error_message = "Each policy must have at least one entry in \"target_ids\"."
  }
}
