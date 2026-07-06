output "virtualNW_name" {
    value = azurerm_virtual_network.vnet.name
  
}

output "virtualnetwork_id" {
    value = azurerm_virtual_network.vnet.id
  
}

output "sub_id" {
    value = azurerm_subnet.sub.id
}

output "debug_rg_name" {
  value = var.rg_name
}