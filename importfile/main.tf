provider "azurerm" {
  features {}

  client_id       = "17ef6fd3-028c-41f8-8ca6-a57052a501af"
  client_secret   = ""
  tenant_id       = "b30b896e-cb71-4b39-8e1f-c49aedb07bde"
  subscription_id = "16d60876-2016-4013-9895-cc00224e539c"
}


resource "azurerm_resource_group" "rg" {
  name= "RSG"
  location = "canadaeast"
}

resource "azurerm_virtual_network" "vnet" {
  depends_on = [ azurerm_resource_group.rg ]
  name                = "my-vnet121"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
}

resource "azurerm_subnet" "subnet" {
  depends_on = [ azurerm_virtual_network.vnet ]
  name                 = "my-subnet"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.0.1.0/24"]
}

