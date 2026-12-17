moved {
  from = module.compute
  to   = module.compute["web-01"]
}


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

  nsg_name                      = "nsg-jay-dev"
  location                      = var.location
  resource_group_name           = module.resource_group.resource_group_name
  vnet_name                     = "vnet-jay-dev"
  vnet_address_space            = ["10.20.0.0/16"]
  subnet_name                   = "snet-jay-dev"
  subnet_address_prefix         = "10.20.1.0/24"
  nic_name                      = "nic-jay-dev-01"
  secondary_nic_name            = "nic-jay-dev-02"
  enable_bastion_subnet         = true
  bastion_subnet_address_prefix = "10.20.2.0/26"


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
    },
    {
      name                       = "allow-ssh-from-bastion"
      priority                   = 120
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "22"
      source_address_prefix      = "10.20.2.0/26"
      destination_address_prefix = "*"
    }
  ]
}

module "compute" {
  source = "../../modules/compute"
  for_each = {
    web-01 = {
      vm_name              = "vm-jay-dev-01"
      vm_size              = "Standard_D2s_v5"
      network_interface_id = module.networking.nic_id
    }
    web-02 = {
      vm_name              = "vm-jay-dev-02"
      vm_size              = "Standard_D2s_v5"
      network_interface_id = module.networking.secondary_nic_id
    }
  }
  vm_name             = each.value.vm_name
  resource_group_name = module.resource_group.resource_group_name
  location            = var.location
  vm_size             = each.value.vm_size
  admin_username      = "azureadmin"


  network_interface_id = each.value.network_interface_id

  admin_ssh_public_key       = var.admin_ssh_public_key
  allow_extension_operations = true
}

module "bastion" {
  source              = "../../modules/bastion"
  name                = "bas-jay-dev"
  location            = var.location
  resource_group_name = module.resource_group.resource_group_name
  bastion_subnet_id   = module.networking.bastion_subnet_id

  tags = {
    Environment = "dev"
    ManagedBy   = "Terraform"
    Project     = "Enterprise-Terraform-Lab"
    Owner       = "Jay"
  }
}

module "monitoring" {
  source = "../../modules/monitoring"

  workspace_name      = "law-jay-dev"
  location            = var.location
  resource_group_name = module.resource_group.resource_group_name

  vms = {
    web-01 = {
      resource_id   = module.compute["web-01"].vm_id
      alert_name    = "alert-jay-dev-vm-cpu"
      cpu_threshold = 80
      severity      = 2
    }

    web-02 = {
      resource_id   = module.compute["web-02"].vm_id
      alert_name    = "alert-jay-dev-vm-02-cpu"
      cpu_threshold = 80
      severity      = 2
    }
  }
  dcr_name            = "dcr-jay-dev-linux"
  alert_email_address = "jaydesai2012@gmail.com"

  tags = {
    Environment = "dev"
    ManagedBy   = "Terraform"
    Project     = "Enterprise-Terraform-Lab"
    Owner       = "Jay"
  }

}
