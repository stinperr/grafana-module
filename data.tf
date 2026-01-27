data "http" "dashboard_json" {
  for_each = local.gnet_ids_map

  url = each.value.revision != null ? "https://grafana.com/api/dashboards/${each.value.gnet_id}/revisions/${each.value.revision}/download" : "https://grafana.com/api/dashboards/${each.value.gnet_id}/revisions/latest/download"

  request_headers = {
    Accept = "application/json"
  }
}
