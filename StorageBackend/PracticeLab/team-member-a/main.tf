

resource "azurerm_resource_group" "rg" {
  name     = "tfstate-rg-lab1"
  location = "canadacentral"
}

resource "azurerm_resource_group" "rg1" {
  name     = "tfstate-rg-lab2"
  location = "canadacentral"
}

resource "azurerm_virtual_network" "vnet" {
  name                = "dev1-vnet"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
}

resource "azurerm_virtual_network" "vnet2" {
  name                = "dev2-vnet"
  address_space       = ["10.2.1.0/16"]
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
}

resource "azurerm_subnet" "subnet" {
  name                 = "dev1-subnet"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.0.1.0/24"]
}

resource "azurerm_public_ip" "pip" {
  name                = "dev1-pip"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
}
