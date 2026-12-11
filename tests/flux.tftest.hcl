mock_provider "azurerm" {}
mock_provider "azapi" {}

# The AVM modules are fixed, so the test checks only the wiring of this stack.
override_module {
  target = module.resource_group
  outputs = {
    name        = "rg-lab-dev-we-01"
    resource_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-lab-dev-we-01"
  }
}

override_module {
  target = module.aks
  outputs = {
    resource_id                    = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-lab-dev-we-01/providers/Microsoft.ContainerService/managedClusters/aks-lab-dev-we-01"
    name                           = "aks-lab-dev-we-01"
    oidc_issuer_profile_issuer_url = "https://westeurope.oic.prod-aks.azure.com/00000000-0000-0000-0000-000000000000/11111111-1111-1111-1111-111111111111/"
  }
}

override_module {
  target = module.identity_workload
  outputs = {
    client_id = "33333333-3333-3333-3333-333333333333"
  }
}

override_module {
  target = module.identity_control_plane
  outputs = {
    resource_id  = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-lab-dev-we-01/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id-aks-lab-dev-we-01"
    principal_id = "44444444-4444-4444-4444-444444444444"
  }
}

override_module {
  target = module.identity_kubelet
  outputs = {
    resource_id  = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-lab-dev-we-01/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id-kubelet-lab-dev-we-01"
    principal_id = "55555555-5555-5555-5555-555555555555"
  }
}

override_module {
  target = module.nsg_nodes
  outputs = {
    resource_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-lab-dev-we-01/providers/Microsoft.Network/networkSecurityGroups/nsg-nodes-lab-dev-we-01"
  }
}

override_module {
  target = module.vnet
  outputs = {
    resource_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-lab-dev-we-01/providers/Microsoft.Network/virtualNetworks/vnet-lab-dev-we-01"
    subnets = {
      nodes = {
        resource_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-lab-dev-we-01/providers/Microsoft.Network/virtualNetworks/vnet-lab-dev-we-01/subnets/snet-nodes-lab-dev-we-01"
      }
    }
  }
}

override_module {
  target = module.acr
  outputs = {
    login_server = "crlabdevwe01.azurecr.io"
  }
}

override_module {
  target = module.key_vault
  outputs = {
    uri = "https://kv-lab-dev-we-01.vault.azure.net/"
  }
}

override_module {
  target = module.log_analytics
  outputs = {
    resource_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-lab-dev-we-01/providers/Microsoft.OperationalInsights/workspaces/log-lab-dev-we-01"
  }
}

variables {
  subscription_id   = "00000000-0000-0000-0000-000000000000"
  tenant_id         = "11111111-1111-1111-1111-111111111111"
  allowed_ip_ranges = ["203.0.113.10/32"]
  gitops = {
    repository_url = "https://github.com/example/lab-configuration.git"
    layers = [
      { name = "controllers", path = "common/controllers" },
    ]
  }
  workload_identity_bindings = {
    crossplane = {
      namespace         = "crossplane-system"
      service_account   = "provider-azure-storage"
      flux_substitution = "CROSSPLANE_CLIENT_ID"
    }
  }
}

run "flux_reads_public_repo_with_substitutions" {
  command = plan

  assert {
    condition     = azurerm_kubernetes_flux_configuration.gitops[0].git_repository[0].local_auth_reference == null
    error_message = "A public repo needs no cluster secret."
  }

  assert {
    condition = alltrue([
      for k in azurerm_kubernetes_flux_configuration.gitops[0].kustomizations :
      k.post_build[0].substitute["CLUSTER_NAME"] == "aks-lab-dev-we-01" &&
      k.post_build[0].substitute["CROSSPLANE_CLIENT_ID"] == "33333333-3333-3333-3333-333333333333"
    ])
    error_message = "Flux substitutes the cluster name and the workload identity client IDs."
  }
}
