terraform {
  # avm-res-containerservice-managedcluster 0.9.0 needs azapi ~> 2.12.
  required_version = ">= 1.11.0"
  # Local state: this is a lab stack, not a deployed environment.
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "4.81.0"
    }
    azapi = {
      source  = "Azure/azapi"
      version = "2.13.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.5"
    }
  }
}
