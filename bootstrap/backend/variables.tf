variable "resource_group_name" {
  description = "Resource group for Terraform remote state."
  type        = string
}

variable "location" {
  description = "Azure region for the remote-state infrastructure."
  type        = string
}

variable "storage_account_name" {
  description = "Globally unique Azure Storage Account name."
  type        = string
}

variable "principal_object_id" {
  description = "Object ID of the Azure identity that needs state access."
  type        = string
}
