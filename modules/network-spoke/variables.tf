variable "prefix" {
  description = "Short name used in every resource name."
  type        = string
}

variable "name" {
  description = "Spoke name, e.g. 'dev' or 'prod'."
  type        = string
}

variable "location" {
  description = "Azure region for the spoke."
  type        = string
}

variable "location_short" {
  description = "Short region code used in names."
  type        = string
}

variable "address_space" {
  description = "CIDR block for the spoke VNet. Must not overlap with the hub or other spokes."
  type        = string
}

variable "subnets" {
  description = "Map of subnet name => CIDR."
  type        = map(string)
}

variable "hub_vnet_id" {
  description = "ID of the hub VNet to peer with."
  type        = string
}

variable "hub_vnet_name" {
  description = "Name of the hub VNet."
  type        = string
}

variable "hub_resource_group_name" {
  description = "Resource group of the hub VNet."
  type        = string
}

variable "tags" {
  description = "Tags applied to every resource."
  type        = map(string)
  default     = {}
}
