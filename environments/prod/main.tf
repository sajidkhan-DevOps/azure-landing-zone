locals {
  tags = {
    environment = "shared"
    owner       = var.owner
    managed_by  = "terraform"
    project     = "landing-zone"
  }
}

module "monitoring" {
  source = "../../modules/monitoring"

  prefix          = var.prefix
  location        = var.location
  location_short  = var.location_short
  subscription_id = var.subscription_id
  tags            = local.tags
}

module "hub" {
  source = "../../modules/network-hub"

  prefix         = var.prefix
  location       = var.location
  location_short = var.location_short
  address_space  = var.hub_address_space
  tags           = local.tags
}

module "spokes" {
  source   = "../../modules/network-spoke"
  for_each = var.spokes

  prefix                  = var.prefix
  name                    = each.key
  location                = var.location
  location_short          = var.location_short
  address_space           = each.value.address_space
  subnets                 = each.value.subnets
  hub_vnet_id             = module.hub.vnet_id
  hub_vnet_name           = module.hub.vnet_name
  hub_resource_group_name = module.hub.resource_group_name
  tags                    = merge(local.tags, { environment = each.key })
}

module "policy" {
  source = "../../modules/policy"

  subscription_id   = var.subscription_id
  location          = var.location
  allowed_locations = var.allowed_locations
  required_tags     = ["environment", "owner"]
}

module "rbac" {
  source = "../../modules/rbac"

  assignments = {
    for k, v in var.role_assignments : k => {
      scope        = v.scope == "subscription" ? "/subscriptions/${var.subscription_id}" : v.scope
      role         = v.role
      principal_id = v.principal_id
    }
  }
}
