# Grafana Dashboards Terraform Module

Terraform модуль для управления дашбордами и организациями в Grafana.

## Возможности

- Создание организаций в Grafana
- Создание дашбордов из локальных JSON файлов
- Создание дашбордов из Grafana.com по gnetId
- Гибкая привязка дашбордов к организациям
- Автоматическое создание папок

## Использование

```hcl
module "grafana_dashboards" {
  source = "path/to/module"

  organizations = {
    dev = {
      name   = "Development"
      admins = ["dev-admin@company.com"]
    }
    prod = {
      name   = "Production"
      admins = ["prod-admin@company.com"]
    }
  }

  dashboards_from_json = {
    custom-app = {
      json_path     = "./dashboards/custom-app.json"
      folder        = "Applications"
      organizations = ["dev", "prod"]
    }
  }

  dashboards_from_id = {
    node-exporter = {
      gnet_id       = 1860
      revision      = 37
      folder        = "Infrastructure"
      organizations = ["dev", "prod"]
      datasources = {
        DS_PROMETHEUS = "prometheus"
      }
    }
  }
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| grafana | >= 2.9.0 |
| http | >= 3.0 |

## Inputs

| Name | Description | Type | Default |
|------|-------------|------|---------|
| organizations | Map of organizations to create | `map(object)` | `{}` |
| dashboards_from_json | Dashboards from local JSON files | `map(object)` | `{}` |
| dashboards_from_id | Dashboards from Grafana.com by gnetId | `map(object)` | `{}` |
| create_organizations | Whether to create organizations | `bool` | `true` |
| existing_org_ids | Map of org keys to existing IDs | `map(string)` | `{}` |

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

## Структура переменных

### organizations

```hcl
organizations = {
  "org-key" = {
    name         = "Organization Name"
    admin_user   = "admin"           # optional, default: "admin"
    admins       = ["admin@co.com"]  # optional
    editors      = ["edit@co.com"]   # optional
    viewers      = ["view@co.com"]   # optional
    create_users = true              # optional, default: true
  }
}
```

### dashboards_from_json

```hcl
dashboards_from_json = {
  "dashboard-key" = {
    json_path     = "./path/to/dashboard.json"
    folder        = "Folder Name"      # optional, default: "General"
    organizations = ["org-key-1", "org-key-2"]
    overwrite     = true               # optional, default: true
    message       = "Commit message"   # optional
  }
}
```

### dashboards_from_id

```hcl
dashboards_from_id = {
  "dashboard-key" = {
    gnet_id       = 1860
    revision      = 37                 # optional, latest if not specified
    folder        = "Folder Name"      # optional, default: "General"
    organizations = ["org-key-1"]
    datasources   = {                  # optional
      DS_PROMETHEUS = "prometheus-datasource-name"
    }
    overwrite     = true               # optional, default: true
    message       = "Commit message"   # optional
  }
}
```
