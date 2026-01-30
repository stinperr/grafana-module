output "organization_ids" {
  description = "Organization IDs"
  value       = module.grafana.organization_ids
}

output "folder_uids" {
  description = "Folder UIDs"
  value       = module.grafana.folder_uids
}

output "user_ids" {
  description = "User IDs"
  value       = module.grafana.user_ids
}

output "team_ids" {
  description = "Team IDs"
  value       = module.grafana.team_ids
}

output "service_account_ids" {
  description = "Service account IDs"
  value       = module.grafana.service_account_ids
}

output "terraform_token" {
  description = "Terraform service account token"
  value       = module.grafana.service_account_tokens["terraform-ci"]
  sensitive   = true
}
