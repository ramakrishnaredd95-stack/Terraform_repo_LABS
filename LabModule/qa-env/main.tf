# Resource Group Module
module "rg_prod" {
  source   = "../Infra-Modules/rsg"
  rg_name  = "rg-terraform-prod1"
  location = "canadacentral"
}

# VNet Module (Fixed reference - note the change from az_nsg_name to nsg_name)
module "vnet_prod" {
  source             = "../Infra-Modules/vnet"
  vnet_name          = "vnet-terraform-prod"
  vnet_address_space = "10.10.0.0/16"
  location           = module.rg_prod.location
  rg_name            = module.rg_prod.rg_name
  sub_name           = "subnet-prod"
  sub_ipaddress      = "10.10.1.0/24"
}

# Public IP Module (Fixed typo: public_ip_id-qa1 → pip_prod)
module "pip_prod" {
  source   = "../Infra-Modules/pip"
  pip_name = "pip-terraform-prod"
  rg_name  = module.rg_prod.rg_name
  location = module.rg_prod.location
}

# NSG Module - Created BEFORE NIC since NIC might reference it
module "nsg_prod" {
  source   = "../Infra-Modules/nsg"
  nsg_name = "nsg-terraform-prod"
  rg_name  = module.rg_prod.rg_name
  location = module.rg_prod.location

  # Pass subnet_id to create association
  subnet_id = module.vnet_prod.subnet_id

  # Define security rules
  security_rules = {
    Allow-SSH = {
      priority = 1000
      port     = "22"
    }
    Allow-RDP = {
      priority = 1100
      port     = "3389"
    }
    Allow-HTTP = {
      priority = 1200
      port     = "80"
    }
    Allow-HTTPS = {
      priority = 1300
      port     = "443"
    }
  }
}

# NIC Module (Fixed variable names - was az_nic_name, should be nic_name)
module "nic_prod" {
  source       = "../Infra-Modules/nic"
  nic_name     = "nic-terraform-prod"
  rg_name      = module.rg_prod.rg_name
  location     = module.rg_prod.location
  subnet_id    = module.vnet_prod.subnet_id
  public_ip_id = module.pip_prod.public_ip_id # Associate with public IP
  # nsg_id       = module.nsg_prod.nsg_id  # If NIC needs direct NSG reference
}

# Change from this:
# module "vm" {
#   source = "./modules/vm"

# To this (create 'vm-module' directory):
module "vm" {
  source = "../Infra-Modules/virtual_machine"

  vm_name        = var.vm_name
  os_type        = var.os_type
  vm_size        = var.vm_size
  rg_name        = module.rg_prod.rg_name
  location       = module.rg_prod.location
  nic_id         = module.nic_prod.nic_id
  admin_username = var.admin_username
  admin_password = var.admin_password

}