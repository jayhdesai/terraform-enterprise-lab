variable "workspace_name" {
  description = "Name of the log Analytics Workspace"
  type        = string
}

variable "location" {
  description = "Azure region for Monitoring resources"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group for monitoring resources"
  type        = string
}

variable "tags" {
  description = "Tags applied to monitoring resource"
  type        = map(string)
  default     = {}
}

variable "dcr_name" {
  description = "Name of the Linux Data Collection Rule"
  type        = string
}

variable "dcr_description" {
  description = "Description of the Linux monitoring Rule"
  type        = string
  default     = "Linux VM monitoring through Azure Monitor Agent"
}

variable "dcr_kind" {
  description = "Data collection rule kind"
  type        = string
  default     = "Linux"
}



variable "alert_email_address" {
  description = "Email address that receives Azure Monitor alert notifications"
  type        = string
}

variable "vms" {
  description = "Virtual machines monitored by CPU metric alerts"
  type = map(object({
    resource_id   = string
    alert_name    = string
    cpu_threshold = number
    severity      = number
  }))
}
