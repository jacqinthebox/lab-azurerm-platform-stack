# Control plane identity: manages the load balancer in the node subnet.
module "identity_control_plane" {
  source  = "Azure/avm-res-managedidentity-userassignedidentity/azurerm"
  version = "0.6.0"

  name                = "id-aks-${local.suffix}"
  location            = var.location
  resource_group_name = module.resource_group.name
  enable_telemetry    = false
  tags                = local.tags
}

# Kubelet identity, created before the cluster so AcrPull exists when nodes pull images.
module "identity_kubelet" {
  source  = "Azure/avm-res-managedidentity-userassignedidentity/azurerm"
  version = "0.6.0"

  name                = "id-kubelet-${local.suffix}"
  location            = var.location
  resource_group_name = module.resource_group.name
  enable_telemetry    = false
  tags                = local.tags
}

resource "azurerm_role_assignment" "control_plane_network_contributor" {
  scope                = module.vnet.resource_id
  role_definition_name = "Network Contributor"
  principal_id         = module.identity_control_plane.principal_id
  principal_type       = "ServicePrincipal"
}

resource "azurerm_role_assignment" "control_plane_managed_identity_operator" {
  scope                = module.identity_kubelet.resource_id
  role_definition_name = "Managed Identity Operator"
  principal_id         = module.identity_control_plane.principal_id
  principal_type       = "ServicePrincipal"
}
