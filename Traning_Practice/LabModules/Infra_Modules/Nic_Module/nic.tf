resource "azurerm_network_interface" "nic" {
  name                = var.nic_name
  location            = var.loc_name
  resource_group_name = var.rg_name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.sub_id
    private_ip_address_allocation = "Dynamic"
  }
}