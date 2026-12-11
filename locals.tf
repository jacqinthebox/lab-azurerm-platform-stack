locals {
  suffix = "${var.workload}-${var.environment}-${var.region_code}-${var.instance}"
  # Key Vault and ACR names are global: add a random part.
  unique = "${var.workload}${var.environment}${var.region_code}${random_string.unique.result}"
  tags = merge(var.tags, {
    stack = "lab-azurerm-platform-stack"
  })
}

data "azurerm_client_config" "current" {}

resource "random_string" "unique" {
  length  = 4
  lower   = true
  numeric = true
  special = false
  upper   = false
}
