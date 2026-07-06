resource "azurerm_network_interface" "nic" {
  name                = var.nic_name
  location            = var.rg_location
  resource_group_name = "fk-rg"

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.sub_id
    private_ip_address_allocation = "Dynamic"
  }
}