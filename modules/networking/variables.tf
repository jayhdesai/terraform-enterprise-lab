variable "nsg_name" {
  description = "Name of the network security group"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the Resource Group"
  type        = string
}

variable "security_rules" {
  description = "List of configurable NSG security rules"

  type = list(object({
    name                       = string
    priority                   = number
    direction                  = string
    access                     = string
    protocol                   = string
    source_port_range          = string
    destination_port_range     = string
    source_address_prefix      = string
    destination_address_prefix = string
    }
    )
  )
  default = []

  validation {
    condition = alltrue([
      for rule in var.security_rules :
      rule.priority >= 100 && rule.priority <= 4096
    ])
    error_message = "NSG rule priority must be between 100 and 4096"
  }

  validation {
    condition = length(distinct([
      for rule in var.security_rules : rule.priority
    ])) == length(var.security_rules)

    error_message = "Each NSG security rule must have a unique priority."
  }

  validation {
    condition = alltrue([
      for rule in var.security_rules :
      contains(["Inbound", "Outbound"], rule.direction)
    ])

    error_message = "Direction must be Inbound or Outbound."
  }

  validation {
    condition = alltrue([
      for rule in var.security_rules :
      contains(["Allow", "Deny"], rule.access)
    ])

    error_message = "Access must be Allow or Deny."
  }

  validation {
    condition = length(distinct([
      for rule in var.security_rules : rule.name
    ])) == length(var.security_rules)
    error_message = "Each NSG security rule must have a unique name."
  }

  validation {
    condition = alltrue([
      for rule in var.security_rules :
      contains(["Tcp", "Udp", "Icmp", "Esp", "Ah", "*"], rule.protocol)
    ])
    error_message = "Protocol must be tcp, udp, Icmp, Esp, Ah, or *."
  }

  validation {
    condition = alltrue([
      for rule in var.security_rules :
      can(regex("^([*]|[0-9]{1,5}(-[0-9]{1,5})?)$", rule.source_port_range)) &&
      can(regex("^([*]|[0-9]{1,5}(-[0-9]{1,5})?)$", rule.destination_port_range))
    ])

    error_message = "NSG port values must be *, a valid port number, or a port range."
  }

  validation {
    condition = alltrue(flatten([
      for rule in var.security_rules : [
        for port_value in [
          rule.source_port_range,
          rule.destination_port_range
        ] :
        port_value == "*" ? true : can(
          alltrue([
            for port in split("-", port_value) :
            tonumber(port) >= 0 && tonumber(port) <= 65535
          ]) &&
          (
            length(split("-", port_value)) == 1 ||
            tonumber(split("-", port_value)[0]) <= tonumber(split("-", port_value)[1])
          )
        )
      ]
    ]))

    error_message = "Ports must be between 0 and 65535, and port ranges must be in ascending order."
  }

}

variable "vnet_name" {
  description = "Name of the Virtual Network"
  type        = string
}

variable "vnet_address_space" {
  description = "Address space of the Virtual Network"
  type        = list(string)
}

variable "subnet_name" {
  description = "Name of the subnet"
  type        = string
}

variable "subnet_address_prefix" {
  description = "Address prefix of the subnet"
  type        = string
}

variable "nic_name" {
  description = "Name of the Network Interface"
  type        = string
}

variable "secondary_nic_name" {
  description = "Name of the Secondary Network Interface"
  type        = string
  default     = null
}


variable "enable_bastion_subnet" {
  description = "Whether to create dedicated Azure Bastion subnet"
  type        = bool
  default     = false
}

variable "bastion_subnet_address_prefix" {
  description = "Address prefix reserved for Azure bastion"
  type        = string
  default     = "10.20.2.0/26"
}
