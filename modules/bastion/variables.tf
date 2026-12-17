variable "name" {
  description = "Name of the Azure Bastion host"
  type        = string
}

variable "location" {
  description = "Azure region for Bastion"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group for Bastion resources"
  type        = string
}


variable "bastion_subnet_id" {
  description = "ID of the dedicated Azure Bastion subnet"
  type        = string
}

variable "tags" {
  description = "Tags applied to Bastion resources"
  type        = map(string)
  default     = {}
}
