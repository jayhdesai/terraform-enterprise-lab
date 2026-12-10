variable "resource_group_name" {
  description = "Name of the Azure Resource Group"
  type        = string
  validation {
    condition = (length(var.resource_group_name) >= 1 && length(var.resource_group_name) <= 90 &&
    can(regex("^[a-zA-Z0-9._()-]+$", var.resource_group_name)))
    error_message = "Resource Group name must be 1-90 characters and contain only letters, numbers, periods, underscores, hyphens, or parentheses."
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

variable "tags" {
  description = "Additional tags for the Resource Group"
  type        = map(string)
  default     = {}
}

variable "configuration" {
  description = "optional Resource Group configuration"
  type = object({
    purpose     = optional(string, "General infrastructure")
    criticality = optional(string, "Medium")
    cost_center = optional(string, "NotAssigned")
  })
  default = {}
}

variable "business_unit" {
  description = "Business unit owning the resource group"
  type        = string
  default     = "General"
}
