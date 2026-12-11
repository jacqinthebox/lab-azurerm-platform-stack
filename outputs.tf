output "cluster_name" {
  description = "Name of the cluster."
  value       = module.aks.name
}

output "resource_group_name" {
  description = "Resource group of the lab."
  value       = module.resource_group.name
}

output "oidc_issuer_url" {
  description = "OIDC issuer of the cluster."
  value       = module.aks.oidc_issuer_profile_issuer_url
}

output "acr_login_server" {
  description = "Login server of the container registry."
  value       = module.acr.login_server
}

output "key_vault_uri" {
  description = "URI of the Key Vault."
  value       = module.key_vault.uri
}

output "workload_identity_client_ids" {
  description = "Client IDs keyed by workload identity binding name."
  value       = { for name, identity in module.identity_workload : name => identity.client_id }
}
