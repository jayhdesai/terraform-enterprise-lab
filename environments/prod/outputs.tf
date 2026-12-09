output "resource_group_id" {
  description = "Production Resource Group ID"
  value       = module.resource_group.resource_group_id
}

output "resource_group_name" {
  description = "Production Resource Group name"
  value       = module.resource_group.resource_group_name
}

output "location" {
  description = "Production Resource Group Location"
  value       = module.resource_group.location
}
