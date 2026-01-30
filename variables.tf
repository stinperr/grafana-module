variable "create_organizations" {
  description = "Whether to create organizations"
  type        = bool
  default     = true
}

variable "organizations" {
  description = "Map of organizations to create"
  type = map(object({
    name         = string
    admin_user   = optional(string, "admin")
    create_users = optional(bool, true)
    admins       = optional(list(string), [])
    editors      = optional(list(string), [])
    viewers      = optional(list(string), [])
  }))
  default = {}
}

variable "existing_org_ids" {
  description = "Map of organization keys to existing organization IDs (when create_organizations = false)"
  type        = map(number)
  default     = {}
}

variable "dashboards_from_json" {
  description = "Map of dashboards to create from local JSON files"
  type = map(object({
    json_path     = string
    folder        = string
    organizations = list(string)
  }))
  default = {}
}

variable "dashboards_from_id" {
  description = "Map of dashboards to create from Grafana.com by gnetId"
  type = map(object({
    gnet_id       = number
    revision      = optional(number)
    folder        = string
    organizations = list(string)
    datasources   = optional(map(string), {})
  }))
  default = {}
}

variable "users" {
  description = "Map of users to create"
  type = map(object({
    email    = string
    name     = optional(string)
    login    = optional(string)
    password = string
    is_admin = optional(bool, false)
  }))
  default = {}

  validation {
    condition = alltrue([
      for k, v in var.users : can(regex("^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}$", v.email))
    ])
    error_message = "All user emails must be valid email addresses."
  }
}

variable "teams" {
  description = "Map of teams to create"
  type = map(object({
    name                             = string
    org_id                           = optional(number)
    org_key                          = optional(string)
    email                            = optional(string)
    members                          = optional(list(string), [])
    ignore_externally_synced_members = optional(bool, true)
  }))
  default = {}
}

variable "service_accounts" {
  description = "Map of service accounts to create"
  type = map(object({
    name        = string
    org_id      = optional(number)
    org_key     = optional(string)
    role        = optional(string, "Viewer")
    is_disabled = optional(bool, false)
  }))
  default = {}

  validation {
    condition = alltrue([
      for k, v in var.service_accounts : contains(["Admin", "Editor", "Viewer", "None"], v.role)
    ])
    error_message = "Service account role must be one of: Admin, Editor, Viewer, None."
  }
}

variable "service_account_tokens" {
  description = "Map of service account tokens to create"
  type = map(object({
    service_account_key = string
    name                = string
    seconds_to_live     = optional(number)
  }))
  default = {}
}

variable "folder_permissions" {
  description = "Map of folder permissions"
  type = map(object({
    folder_uid = optional(string)
    folder_key = optional(string)
    permissions = list(object({
      role       = optional(string)
      team_id    = optional(string)
      team_key   = optional(string)
      user_id    = optional(string)
      user_key   = optional(string)
      permission = string
    }))
  }))
  default = {}

  validation {
    condition = alltrue([
      for k, v in var.folder_permissions : alltrue([
        for p in v.permissions : contains(["View", "Edit", "Admin"], p.permission)
      ])
    ])
    error_message = "Permission must be one of: View, Edit, Admin."
  }
}

variable "dashboard_permissions" {
  description = "Map of dashboard permissions"
  type = map(object({
    dashboard_uid      = optional(string)
    dashboard_json_key = optional(string)
    dashboard_id_key   = optional(string)
    permissions = list(object({
      role       = optional(string)
      team_id    = optional(string)
      team_key   = optional(string)
      user_id    = optional(string)
      user_key   = optional(string)
      permission = string
    }))
  }))
  default = {}

  validation {
    condition = alltrue([
      for k, v in var.dashboard_permissions : alltrue([
        for p in v.permissions : contains(["View", "Edit", "Admin"], p.permission)
      ])
    ])
    error_message = "Permission must be one of: View, Edit, Admin."
  }
}
