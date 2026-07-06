resource "azurerm_virtual_network" "vnet" {
  name                = var.vnet_name
  address_space       = [var.vnet_ipaddress]
  resource_group_name = var.rg_name
  location            = var.loc_name

}

resource "azurerm_subnet" "sub" {
  depends_on           = [azurerm_virtual_network.vnet]
  name                 = var.sub_name
  address_prefixes     = [var.sub_ipaddress]
  resource_group_name  = var.rg_name
  virtual_network_name = azurerm_virtual_network.vnet.name

}
