# Role assignments are passed in as a map so access is reviewed in code, not clicked in the portal.
resource "azurerm_role_assignment" "this" {
  for_each = var.assignments

  scope                = each.value.scope
  role_definition_name = each.value.role
  principal_id         = each.value.principal_id
}
