module "resource_group" {
  source = "../../modules/resource-group"

  resource_group_name = var.resource_group_name
  location            = var.location
  environment         = var.environment
  configuration = { purpose = "Web application hosting"
    criticality = "High"
    cost_center = "IT-DEV-01"
  }
  tags = {
    Owner      = "Jay"
    CostCenter = "IT-001"
    Department = "Engineering"
  }
}

module "networking" {
  source = "../../modules/networking"

  nsg_name              = "nsg-jay-dev"
  location              = var.location
  resource_group_name   = module.resource_group.resource_group_name
  vnet_name             = "vnet-jay-dev"
  vnet_address_space    = ["10.20.0.0/16"]
  subnet_name           = "snet-jay-dev"
  subnet_address_prefix = "10.20.1.0/24"
  nic_name              = "nic-jay-dev-01"

  security_rules = [
    {
      name                       = "allow-ssh"
      priority                   = 100
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "22"
      source_address_prefix      = "40.77.178.43/32"
      destination_address_prefix = "*"
    },
    {
      name                       = "allow-http"
      priority                   = 110
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "80"
      source_address_prefix      = "40.77.167.20/32"
      destination_address_prefix = "*"
    }
  ]
}

module "compute" {
  source              = "../../modules/compute"
  vm_name             = "vm-jay-dev-01"
  resource_group_name = module.resource_group.resource_group_name
  location            = var.location
  vm_size             = "Standard_B2s"
  admin_username      = "azureadmin"

  network_interface_id = module.networking.nic_id

  admin_ssh_public_key = file("/home/jd/.ssh/ansible_key.pub")
}
