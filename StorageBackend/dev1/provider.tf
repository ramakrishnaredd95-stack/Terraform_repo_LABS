provider "azurerm" {
  features {}

  client_id       = "17ef6fd3-028c-41f8-8ca6-a57052a501af"
  client_secret   = ""
  tenant_id       = "b30b896e-cb71-4b39-8e1f-c49aedb07bde"
  subscription_id = "16d60876-2016-4013-9895-cc00224e539c"
}

resource "azurerm_storage_account" "sa" {
  name                     = "devstorage56897525"
  resource_group_name      = azurerm_resource_group.rg1.name
  location                 = azurerm_resource_group.rg1.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
}


resource "azurerm_storage_container" "sa" {
  name                  = "tfstate"
  storage_account_id    = azurerm_storage_account.sa.id
  container_access_type = "blob"
}
