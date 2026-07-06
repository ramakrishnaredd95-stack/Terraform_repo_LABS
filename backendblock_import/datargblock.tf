data "azurerm_resource_group" "example" {
  name = "RSG"
}

output "id" {
  value = data.azurerm_resource_group.example.id
}


resource "azurerm_resource_group" "rg1" {
  name     = "my-rg1"
  location = "canadacentral"
}
