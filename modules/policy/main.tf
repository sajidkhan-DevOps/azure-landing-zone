locals {
  scope = "/subscriptions/${var.subscription_id}"

  # Built-in Azure Policy definitions
  allowed_locations_id = "/providers/Microsoft.Authorization/policyDefinitions/e56962a6-4747-49cd-b67b-bf8b01975c4c"
  require_rg_tag_id    = "/providers/Microsoft.Authorization/policyDefinitions/96670d01-0a4d-4649-9c89-2d3abc0a5025"
  inherit_rg_tag_id    = "/providers/Microsoft.Authorization/policyDefinitions/ea3f2387-9b95-492a-a190-fcdc54f7b070"
}

resource "azurerm_subscription_policy_assignment" "allowed_locations" {
  name                 = "allowed-locations"
  display_name         = "Resources can only be created in approved regions"
  subscription_id      = local.scope
  policy_definition_id = local.allowed_locations_id

  parameters = jsonencode({
    listOfAllowedLocations = { value = var.allowed_locations }
  })
}

resource "azurerm_subscription_policy_assignment" "require_rg_tag" {
  for_each = toset(var.required_tags)

  name                 = "require-rg-tag-${each.value}"
  display_name         = "Resource groups must have the '${each.value}' tag"
  subscription_id      = local.scope
  policy_definition_id = local.require_rg_tag_id

  parameters = jsonencode({
    tagName = { value = each.value }
  })
}

# Resources inherit the tag from their resource group, so cost reports stay clean.
resource "azurerm_subscription_policy_assignment" "inherit_rg_tag" {
  for_each = toset(var.required_tags)

  name                 = "inherit-rg-tag-${each.value}"
  display_name         = "Inherit the '${each.value}' tag from the resource group"
  subscription_id      = local.scope
  policy_definition_id = local.inherit_rg_tag_id
  location             = var.location

  identity {
    type = "SystemAssigned"
  }

  parameters = jsonencode({
    tagName = { value = each.value }
  })
}

# The remediation identity needs Tag Contributor to fix existing resources.
resource "azurerm_role_assignment" "inherit_rg_tag" {
  for_each = toset(var.required_tags)

  scope                = local.scope
  role_definition_name = "Tag Contributor"
  principal_id         = azurerm_subscription_policy_assignment.inherit_rg_tag[each.key].identity[0].principal_id
}
