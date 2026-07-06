resource "azurerm_resource_group" "rsg" {
  name     = var.rsg_name
  location = var.loc_name
  
}

resource "azurerm_virtual_network" "vnet" {
  name               = var.vnet_name
  address_space       = var.vnet_prefix
  location           = azurerm_resource_group.rsg.location
  resource_group_name = azurerm_resource_group.rsg.name
}

resource "azurerm_subnet" "subnet" {
  name                 = var.subnet_name
  resource_group_name  = azurerm_resource_group.rsg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = var.subnet_prefix
}