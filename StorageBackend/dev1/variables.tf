variable "admin_username" {
  description = "Admin username for the VM"
  type        = string
  default     = "azureuser"
}

variable "admin_password" {
  description = "Admin password for the VM (use secrets in production)"
  type        = string
  default     = "Abcd@12345"
}

variable "vm_name" {
  description = "Name of the virtual machine"
  type        = string
  default     = "dev-vm-1"
}

variable "vm_size" {
  description = "VM size SKU (choose an Azure size matching desired vCPU/RAM)"
  type        = string
  default     = "Standard_D2s_v3"
}

variable "image_publisher" {
  description = "Image publisher"
  type        = string
  default     = "Canonical"
}

variable "image_offer" {
  description = "Image offer"
  type        = string
  default     = "ubuntu-24_04-lts"
}

variable "image_sku" {
  description = "Image SKU (for ubuntu-24_04-lts offer)"
  type        = string
  default     = "server"
}

variable "image_version" {
  description = "Image version"
  type        = string
  default     = "latest"
}

variable "desired_cpu" {
  description = "Desired vCPU count (informational; pick vm_size accordingly)"
  type        = number
  default     = 2
}

variable "desired_memory_gb" {
  description = "Desired RAM in GB (informational; pick vm_size accordingly)"
  type        = number
  default     = 16
}
