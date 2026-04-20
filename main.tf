terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }
}

provider "azurerm" {
  features {}
  
  skip_provider_registration = true
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
  default     = "kml_rg_main-7706de27e25448ff"
}

variable "location" {
  description = "Azure region for resources"
  type        = string
  default     = "eastus"
}

variable "app_name" {
  description = "Name of the application"
  type        = string
  default     = "nginx-app"
}

data "azurerm_resource_group" "rg" {
  name = var.resource_group_name
}

# Log Analytics Workspace for monitoring
# KodeKloud Playground: SKU must be PerGB2018, retention max 30 days
resource "azurerm_log_analytics_workspace" "logs" {
  name                = "logs-${var.app_name}"
  location            = data.azurerm_resource_group.rg.location
  resource_group_name = data.azurerm_resource_group.rg.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
}

# Container Apps Environment
# KodeKloud Playground: Environment name must be "container-app-env", only Consumption workload profile allowed
resource "azurerm_container_app_environment" "env" {
  name                           = "container-app-env"
  location                       = data.azurerm_resource_group.rg.location
  resource_group_name            = data.azurerm_resource_group.rg.name
  log_analytics_workspace_id     = azurerm_log_analytics_workspace.logs.id

  workload_profile {
    name             = "Consumption"
    workload_profile_type = "Consumption"
  }
}

# Container App with Nginx
resource "azurerm_container_app" "nginx" {
  name                         = var.app_name
  container_app_environment_id = azurerm_container_app_environment.env.id
  resource_group_name          = data.azurerm_resource_group.rg.name
  revision_mode                = "Single"

  template {
    container {
      name   = "nginx"
      image  = "nginx:latest"
      memory = "0.5Gi"
      cpu    = 0.25

      # Environment variables
      env {
        name  = "NGINX_HOST"
        value = "localhost"
      }

      # Liveness probe for health checks
      liveness_probe {
        transport = "HTTP"
        port      = 80
        path      = "/"
        
        interval_seconds        = 10
        failure_count_threshold = 3
      }

      # Readiness probe to determine if container is ready
      readiness_probe {
        transport = "HTTP"
        port      = 80
        path      = "/"
        
        interval_seconds        = 5
        failure_count_threshold = 3
      }
    }

    min_replicas = 1
    max_replicas = 2  # KodeKloud Playground: Max replicas limited to 2
  }

  ingress {
    external_enabled = true
    target_port      = 80
    transport        = "http"

    traffic_weight {
      latest_revision = true
      percentage      = 100
    }
  }

  tags = {
    environment = "dev"
    application = "nginx"
  }
}

output "container_app_url" {
  description = "URL to access the nginx application"
  value       = "https://${azurerm_container_app.nginx.ingress[0].fqdn}"
}

output "container_app_fqdn" {
  description = "FQDN of the container app"
  value       = azurerm_container_app.nginx.ingress[0].fqdn
}

output "resource_group" {
  description = "Resource group name"
  value       = data.azurerm_resource_group.rg.name
}
