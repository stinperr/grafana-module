resource "grafana_organization" "this" {
  for_each = var.create_organizations ? var.organizations : {}

  name         = each.value.name
  admin_user   = each.value.admin_user
  create_users = each.value.create_users
  admins       = each.value.admins
  editors      = each.value.editors
  viewers      = each.value.viewers
}

resource "grafana_folder" "this" {
  for_each = local.folders_map

  title  = each.value.title
  org_id = local.org_ids[each.value.org_key]
}

resource "grafana_dashboard" "from_json" {
  for_each = local.dashboards_json_map

  config_json = file(each.value.json_path)
  folder      = each.value.folder != null ? grafana_folder.this["${each.value.folder}-${each.value.org_key}"].uid : null
  org_id      = local.org_ids[each.value.org_key]
  overwrite   = each.value.overwrite
  message     = each.value.message
}

resource "grafana_dashboard" "from_id" {
  for_each = local.dashboards_id_map

  config_json = local.processed_dashboard_json[each.key]
  folder      = each.value.folder != null ? grafana_folder.this["${each.value.folder}-${each.value.org_key}"].uid : null
  org_id      = local.org_ids[each.value.org_key]
  overwrite   = each.value.overwrite
  message     = each.value.message
}
