# Public workspace for Container Insights; no AMPLS in the lab.
module "log_analytics" {
  source  = "Azure/avm-res-operationalinsights-workspace/azurerm"
  version = "0.7.0"

  name                                                 = "log-${local.suffix}"
  location                                             = var.location
  parent_id                                            = module.resource_group.resource_id
  log_analytics_workspace_sku                          = "PerGB2018"
  log_analytics_workspace_retention_in_days            = 30
  log_analytics_workspace_daily_quota_gb               = 1
  log_analytics_workspace_internet_ingestion_enabled   = "true"
  log_analytics_workspace_internet_query_enabled       = "true"
  log_analytics_workspace_local_authentication_enabled = false
  enable_telemetry                                     = false
  tags                                                 = local.tags
}
