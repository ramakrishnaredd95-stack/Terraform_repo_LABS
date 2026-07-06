variable "resources" {
  description = "List of resource group names"
  type        = list(string)
  default     = ["rg1", "rg2"]
}

variable "location" {
  description = "location"
  type        = string
  default = "canadacentral"
}

variable "networks" {
  description = "Map of network configurations"
  type = map(object({
    location           = string
    vnet_address_space = list(string)
    subnet_address     = list(string)
  }))
}