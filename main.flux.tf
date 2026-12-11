# Flux through the AKS extension, so multi-tenancy matches the real clusters.
resource "azurerm_kubernetes_cluster_extension" "flux" {
  name           = "flux"
  cluster_id     = module.aks.resource_id
  extension_type = "microsoft.flux"

  depends_on = [module.aks]
}

# A private repo needs the cluster secret named in gitops.secret_name.
# Create it with kubectl, so the PAT is never in Terraform state.
resource "azurerm_kubernetes_flux_configuration" "gitops" {
  count = var.gitops == null ? 0 : 1

  name       = "gitops"
  cluster_id = module.aks.resource_id
  namespace  = "flux-system"
  scope      = "cluster"

  git_repository {
    url                  = var.gitops.repository_url
    reference_type       = "branch"
    reference_value      = var.gitops.branch
    local_auth_reference = var.gitops.secret_name
  }

  dynamic "kustomizations" {
    for_each = var.gitops.layers
    content {
      name                       = kustomizations.value.name
      path                       = "${var.gitops.path}/${coalesce(kustomizations.value.path, kustomizations.value.name)}"
      depends_on                 = kustomizations.value.depends_on
      timeout_in_seconds         = kustomizations.value.timeout
      sync_interval_in_seconds   = 180
      retry_interval_in_seconds  = 180
      garbage_collection_enabled = true

      post_build {
        substitute = merge(
          {
            CLUSTER_NAME          = module.aks.name
            AZURE_TENANT_ID       = var.tenant_id
            AZURE_SUBSCRIPTION_ID = var.subscription_id
          },
          {
            for name, binding in var.workload_identity_bindings :
            binding.flux_substitution => module.identity_workload[name].client_id
            if binding.flux_substitution != null
          }
        )
      }
    }
  }

  depends_on = [azurerm_kubernetes_cluster_extension.flux]
}
