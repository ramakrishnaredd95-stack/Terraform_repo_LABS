# Provider block
provider "azurerm" {
  features {}

  client_id       = "17ef6fd3-028c-41f8-8ca6-a57052a501af"
  client_secret   = ""
  tenant_id       = "b30b896e-cb71-4b39-8e1f-c49aedb07bde"
  subscription_id = "16d60876-2016-4013-9895-cc00224e539c"
}


module "rg-01" {
  source   = "../Infra_Modules/RG_Module"
  rg_name  = "fk-rg2-prod"
  loc_name = "canadacentral"

}

module "vnet-01" {
  source         = "../Infra_Modules/Natwork_Module"
  vnet_name      = "vnet-prod"
  vnet_ipaddress = "10.11.0.0/16"
  sub_name       = "sub-02"
  sub_ipaddress  = "10.11.1.0/24"
  rg_name        = module.rg-01.rg_name
  loc_name       = module.rg-01.loc_name

}

 module "pip-01" {
  source = "../Infra_Modules/PIP_Module"
  pip_name = "pip-01-prod"
  rg_name        = module.rg-01.rg_name
  loc_name       = module.rg-01.loc_name
}

#  rg_name = module.rg-01.resourceGroup_name
#  rg_location = module.rg-01.resourceGroup_location

# }

module "nic-01" {
  source = "../Infra_Modules/Nic_Module"
  nic_name = "vm-nic-prod"
  rg_name        = module.rg-01.rg_name
  loc_name       = module.rg-01.loc_name
  sub_id = module.vnet-01.sub_id

}