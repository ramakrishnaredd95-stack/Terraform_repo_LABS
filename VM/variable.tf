variable "location" {
  description = "azure default location"
  type        = string
  default     = "canadacentral"
}

variable "environment" {
  description = "azure default resource group"
  type        = map(string)
  default = {
      "dev"  = "standard_B2s"
    # "qa"   = "standard_B2s"
    # "prod" = "standard_B2s"
  }
}

variable "admin_username" {
  description = "admin username for vm"
  type        = string
  default     = "azureuser"
}

variable "admin_password" {
  description = "admin password for vm"
  type        = string
  default     = "Password@123"
}