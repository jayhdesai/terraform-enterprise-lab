output "resource_group_id" {
  description = "UAT Resource Group ID"
  value       = module.resource_group.resource_group_id
}

output "resource_group_name" {
  description = "UAT Resource Group name"
  value       = module.resource_group.resource_group_name
}

output "location" {
  description = "UAT Resource Group Location"
  value       = module.resource_group.location
}
