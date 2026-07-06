# Provider block
provider "azurerm" {
  features {}
  client_id       = "d245188d-75d4-4958-9f3e-d85aa3a52fcc"
  client_secret   = ""
  tenant_id       = "f76021c6-0967-4c4e-bab1-64789f4b446e"
  subscription_id = "f588e219-e53d-49eb-a215-46ca187c7d5b"
}

module "rg-01" {
  source = "../Infra_Modules/RG_Module"
  rg_name = "fk-rg1"
  loc_name = "canadacentral"
  
}

module "vnet-01" {
  source = "../Infra_Modules/Natwork_Module"
  vnet_name = "vnet-02"
  vnet_ipaddess = ["10.2.0.0/16"]
  sub_name = "sub-01"
  sub_ipaddress = ["10.2.1.0/24"]
  rg_name = module.rg-01.resourceGroup_name
  rg_location = module.rg-01.resourceGroup_location
  
}

module "pip-01" {
 source = "../Infra_Modules/PIP_Module"
 pip_name = "pip-02"
 rg_name = module.rg-01.resourceGroup_name
 rg_location = module.rg-01.resourceGroup_location
 
}

module "nic-01" {
  source = "../Infra_Modules/Nic_Module"
  nic_name = "vm-nic1"
  rg_name = module.rg-01.resourceGroup_name
  rg_location = module.rg-01.resourceGroup_location
  sub_id = module.vnet-01.sub_id
  
  
}