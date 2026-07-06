variable "nsg_name" {
  description = "Network Security Group name"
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

variable "subnet_id" {
  description = "Subnet ID for NSG association"
  type        = string
}

variable "security_rules" {
  description = "Map of NSG rules"
  type = map(object({
    priority = number
    port     = string
  }))
  default = {}
}