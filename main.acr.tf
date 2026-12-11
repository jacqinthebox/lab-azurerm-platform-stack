# Basic SKU: cheap, public, no private endpoints or zone redundancy.
module "acr" {
  source  = "Azure/avm-res-containerregistry-registry/azurerm"
  version = "0.9.0"

  name                    = "cr${local.unique}"
  location                = var.location
  resource_group_name     = module.resource_group.name
  sku                     = "Basic"
  zone_redundancy_enabled = false
  enable_telemetry        = false
  tags                    = local.tags

  role_assignments = {
    kubelet_acr_pull = {
      role_definition_id_or_name = "AcrPull"
      principal_id               = module.identity_kubelet.principal_id
      principal_type             = "ServicePrincipal"
    }
    caller_acr_push = {
      role_definition_id_or_name = "AcrPush"
      principal_id               = data.azurerm_client_config.current.object_id
    }
  }
}
