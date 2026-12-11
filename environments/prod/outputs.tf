output "hub_vnet_id" {
  value = module.hub.vnet_id
}

output "spoke_vnet_ids" {
  value = { for k, s in module.spokes : k => s.vnet_id }
}

output "log_analytics_workspace_id" {
  value = module.monitoring.workspace_id
}
