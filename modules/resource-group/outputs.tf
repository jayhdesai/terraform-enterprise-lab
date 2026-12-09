output "resource_group_id" {
  description = "ID of the resource group"
  value       = azurerm_resource_group.main.id
}

output "resource_group_name" {
  description = "Name of the Resource Group"
  value       = azurerm_resource_group.main.name
}

output "location" {
  description = "Azure Region of the Resource Group"
  value       = azurerm_resource_group.main.location
}
