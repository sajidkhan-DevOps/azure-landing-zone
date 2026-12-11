variable "prefix" {
  type = string
}

variable "location" {
  type = string
}

variable "location_short" {
  type = string
}

variable "subscription_id" {
  type = string
}

variable "retention_in_days" {
  description = "How long logs are kept."
  type        = number
  default     = 30
}

variable "daily_quota_gb" {
  description = "Daily ingestion cap to keep costs under control."
  type        = number
  default     = 1
}

variable "tags" {
  type    = map(string)
  default = {}
}
