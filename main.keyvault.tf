# RBAC mode, reachable only from the allowed IP ranges.
# No purge protection, so terraform destroy removes it completely.
module "key_vault" {
  source  = "Azure/avm-res-keyvault-vault/azurerm"
  version = "0.13.2"

  name                       = "kv-${local.unique}"
  location                   = var.location
  parent_id                  = module.resource_group.resource_id
  tenant_id                  = var.tenant_id
  sku_name                   = "standard"
  purge_protection_enabled   = false
  soft_delete_retention_days = 7
  enable_telemetry           = false
  tags                       = local.tags

  network_acls = {
    bypass         = "AzureServices"
    default_action = "Deny"
    ip_rules       = var.allowed_ip_ranges
  }

  role_assignments = {
    caller_secrets_officer = {
      role_definition_id_or_name = "Key Vault Secrets Officer"
      principal_id               = data.azurerm_client_config.current.object_id
    }
  }
}
