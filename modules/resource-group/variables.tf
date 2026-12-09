variable "resource_group_name" {
  description = "Name of the Azure Resource Group"
  type        = string
  validation {
    condition     = length(var.resource_group_name) >= 1 && length(var.resource_group_name) <= 90
    error_message = "Resource group name must be 1 and 90 characters."
  }
}

variable "location" {
  description = "Azure Region where the Resource Group will be deployed"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  validation {
    condition     = contains(["dev", "uat", "prod"], lower(var.environment))
    error_message = "Environment must be dev, uat or prod."
  }
}

