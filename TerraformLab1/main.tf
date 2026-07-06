provider "azurerm" {
  features {}

  client_id       = "17ef6fd3-028c-41f8-8ca6-a57052a501af"
  client_secret   = ""
  tenant_id       = "b30b896e-cb71-4b39-8e1f-c49aedb07bde"
  subscription_id = "16d60876-2016-4013-9895-cc00224e539c"
}

resource "azurerm_resource_group" "rsg" {

  name     = "rg-terraform-lab1"
  location = "canadaeast"

}

resource "azurerm_virtual_network" "vnet1" {
    name = "vnet-terraform-lab1" 
    resource_group_name = azurerm_resource_group.rsg.name
    location = azurerm_resource_group.rsg.location
    address_space = ["10.0.0.0/16"]
}

resource "azurerm_virtual_network" "vnet2" {
    name = "vnet-terraform-lab2" 
    resource_group_name = azurerm_resource_group.rsg.name
    location = azurerm_resource_group.rsg.location
    address_space = ["10.1.0.0/16"]
}

resource "azurerm_subnet" "subnet1" {
    name = "subnet-terraform-lab1"
    resource_group_name = azurerm_resource_group.rsg.name
    virtual_network_name = azurerm_virtual_network.vnet1.name
    address_prefixes = ["10.0.1.0/24"]
}

resource "azurerm_subnet" "subnet2" {
    name = "subnet-terraform-lab2"
    resource_group_name = azurerm_resource_group.rsg.name
    virtual_network_name = azurerm_virtual_network.vnet2.name
    address_prefixes = ["10.1.1.0/24"]
}

resource "azurerm_virtual_network_peering" "example-12" {
  name                      = "peer1to2"
  resource_group_name       = azurerm_resource_group.rsg.name
  virtual_network_name      = azurerm_virtual_network.vnet1.name
  remote_virtual_network_id = azurerm_virtual_network.vnet2.id
}

resource "azurerm_virtual_network_peering" "example-2" {
  name                      = "peer2to1"
  resource_group_name       = azurerm_resource_group.rsg.name
  virtual_network_name      = azurerm_virtual_network.vnet2.name
  remote_virtual_network_id = azurerm_virtual_network.vnet1.id
}