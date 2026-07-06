resource "azurerm_public_ip" "pip" {
  name                = var.pip_name
  resource_group_name = "fk-rg"
  location            = var.rg_location
  allocation_method   = "Static"

}