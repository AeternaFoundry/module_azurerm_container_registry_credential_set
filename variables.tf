variable "container_registry_credential_sets" {
  description = <<EOT
Map of container_registry_credential_sets, attributes below
Required:
    - container_registry_id
    - login_server
    - name
    - authentication_credentials (block):
        - password_secret_id (required)
        - username_secret_id (required)
    - identity (block):
        - type (required)
Optional:
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    container_registry_id = string
    login_server          = string
    name                  = string
    authentication_credentials = object({
      password_secret_id = string
      username_secret_id = string
    })
    identity = object({
      type = string
    })
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.container_registry_credential_sets : (
        can(regex("^(/[^/]+/[^/]+)+$", v.container_registry_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_registry_credential_sets : (
        contains(["SystemAssigned"], v.identity.type)
      )
    ])
    error_message = "must be one of: \"SystemAssigned\""
  }
  # Note: 4 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

