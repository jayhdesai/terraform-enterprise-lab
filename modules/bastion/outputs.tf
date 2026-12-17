output "bastion_id" {
  description = "Resource ID of Azure Bastion"
  value       = azurerm_bastion_host.main.id
}

output "bastion_name" {
  description = "Name of Azure Bastion"
  value       = azurerm_bastion_host.main.name
}

output "public_ip_address" {
  description = "Public IP address assigned to Azure Bastion"
  value       = azurerm_public_ip.main.ip_address
}
