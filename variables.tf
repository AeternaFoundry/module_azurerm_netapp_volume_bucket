variable "netapp_volume_buckets" {
  description = <<EOT
Map of netapp_volume_buckets, attributes below
Required:
    - name
    - volume_id
Optional:
    - file_system_cifs_username
    - path
    - permissions
    - file_system_nfs_user (block):
        - group_id (required)
        - user_id (required)
    - key_vault (block):
        - certificate_key_vault_uri (required)
        - certificate_name (required)
        - credentials_key_vault_uri (required)
        - credentials_secret_name (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    name                      = string
    volume_id                 = string
    file_system_cifs_username = optional(string)
    path                      = optional(string)
    permissions               = optional(string)
    file_system_nfs_user = optional(object({
      group_id = number
      user_id  = number
    }))
    key_vault = optional(object({
      certificate_key_vault_uri = string
      certificate_name          = string
      credentials_key_vault_uri = string
      credentials_secret_name   = string
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.netapp_volume_buckets : (
        (length(v.name) >= 3 && length(v.name) <= 63) && (can(regex("^[a-z0-9.\\-]+$", v.name))) && (can(regex("^[a-z0-9]", v.name))) && (can(regex("[a-z0-9]$", v.name))) && (!can(regex("\\.\\.|\\.\\-|\\-\\.", v.name))) && (!can(regex("^\\d{1,3}\\.\\d{1,3}\\.\\d{1,3}\\.\\d{1,3}$", v.name)))
      )
    ])
    error_message = "all of: must be between 3 and 63 characters; must contain only lowercase letters, numbers, hyphens or periods; must start with a lowercase letter or number; must end with a lowercase letter or number; must not contain consecutive periods or \".-\" / \"-.\" sequences; must not be formatted as an IPv4 address"
  }
  validation {
    condition = alltrue([
      for k, v in var.netapp_volume_buckets : (
        can(regex("^(/[^/]+/[^/]+)+$", v.volume_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.netapp_volume_buckets : (
        v.file_system_nfs_user == null || (v.file_system_nfs_user.group_id >= 0)
      )
    ])
    error_message = "must be at least 0"
  }
  validation {
    condition = alltrue([
      for k, v in var.netapp_volume_buckets : (
        v.file_system_nfs_user == null || (v.file_system_nfs_user.user_id >= 0)
      )
    ])
    error_message = "must be at least 0"
  }
  validation {
    condition = alltrue([
      for k, v in var.netapp_volume_buckets : (
        v.file_system_cifs_username == null || (length(v.file_system_cifs_username) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.netapp_volume_buckets : (
        v.key_vault == null || (length(v.key_vault.certificate_name) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.netapp_volume_buckets : (
        v.key_vault == null || (length(v.key_vault.credentials_secret_name) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.netapp_volume_buckets : (
        v.path == null || ((can(regex("^/", v.path))) && (!can(regex("\\\\", v.path))))
      )
    ])
    error_message = "all of: must be an absolute POSIX-style path starting with \"/\"; must not contain backslashes"
  }
  validation {
    condition = alltrue([
      for k, v in var.netapp_volume_buckets : (
        v.permissions == null || (contains(["ReadOnly", "ReadWrite"], v.permissions))
      )
    ])
    error_message = "must be one of: \"ReadOnly\", \"ReadWrite\""
  }
  # Note: 2 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

