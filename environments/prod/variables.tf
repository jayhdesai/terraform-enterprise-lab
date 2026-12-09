variable "resource_group_name" {
  description = "Production Resource Group name"
  type        = string
}

variable "location" {
  description = "Azure deployment region"
  type        = string
}

variable "environment" {
  description = "Production environment"
  type        = string
  default     = "prod"
}
