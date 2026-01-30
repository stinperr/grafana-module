terraform {
  required_version = ">= 1.0"

  required_providers {
    grafana = {
      source  = "grafana/grafana"
      version = ">= 2.0"
    }
  }
}

provider "grafana" {
  url  = var.grafana_url
  auth = var.grafana_auth
}

module "grafana" {
  source = "../../"

  organizations = {
    dev = {
      name    = "Development"
      admins  = ["admin@company.com"]
      editors = ["dev-lead@company.com"]
    }
    prod = {
      name    = "Production"
      admins  = ["admin@company.com"]
      editors = ["sre@company.com"]
      viewers = ["readonly@company.com"]
    }
  }

  dashboards_from_json = {
    custom-app = {
      json_path     = "${path.module}/dashboards/custom-app.json"
      folder        = "Applications"
      organizations = ["dev", "prod"]
    }
  }

  dashboards_from_id = {
    node-exporter = {
      gnet_id       = 1860
      folder        = "Infrastructure"
      organizations = ["dev", "prod"]
      datasources = {
        DS_PROMETHEUS = "prometheus"
      }
    }
    nginx = {
      gnet_id       = 12708
      folder        = "Web"
      organizations = ["prod"]
      datasources = {
        DS_PROMETHEUS = "prometheus"
      }
    }
  }

  users = {
    john = {
      email    = "john@company.com"
      name     = "John Doe"
      password = var.default_password
    }
    jane = {
      email    = "jane@company.com"
      name     = "Jane Smith"
      password = var.default_password
    }
    bob = {
      email    = "bob@company.com"
      name     = "Bob Wilson"
      password = var.default_password
    }
  }

  teams = {
    devops = {
      name    = "DevOps Team"
      org_key = "prod"
      members = ["john@company.com", "jane@company.com"]
    }
    developers = {
      name    = "Developers"
      org_key = "dev"
      members = ["jane@company.com", "bob@company.com"]
    }
  }

  service_accounts = {
    terraform = {
      name    = "terraform-automation"
      org_key = "prod"
      role    = "Admin"
    }
    alerting = {
      name    = "alerting-service"
      org_key = "prod"
      role    = "Editor"
    }
  }

  service_account_tokens = {
    terraform-ci = {
      service_account_key = "terraform"
      name                = "ci-cd-pipeline"
      seconds_to_live     = 86400
    }
  }

  folder_permissions = {
    infra-prod = {
      folder_key = "Infrastructure-prod"
      permissions = [
        { role = "Viewer", permission = "View" },
        { team_key = "devops", permission = "Admin" }
      ]
    }
  }

  dashboard_permissions = {
    node-exporter-prod = {
      dashboard_id_key = "node-exporter-prod"
      permissions = [
        { role = "Viewer", permission = "View" },
        { team_key = "devops", permission = "Edit" }
      ]
    }
  }
}
