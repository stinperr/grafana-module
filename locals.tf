locals {
  org_ids = var.create_organizations ? {
    for k, v in grafana_organization.this : k => v.org_id
  } : var.existing_org_ids

  dashboards_json_flat = flatten([
    for dash_key, dash in var.dashboards_from_json : [
      for org_key in dash.organizations : {
        key           = "${dash_key}-${org_key}"
        dashboard_key = dash_key
        org_key       = org_key
        json_path     = dash.json_path
        folder        = dash.folder
        overwrite     = dash.overwrite
        message       = dash.message
      }
    ]
  ])

  dashboards_json_map = {
    for item in local.dashboards_json_flat : item.key => item
  }

  dashboards_id_flat = flatten([
    for dash_key, dash in var.dashboards_from_id : [
      for org_key in dash.organizations : {
        key           = "${dash_key}-${org_key}"
        dashboard_key = dash_key
        org_key       = org_key
        gnet_id       = dash.gnet_id
        revision      = dash.revision
        folder        = dash.folder
        datasources   = dash.datasources
        overwrite     = dash.overwrite
        message       = dash.message
      }
    ]
  ])

  dashboards_id_map = {
    for item in local.dashboards_id_flat : item.key => item
  }

  folders_flat = distinct(flatten([
    [
      for dash_key, dash in var.dashboards_from_json : [
        for org_key in dash.organizations : {
          key     = "${dash.folder}-${org_key}"
          title   = dash.folder
          org_key = org_key
        }
      ] if dash.folder != null
    ],
    [
      for dash_key, dash in var.dashboards_from_id : [
        for org_key in dash.organizations : {
          key     = "${dash.folder}-${org_key}"
          title   = dash.folder
          org_key = org_key
        }
      ] if dash.folder != null
    ]
  ]))

  folders_map = {
    for item in local.folders_flat : item.key => item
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

  processed_dashboard_json = {
    for key, item in local.dashboards_id_map : key => (
      length(item.datasources) > 0
      ? jsonencode(
        merge(
          jsondecode(data.http.dashboard_json[item.dashboard_key].response_body),
          {
            __inputs = []
          }
        )
      )
      : data.http.dashboard_json[item.dashboard_key].response_body
    )
  }
}
