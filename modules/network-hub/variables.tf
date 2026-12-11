variable "prefix" {
  description = "Short name used in every resource name, e.g. 'lz'."
  type        = string
}

variable "location" {
  description = "Azure region for the hub."
  type        = string
}

variable "location_short" {
  description = "Short region code used in names, e.g. 'cin' for Central India."
  type        = string
}

variable "address_space" {
  description = "CIDR block for the hub VNet."
  type        = string
}

variable "tags" {
  description = "Tags applied to every resource."
  type        = map(string)
  default     = {}
}
