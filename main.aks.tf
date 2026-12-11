module "aks" {
  source  = "Azure/avm-res-containerservice-managedcluster/azurerm"
  version = "0.9.0"

  name                = "aks-${local.suffix}"
  location            = var.location
  parent_id           = module.resource_group.resource_id
  node_resource_group = "rg-aks-${local.suffix}"
  dns_prefix          = "aks-${local.suffix}"
  kubernetes_version  = var.kubernetes_version
  enable_telemetry    = false
  tags                = local.tags

  # Free tier: no uptime SLA, enough for a lab.
  sku = {
    name = "Base"
    tier = "Free"
  }

  managed_identities = {
    system_assigned            = false
    user_assigned_resource_ids = [module.identity_control_plane.resource_id]
  }

  identity_profile = {
    kubeletidentity = {
      resource_id = module.identity_kubelet.resource_id
    }
  }

  # Public API server, open only to the allowed IP ranges.
  api_server_access_profile = {
    enable_private_cluster = false
    authorized_ip_ranges   = var.allowed_ip_ranges
  }

  # Entra ID login with Azure RBAC; no local admin kubeconfig.
  aad_profile = {
    managed                = true
    enable_azure_rbac      = true
    admin_group_object_ids = var.admin_group_object_ids
  }
  disable_local_accounts = true

  addon_profile_oms_agent = {
    enabled = true
    config = {
      log_analytics_workspace_resource_id = module.log_analytics.resource_id
      use_aad_auth                        = true
    }
  }

  oidc_issuer_profile = {
    enabled = true
  }
  security_profile = {
    workload_identity = {
      enabled = true
    }
  }

  auto_upgrade_profile = {
    upgrade_channel         = "patch"
    node_os_upgrade_channel = "NodeImage"
  }

  # CNI Overlay with Cilium, the same as the composition.
  network_profile = {
    network_plugin      = "azure"
    network_plugin_mode = "overlay"
    network_dataplane   = "cilium"
    network_policy      = "cilium"
    pod_cidr            = "10.240.0.0/16"
    service_cidr        = "10.250.0.0/16"
    dns_service_ip      = "10.250.0.10"
    outbound_type       = "loadBalancer"
    load_balancer_sku   = "standard"
  }

  # One small pool without taints: system pods and workloads share it.
  default_agent_pool = {
    name                = "system"
    mode                = "System"
    vm_size             = var.node_pool.vm_size
    os_sku              = "AzureLinux"
    os_disk_size_gb     = 64
    enable_auto_scaling = true
    min_count           = var.node_pool.min_count
    max_count           = var.node_pool.max_count
    count_of            = var.node_pool.min_count
    max_pods            = 110
    vnet_subnet_id      = module.vnet.subnets["nodes"].resource_id
    upgrade_settings = {
      max_surge = "33%"
    }
  }

  depends_on = [
    azurerm_role_assignment.control_plane_network_contributor,
    azurerm_role_assignment.control_plane_managed_identity_operator,
    module.acr,
  ]
}

# The caller and the admin groups can use kubectl with Entra ID.
resource "azurerm_role_assignment" "caller_cluster_admin" {
  scope                = module.aks.resource_id
  role_definition_name = "Azure Kubernetes Service RBAC Cluster Admin"
  principal_id         = data.azurerm_client_config.current.object_id
}

resource "azurerm_role_assignment" "admin_cluster_admin" {
  for_each = toset(var.admin_group_object_ids)

  scope                = module.aks.resource_id
  role_definition_name = "Azure Kubernetes Service RBAC Cluster Admin"
  principal_id         = each.value
  principal_type       = "Group"
}
