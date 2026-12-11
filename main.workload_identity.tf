# One identity per binding, federated with a Kubernetes service account.
# Optional roles are assigned on the lab resource group.
module "identity_workload" {
  source   = "Azure/avm-res-managedidentity-userassignedidentity/azurerm"
  version  = "0.6.0"
  for_each = var.workload_identity_bindings

  name                = "id-${each.key}-${local.suffix}"
  location            = var.location
  resource_group_name = module.resource_group.name
  enable_telemetry    = false
  tags                = local.tags

  federated_identity_credentials = {
    aks = {
      name     = "fc-${each.key}-${var.environment}"
      audience = ["api://AzureADTokenExchange"]
      issuer   = module.aks.oidc_issuer_profile_issuer_url
      subject  = "system:serviceaccount:${each.value.namespace}:${each.value.service_account}"
    }
  }

  outbound_role_assignments = {
    for role in each.value.resource_group_roles : role => {
      role_definition_id_or_name = role
      scope                      = module.resource_group.resource_id
    }
  }
}
