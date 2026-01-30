variable "grafana_url" {
  description = "Grafana URL"
  type        = string
}

variable "grafana_auth" {
  description = "Grafana authentication (admin:password for basic auth)"
  type        = string
  sensitive   = true
}

variable "default_password" {
  description = "Default password for new users"
  type        = string
  sensitive   = true
  default     = "ChangeMe123!"
}
