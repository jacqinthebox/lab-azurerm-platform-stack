# One resource group for the whole lab; AKS manages the nodes in rg-aks-<suffix>.
module "resource_group" {
  source  = "Azure/avm-res-resources-resourcegroup/azurerm"
  version = "0.5.0"

  name             = "rg-${local.suffix}"
  location         = var.location
  enable_telemetry = false
  tags             = local.tags
}
