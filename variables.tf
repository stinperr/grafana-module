variable "organizations" {
  description = "Map of organizations to create in Grafana"
  type = map(object({
    name         = string
    admin_user   = optional(string, "admin")
    admins       = optional(set(string), [])
    editors      = optional(set(string), [])
    viewers      = optional(set(string), [])
    create_users = optional(bool, true)
  }))
  default = {}

  validation {
    condition     = alltrue([for k, v in var.organizations : length(v.name) > 0])
    error_message = "Organization name cannot be empty."
  }
}

variable "dashboards_from_json" {
  description = "Dashboards to create from local JSON files"
  type = map(object({
    json_path     = string
    folder        = optional(string, "General")
    organizations = set(string)
    overwrite     = optional(bool, true)
    message       = optional(string, "Managed by Terraform")
  }))
  default = {}

  validation {
    condition     = alltrue([for k, v in var.dashboards_from_json : length(v.organizations) > 0])
    error_message = "Each dashboard must be assigned to at least one organization."
  }
}

variable "dashboards_from_id" {
  description = "Dashboards to create from Grafana.com by gnetId"
  type = map(object({
    gnet_id       = number
    revision      = optional(number, null)
    folder        = optional(string, "General")
    organizations = set(string)
    datasources   = optional(map(string), {})
    overwrite     = optional(bool, true)
    message       = optional(string, "Managed by Terraform")
  }))
  default = {}

  validation {
    condition     = alltrue([for k, v in var.dashboards_from_id : v.gnet_id > 0])
    error_message = "gnet_id must be a positive number."
  }

  validation {
    condition     = alltrue([for k, v in var.dashboards_from_id : length(v.organizations) > 0])
    error_message = "Each dashboard must be assigned to at least one organization."
  }
}

variable "create_organizations" {
  description = "Whether to create organizations or use existing ones"
  type        = bool
  default     = true
}

variable "existing_org_ids" {
  description = "Map of organization keys to existing org IDs (used when create_organizations = false)"
  type        = map(string)
  default     = {}
}
