provider "azurerm" {
  features {}

  client_id       = "17ef6fd3-028c-41f8-8ca6-a57052a501af"
  client_secret   = ""
  tenant_id       = "b30b896e-cb71-4b39-8e1f-c49aedb07bde"
  subscription_id = "16d60876-2016-4013-9895-cc00224e539c"
}


module "rg-dev1" {
  source   = "../Infra-Modules/rsg"
  rg_name  = "rg-terraform-dev2"
  location = "canadacentral"

}

module "vnet-dev1" {
  source             = "../Infra-Modules/vnet"
  vnet_name          = "vnet-terraform-dev2"
  vnet_address_space = "10.0.0.0/16"
  location           = module.rg-dev1.location
  rg_name            = module.rg-dev1.rg_name
  sub_name           = "subnet-dev2"
  sub_ipaddress      = "10.0.1.0/24"
}

module "pip-dev1" {
  source      = "../Infra-Modules/pip"
  pip_name    = "pip-terraform-dev2"
  rg_name     = module.rg-dev1.rg_name
  location = module.rg-dev1.location
}