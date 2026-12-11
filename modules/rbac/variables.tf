variable "assignments" {
  description = "Map of name => { scope, role, principal_id }."
  type = map(object({
    scope        = string
    role         = string
    principal_id = string
  }))
  default = {}
}
