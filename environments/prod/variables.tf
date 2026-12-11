variable "subscription_id" {
  description = "Target Azure subscription."
  type        = string
}

variable "prefix" {
  description = "Short name used in resource names."
  type        = string
  default     = "lz"
}

variable "owner" {
  description = "Owner tag value."
  type        = string
}

variable "location" {
  description = "Primary Azure region."
  type        = string
  default     = "centralindia"
}

variable "location_short" {
  description = "Short region code used in names."
  type        = string
  default     = "cin"
}

variable "allowed_locations" {
  description = "Regions where resources may be created."
  type        = list(string)
  default     = ["centralindia", "southindia"]
}

variable "hub_address_space" {
  description = "CIDR for the hub VNet."
  type        = string
  default     = "10.0.0.0/22"
}

variable "spokes" {
  description = "Spoke networks, one per workload or environment."
  type = map(object({
    address_space = string
    subnets       = map(string)
  }))
  default = {
    dev = {
      address_space = "10.1.0.0/22"
      subnets = {
        app  = "10.1.0.0/24"
        data = "10.1.1.0/24"
      }
    }
    prod = {
      address_space = "10.2.0.0/22"
      subnets = {
        app  = "10.2.0.0/24"
        data = "10.2.1.0/24"
      }
    }
  }
}

variable "role_assignments" {
  description = "RBAC assignments. Use scope = \"subscription\" for the whole subscription."
  type = map(object({
    scope        = string
    role         = string
    principal_id = string
  }))
  default = {}
}
