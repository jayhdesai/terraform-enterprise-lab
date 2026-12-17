output "resource_group_name" {
  description = "Remote-state resource group."
  value       = azurerm_resource_group.state.name
}

output "storage_account_name" {
  description = "Remote-state storage account."
  value       = azurerm_storage_account.state.name
}

output "storage_container_name" {
  description = "Remote-state blob container."
  value       = azurerm_storage_container.state.name
}

output "storage_account_id" {
  description = "Remote-state storage account resource ID."
  value       = azurerm_storage_account.state.id
}
