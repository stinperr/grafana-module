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
