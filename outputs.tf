output "organization_ids" {
  description = "Map of organization keys to their IDs"
  value       = local.org_ids
}

output "folder_ids" {
  description = "Map of folder keys to their IDs"
  value = {
    for k, v in grafana_folder.this : k => v.id
  }
}

output "folder_uids" {
  description = "Map of folder keys to their UIDs"
  value = {
    for k, v in grafana_folder.this : k => v.uid
  }
}

output "dashboard_json_ids" {
  description = "Map of JSON dashboard keys to their IDs"
  value = {
    for k, v in grafana_dashboard.from_json : k => v.id
  }
}

output "dashboard_json_uids" {
  description = "Map of JSON dashboard keys to their UIDs"
  value = {
    for k, v in grafana_dashboard.from_json : k => v.uid
  }
}

output "dashboard_id_ids" {
  description = "Map of gnetId dashboard keys to their IDs"
  value = {
    for k, v in grafana_dashboard.from_id : k => v.id
  }
}

output "dashboard_id_uids" {
  description = "Map of gnetId dashboard keys to their UIDs"
  value = {
    for k, v in grafana_dashboard.from_id : k => v.uid
  }
}

output "user_ids" {
  description = "Map of user keys to their IDs"
  value = {
    for k, v in grafana_user.this : k => v.id
  }
}

output "user_ids_by_email" {
  description = "Map of user emails to their IDs"
  value       = local.user_ids_by_email
}

output "team_ids" {
  description = "Map of team keys to their IDs"
  value = {
    for k, v in grafana_team.this : k => v.id
  }
}

output "service_account_ids" {
  description = "Map of service account keys to their IDs"
  value = {
    for k, v in grafana_service_account.this : k => v.id
  }
}

output "service_account_tokens" {
  description = "Map of service account token keys to their values"
  sensitive   = true
  value = {
    for k, v in grafana_service_account_token.this : k => v.key
  }
}
