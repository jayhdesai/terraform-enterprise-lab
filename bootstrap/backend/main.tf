resource "azurerm_resource_group" "state" {
  name     = var.resource_group_name
  location = var.location

  tags = {
    Environment = "Management"
    Project     = "Enterprise-Terraform-Lab"
    ManagedBy   = "Terraform"
    Purpose     = "Terraform Remote State"
  }
}

resource "azurerm_storage_account" "state" {
  name                     = var.storage_account_name
  resource_group_name      = azurerm_resource_group.state.name
  location                 = azurerm_resource_group.state.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  account_kind             = "StorageV2"

  min_tls_version                 = "TLS1_2"
  https_traffic_only_enabled      = true
  allow_nested_items_to_be_public = false
  shared_access_key_enabled       = false
  default_to_oauth_authentication = true
  local_user_enabled              = false

  blob_properties {
    versioning_enabled = true

    delete_retention_policy {
      days = 30
    }

    container_delete_retention_policy {
      days = 30
    }
  }

  network_rules {
    default_action = "Deny"
    bypass         = ["AzureServices"]
    ip_rules       = ["110.226.182.239"]
  }

  tags = {
    Environment = "Management"
    Project     = "Enterprise-Terraform-Lab"
    ManagedBy   = "Terraform"
    Purpose     = "Terraform Remote State"
  }
}

resource "azurerm_storage_container" "state" {
  name                  = "tfstate"
  storage_account_id    = azurerm_storage_account.state.id
  container_access_type = "private"
}

resource "azurerm_role_assignment" "state_access" {
  scope                = azurerm_storage_account.state.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = var.principal_object_id
}


# Reuse the existing Dev Log Analytics workspace for backend diagnostics.
data "azurerm_log_analytics_workspace" "dev" {
  name                = "law-jay-dev"
  resource_group_name = "rg-jay-enterprise-dev"
}

# Monitor Terraform remote-state Blob operations.
resource "azurerm_monitor_diagnostic_setting" "state_blob_diagnostics" {
  name                       = "diag-tfstate-blob"
  target_resource_id         = "${azurerm_storage_account.state.id}/blobServices/default"
  log_analytics_workspace_id = data.azurerm_log_analytics_workspace.dev.id

  enabled_log {
    category = "StorageRead"
  }

  enabled_log {
    category = "StorageWrite"
  }

  enabled_log {
    category = "StorageDelete"
  }
}

# Monitor Terraform remote-state Queue operations.
resource "azurerm_monitor_diagnostic_setting" "state_queue_diagnostics" {
  name                       = "diag-tfstate-queue"
  target_resource_id         = "${azurerm_storage_account.state.id}/queueServices/default"
  log_analytics_workspace_id = data.azurerm_log_analytics_workspace.dev.id

  enabled_log {
    category = "StorageRead"
  }

  enabled_log {
    category = "StorageWrite"
  }

  enabled_log {
    category = "StorageDelete"
  }
}
