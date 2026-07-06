variable "vnet_name" {
  description = "Virtual Network name"
  type        = string
}

variable "vnet_address_space" {
  description = "Virtual Network address space"
  type        = string
}

variable "sub_name" {
  description = "Subnet name"
  type        = string
}

variable "sub_ipaddress" {
  description = "Subnet IP address range"
  type        = string
}

variable "rg_name" {
  description = "Resource group name"
  type        = string
}

variable "location" {
  description = "Azure region location"
  type        = string
}