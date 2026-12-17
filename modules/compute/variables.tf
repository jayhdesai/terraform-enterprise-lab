variable "vm_name" {
  description = "Name of the Virtual Machine"
  type        = string
}

variable "resource_group_name" {
  description = "Resource Group name"
  type        = string
}

variable "location" {
  description = "Azure Region"
  type        = string
}

variable "vm_size" {
  description = "Azure VM size"
  type        = string
  default     = "Standard_B2s"
}


variable "admin_username" {
  description = "Linux VM administrator username"
  type        = string
}


variable "network_interface_id" {
  description = "Network Interface ID for the VM"
  type        = string
}

variable "admin_ssh_public_key" {
  description = "SSH public key for Linux VM authentication"
  type        = string
}

variable "allow_extension_operations" {
  description = "Allow Azure VM extension operations"
  type        = bool
  default     = false
}
