locals {
  org_ids = var.create_organizations ? {
    for k, v in grafana_organization.this : k => v.id
  } : var.existing_org_ids

  folders_json = flatten([
    for dash_key, dash in var.dashboards_from_json : [
      for org_key in dash.organizations : {
        key     = "${dash.folder}-${org_key}"
        folder  = dash.folder
        org_key = org_key
      }
    ]
  ])

  folders_id = flatten([
    for dash_key, dash in var.dashboards_from_id : [
      for org_key in dash.organizations : {
        key     = "${dash.folder}-${org_key}"
        folder  = dash.folder
        org_key = org_key
      }
    ]
  ])

  folders_map = {
    for item in distinct(concat(local.folders_json, local.folders_id)) : item.key => item
  }

  dashboards_json = flatten([
    for dash_key, dash in var.dashboards_from_json : [
      for org_key in dash.organizations : {
        key       = "${dash_key}-${org_key}"
        dash_key  = dash_key
        json_path = dash.json_path
        folder    = dash.folder
        org_key   = org_key
      }
    ]
  ])

  dashboards_json_map = {
    for item in local.dashboards_json : item.key => item
  }

  dashboards_id = flatten([
    for dash_key, dash in var.dashboards_from_id : [
      for org_key in dash.organizations : {
        key         = "${dash_key}-${org_key}"
        dash_key    = dash_key
        gnet_id     = dash.gnet_id
        revision    = dash.revision
        folder      = dash.folder
        org_key     = org_key
        datasources = dash.datasources
      }
    ]
  ])

  dashboards_id_map = {
    for item in local.dashboards_id : item.key => item
  }

  unique_gnet_ids = distinct([
    for dash_key, dash in var.dashboards_from_id : {
      key      = dash_key
      gnet_id  = dash.gnet_id
      revision = dash.revision
    }
  ])

  gnet_ids_map = {
    for item in local.unique_gnet_ids : item.key => item
  }

  processed_dashboards = {
    for key, item in local.dashboards_id_map : key => replace(
      replace(
        data.http.dashboard[item.dash_key].response_body,
        "\"${DS_PROMETHEUS}\"",
        "\"${lookup(var.dashboards_from_id[item.dash_key].datasources, "DS_PROMETHEUS", "prometheus")}\""
      ),
      "\"${DS_LOKI}\"",
      "\"${lookup(var.dashboards_from_id[item.dash_key].datasources, "DS_LOKI", "loki")}\""
    )
  }

  user_ids_by_email = {
    for k, v in grafana_user.this : v.email => v.id
  }
}
