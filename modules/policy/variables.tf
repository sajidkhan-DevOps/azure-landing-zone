variable "subscription_id" {
  description = "Subscription the policies are assigned to."
  type        = string
}

variable "location" {
  description = "Region for the policy managed identities."
  type        = string
}

variable "allowed_locations" {
  description = "Regions where resources are allowed."
  type        = list(string)
}

variable "required_tags" {
  description = "Tags every resource group must have."
  type        = list(string)
  default     = ["environment", "owner"]
}
