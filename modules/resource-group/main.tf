resource "azurerm_resource_group" "main" {
  name     = var.resource_group_name
  location = var.location

  tags = merge({
    Environment    = var.environment
    ManagedBy      = "Terraform"
    Project        = "Enterprise-Terraform-Lab"
    Purpose        = var.configuration.purpose
    Criticality    = var.configuration.criticality
    CostCenter     = var.configuration.cost_center
    BackupRequired = lower(var.environment) == "prod" ? "true" : "false"
    SupportTier    = lower(var.environment) == "prod" ? "Tier-1" : "Tier-2"
    BusinessUnit   = var.business_unit
    },
    var.tags
  )
}
