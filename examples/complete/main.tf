terraform {
  required_version = ">= 1.0"

  required_providers {
    grafana = {
      source  = "grafana/grafana"
      version = ">= 2.9.0"
    }
  }
}

provider "grafana" {
  url  = var.grafana_url
  auth = var.grafana_auth
}

module "grafana_dashboards" {
  source = "../../"

  organizations = {
    dev = {
      name   = "Development"
      admins = ["dev-admin@company.com"]
    }
    prod = {
      name   = "Production"
      admins = ["prod-admin@company.com"]
      editors = [
        "sre-team@company.com",
        "platform-team@company.com"
      ]
    }
    staging = {
      name   = "Staging"
      admins = ["staging-admin@company.com"]
    }
  }

  dashboards_from_json = {
    custom-app = {
      json_path     = "${path.module}/dashboards/custom-app.json"
      folder        = "Applications"
      organizations = ["dev", "prod", "staging"]
    }
    api-gateway = {
      json_path     = "${path.module}/dashboards/api-gateway.json"
      folder        = "Applications"
      organizations = ["prod"]
    }
  }

  dashboards_from_id = {
    node-exporter = {
      gnet_id       = 1860
      revision      = 37
      folder        = "Infrastructure"
      organizations = ["dev", "prod", "staging"]
      datasources = {
        DS_PROMETHEUS = "prometheus"
      }
    }
    nginx = {
      gnet_id       = 12708
      folder        = "Web Servers"
      organizations = ["prod"]
      datasources = {
        DS_PROMETHEUS = "prometheus"
      }
    }
    kubernetes-cluster = {
      gnet_id       = 7249
      folder        = "Kubernetes"
      organizations = ["prod", "staging"]
      datasources = {
        DS_PROMETHEUS = "prometheus"
      }
    }
  }
}

output "organization_ids" {
  value = module.grafana_dashboards.organization_ids
}

output "dashboard_uids" {
  value = merge(
    module.grafana_dashboards.dashboard_json_uids,
    module.grafana_dashboards.dashboard_id_uids
  )
}
