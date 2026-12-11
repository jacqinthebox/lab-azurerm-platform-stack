variable "subscription_id" {
  type        = string
  description = "Subscription for the lab."
}

variable "tenant_id" {
  type        = string
  description = "Entra ID tenant of the subscription."
}

variable "workload" {
  type        = string
  description = "Short workload name, used in resource names."
  default     = "lab"
}

variable "environment" {
  type        = string
  description = "Environment name, used in resource names."
  default     = "dev"
}

variable "location" {
  type        = string
  description = "Azure region."
  default     = "westeurope"
}

variable "region_code" {
  type        = string
  description = "Short region code, used in resource names."
  default     = "we"
}

variable "instance" {
  type        = string
  description = "Instance number, used in resource names."
  default     = "01"
}

variable "tags" {
  type        = map(string)
  description = "Tags for all resources."
  default     = {}
}

variable "allowed_ip_ranges" {
  type        = list(string)
  description = "Public IP ranges (CIDR) that can reach the API server and the Key Vault."
}

variable "admin_group_object_ids" {
  type        = list(string)
  description = "Entra ID groups that get cluster admin rights."
  default     = []
}

variable "vnet_cidr" {
  type        = string
  description = "Address space of the lab VNet."
  default     = "10.100.0.0/16"
}

variable "node_subnet_cidr" {
  type        = string
  description = "Node subnet inside the VNet."
  default     = "10.100.0.0/24"
}

variable "kubernetes_version" {
  type        = string
  description = "Kubernetes minor version; patches follow the patch upgrade channel."
  default     = "1.36"
}

variable "node_pool" {
  type = object({
    vm_size   = optional(string, "Standard_D4as_v5")
    min_count = optional(number, 1)
    max_count = optional(number, 3)
  })
  description = "The single node pool."
  default     = {}
}

variable "gitops" {
  type = object({
    repository_url = string
    branch         = optional(string, "main")
    path           = optional(string, "./gitops/overlays")
    secret_name    = optional(string)
    layers = list(object({
      name       = string
      path       = optional(string)
      depends_on = optional(list(string), [])
      timeout    = optional(number, 300)
    }))
  })
  description = "Flux source and layers. secret_name is the cluster secret for a private repo. Null skips Flux configuration."
  default     = null
}

variable "workload_identity_bindings" {
  type = map(object({
    namespace            = string
    service_account      = string
    flux_substitution    = optional(string)
    resource_group_roles = optional(list(string), [])
  }))
  description = "Workload identities keyed by name. flux_substitution exposes the client ID to Flux."
  default     = {}
}
