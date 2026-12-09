variable "resource_group_name" {
  description = "Development Resource Group name"
  type        = string
}

variable "location" {
  description = "Azure deployment region"
  type        = string
}

variable "environment" {
  description = "Development environment"
  type        = string
  default     = "dev"
}
