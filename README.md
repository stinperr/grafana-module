# Grafana Terraform Module

Terraform module for managing Grafana: organizations, dashboards, folders, users, teams, service accounts, and permissions.

## Features

- Create and manage organizations
- Deploy dashboards from local JSON files
- Deploy dashboards from Grafana.com by gnetId
- Create and manage users
- Create teams with memberships
- Create service accounts and tokens
- Configure folder and dashboard permissions
- Flexible mapping: one dashboard to multiple organizations

## Usage

### Basic Example

```hcl
module "grafana" {
  source = "github.com/stinperr/grafana-module"

  organizations = {
    dev = {
      name    = "Development"
      admins  = ["admin@company.com"]
      editors = ["dev@company.com"]
    }
    prod = {
      name    = "Production"
      admins  = ["admin@company.com"]
      viewers = ["readonly@company.com"]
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
  }
}
```

### With Users and Teams

```hcl
module "grafana" {
  source = "github.com/stinperr/grafana-module"

  organizations = {
    prod = {
      name = "Production"
    }
  }

  dashboards_from_id = {
    node-exporter = {
      gnet_id       = 1860
      folder        = "Infrastructure"
      organizations = ["prod"]
    }
  }

  users = {
    john = {
      email    = "john@company.com"
      name     = "John Doe"
      password = var.john_password
    }
    jane = {
      email    = "jane@company.com"
      name     = "Jane Smith"
      password = var.jane_password
    }
  }

  teams = {
    devops = {
      name    = "DevOps Team"
      org_key = "prod"
      members = ["john@company.com", "jane@company.com"]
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
}
```

### With Service Accounts

```hcl
module "grafana" {
  source = "github.com/stinperr/grafana-module"

  organizations = {
    prod = { name = "Production" }
  }

  service_accounts = {
    terraform = {
      name    = "terraform-automation"
      org_key = "prod"
      role    = "Admin"
    }
    monitoring = {
      name    = "monitoring-readonly"
      org_key = "prod"
      role    = "Viewer"
    }
  }

  service_account_tokens = {
    terraform-ci = {
      service_account_key = "terraform"
      name                = "ci-cd-pipeline"
      seconds_to_live     = 86400
    }
  }
}

output "terraform_token" {
  value     = module.grafana.service_account_tokens["terraform-ci"]
  sensitive = true
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| grafana | >= 2.0 |
| http | >= 3.0 |

## Inputs

| Name | Description | Type | Default |
|------|-------------|------|---------|
| create_organizations | Whether to create organizations | `bool` | `true` |
| organizations | Map of organizations to create | `map(object)` | `{}` |
| existing_org_ids | Map of org keys to existing org IDs | `map(number)` | `{}` |
| dashboards_from_json | Dashboards from local JSON files | `map(object)` | `{}` |
| dashboards_from_id | Dashboards from Grafana.com | `map(object)` | `{}` |
| users | Map of users to create | `map(object)` | `{}` |
| teams | Map of teams to create | `map(object)` | `{}` |
| service_accounts | Map of service accounts | `map(object)` | `{}` |
| service_account_tokens | Map of SA tokens | `map(object)` | `{}` |
| folder_permissions | Folder permissions | `map(object)` | `{}` |
| dashboard_permissions | Dashboard permissions | `map(object)` | `{}` |

## Outputs

| Name | Description |
|------|-------------|
| organization_ids | Map of organization keys to their IDs |
| folder_ids | Map of folder keys to their IDs |
| folder_uids | Map of folder keys to their UIDs |
| dashboard_json_ids | Map of JSON dashboard keys to their IDs |
| dashboard_json_uids | Map of JSON dashboard keys to their UIDs |
| dashboard_id_ids | Map of gnetId dashboard keys to their IDs |
| dashboard_id_uids | Map of gnetId dashboard keys to their UIDs |
| user_ids | Map of user keys to their IDs |
| user_ids_by_email | Map of user emails to their IDs |
| team_ids | Map of team keys to their IDs |
| service_account_ids | Map of service account keys to their IDs |
| service_account_tokens | Map of SA token keys to values (sensitive) |

## Authentication

This module requires **basic authentication** (admin:password) for creating users and organizations.

```hcl
provider "grafana" {
  url  = "http://localhost:3000"
  auth = "admin:admin"
}
```

## License

MIT
