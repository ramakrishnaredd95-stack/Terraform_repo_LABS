resource "azurerm_resource_group" "rsg" {
  count = length(var.rsg_name)
  name     = var.rsg_name[count.index]
  # location = var.loc_name["EU"]
  location = var.loc_name[count.index]
}


