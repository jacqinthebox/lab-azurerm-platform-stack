module "nsg_nodes" {
  source  = "Azure/avm-res-network-networksecuritygroup/azurerm"
  version = "0.7.0"

  name             = "nsg-nodes-${local.suffix}"
  location         = var.location
  parent_id        = module.resource_group.resource_id
  enable_telemetry = false
  tags             = local.tags
}

module "vnet" {
  source  = "Azure/avm-res-network-virtualnetwork/azurerm"
  version = "0.23.0"

  name             = "vnet-${local.suffix}"
  location         = var.location
  parent_id        = module.resource_group.resource_id
  address_space    = [var.vnet_cidr]
  enable_telemetry = false
  tags             = local.tags

  subnets = {
    nodes = {
      name             = "snet-nodes-${local.suffix}"
      address_prefixes = [var.node_subnet_cidr]
      network_security_group = {
        id = module.nsg_nodes.resource_id
      }
    }
  }
}
