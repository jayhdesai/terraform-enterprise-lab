variable "resource_group_name" {
  description = "UAT Resource Group name"
  type        = string
}
variable "location" {
  description = "Azure deployment region"
  type        = string
}
variable "environment" {
  description = "UAT environment"
  type        = string
  default     = "uat"
}
