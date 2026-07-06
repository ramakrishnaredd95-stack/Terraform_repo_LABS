output "nsg_id" {
  value = azurerm_network_security_group.nsg.id
}

output "nsg_name" {
  value = azurerm_network_security_group.nsg.name
}

output "nsg_rule_ids" {
  description = "Map of NSG rule names to their IDs"
  value = {
    for rule_name, rule in azurerm_network_security_rule.rule :
    rule_name => rule.id
  }
}