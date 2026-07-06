resource "azurerm_virtual_network" "vnet" {
  name = var.vnet_name
  address_space = var.address_space
  resource_group_name = var.resource_group_name
  location = var.rg_location

}

resource "azurerm_subnet" "sub" {
  name = var.sub_name
  address_prefixes = var.sub_ipaddress
  resource_group_name = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnet.name
  
}