output "nsg_id" {
  description = "ID of the Network Security Group"
  value       = azurerm_network_security_group.main.id
}

output "nsg_name" {
  description = "Name of the Network Security Group"
  value       = azurerm_network_security_group.main.name
}

output "vnet_id" {
  description = "ID of the Virtual Network"
  value       = azurerm_virtual_network.main.id
}

output "subnet_id" {
  description = "ID of the subnet"
  value       = azurerm_subnet.main.id
}

output "nic_id" {
  description = "ID of the Network Interface"
  value       = azurerm_network_interface.main.id
}

output "bastion_subnet_id" {
  description = "ID of the dedicated Azure Bastion subnet"
  value       = try(azurerm_subnet.bastion[0].id, null)
}

output "secondary_nic_id" {
  description = "ID of the optional secondary Network Interface"
  value       = try(azurerm_network_interface.secondary[0].id, null)
}
