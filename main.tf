resource "grafana_organization" "this" {
  for_each = var.create_organizations ? var.organizations : {}

  name         = each.value.name
  admin_user   = lookup(each.value, "admin_user", "admin")
  create_users = lookup(each.value, "create_users", true)
  admins       = lookup(each.value, "admins", [])
  editors      = lookup(each.value, "editors", [])
  viewers      = lookup(each.value, "viewers", [])
}

resource "grafana_folder" "this" {
  for_each = local.folders_map

  org_id = local.org_ids[each.value.org_key]
  title  = each.value.folder
}

resource "grafana_dashboard" "from_json" {
  for_each = local.dashboards_json_map

  org_id      = local.org_ids[each.value.org_key]
  folder      = grafana_folder.this["${each.value.folder}-${each.value.org_key}"].id
  config_json = file(each.value.json_path)
}

resource "grafana_dashboard" "from_id" {
  for_each = local.dashboards_id_map

  org_id      = local.org_ids[each.value.org_key]
  folder      = grafana_folder.this["${each.value.folder}-${each.value.org_key}"].id
  config_json = local.processed_dashboards[each.key]
}

resource "grafana_user" "this" {
  for_each = var.users

  email    = each.value.email
  name     = lookup(each.value, "name", each.key)
  login    = lookup(each.value, "login", each.key)
  password = each.value.password
  is_admin = lookup(each.value, "is_admin", false)
}

resource "grafana_team" "this" {
  for_each = var.teams

  name   = each.value.name
  org_id = lookup(each.value, "org_id", null) != null ? each.value.org_id : (lookup(each.value, "org_key", null) != null ? local.org_ids[each.value.org_key] : null)
  email  = lookup(each.value, "email", null)

  ignore_externally_synced_members = lookup(each.value, "ignore_externally_synced_members", true)

  members = [
    for email in lookup(each.value, "members", []) : local.user_ids_by_email[email]
    if contains(keys(local.user_ids_by_email), email)
  ]

  depends_on = [grafana_user.this]
}

resource "grafana_service_account" "this" {
  for_each = var.service_accounts

  name        = each.value.name
  org_id      = lookup(each.value, "org_id", null) != null ? each.value.org_id : (lookup(each.value, "org_key", null) != null ? local.org_ids[each.value.org_key] : null)
  role        = lookup(each.value, "role", "Viewer")
  is_disabled = lookup(each.value, "is_disabled", false)
}

resource "grafana_service_account_token" "this" {
  for_each = var.service_account_tokens

  service_account_id = grafana_service_account.this[each.value.service_account_key].id
  name               = each.value.name
  seconds_to_live    = lookup(each.value, "seconds_to_live", null)
}

resource "grafana_folder_permission" "this" {
  for_each = var.folder_permissions

  folder_uid = lookup(each.value, "folder_uid", null) != null ? each.value.folder_uid : grafana_folder.this[each.value.folder_key].uid

  dynamic "permissions" {
    for_each = each.value.permissions
    content {
      role       = lookup(permissions.value, "role", null)
      team_id    = lookup(permissions.value, "team_id", null) != null ? permissions.value.team_id : (lookup(permissions.value, "team_key", null) != null ? grafana_team.this[permissions.value.team_key].id : null)
      user_id    = lookup(permissions.value, "user_id", null) != null ? permissions.value.user_id : (lookup(permissions.value, "user_key", null) != null ? grafana_user.this[permissions.value.user_key].id : null)
      permission = permissions.value.permission
    }
  }
}

resource "grafana_dashboard_permission" "this" {
  for_each = var.dashboard_permissions

  dashboard_uid = lookup(each.value, "dashboard_uid", null) != null ? each.value.dashboard_uid : (lookup(each.value, "dashboard_json_key", null) != null ? grafana_dashboard.from_json[each.value.dashboard_json_key].uid : grafana_dashboard.from_id[each.value.dashboard_id_key].uid)

  dynamic "permissions" {
    for_each = each.value.permissions
    content {
      role       = lookup(permissions.value, "role", null)
      team_id    = lookup(permissions.value, "team_id", null) != null ? permissions.value.team_id : (lookup(permissions.value, "team_key", null) != null ? grafana_team.this[permissions.value.team_key].id : null)
      user_id    = lookup(permissions.value, "user_id", null) != null ? permissions.value.user_id : (lookup(permissions.value, "user_key", null) != null ? grafana_user.this[permissions.value.user_key].id : null)
      permission = permissions.value.permission
    }
  }
}
