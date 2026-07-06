variable "location" {
  description = "azure default location"
  type        = string
  default     = "canadacentral"
}

variable "environment" {
  description = "azure default resource group"
  type        = map(string)
  default = {
    "dev" = "standard_B2s"
    # "qa" = "standard_B2s"
    # "prod" = "standard_B2s"
  }
}

variable "keyvault_name" {
  description = "Base name for the Key Vault (random suffix will be added for uniqueness)"
  type        = string
  default     = "azureuser25"
}

variable "kv_environment" {
  description = "Environment where Key Vault will be deployed (must match one of the keys in 'environment' variable)"
  type        = string
  default     = "dev"
}

variable "additional_access_policies" {
  description = "Map of additional users/SPs to grant Key Vault access. Key is a friendly name, value is the object ID."
  type        = map(string)
  default     = {}
  # Example:
  # {
  #   "admin-user" = "12345678-1234-1234-1234-123456789012"
  #   "app-identity" = "87654321-4321-4321-4321-210987654321"
  # }
}

# variable "admin_username" {
#   description = "admin username for vm"
#   type        = string
#   default     = "azureuser"
# }

# variable "admin_password" {
#   description = "admin password for vm"
#   type        = string
#   default     = "Password@123"

# }

# variable "ssh_public_key_path" {
#   type = string
#   description = "Path to the SSH public key."
#   default = "C:\\Users\\91807\\OneDrive\\Documents\\AzureDevOps\\sshKeys\\publickey.pub"
# }
