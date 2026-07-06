variable "vm_name" {
  description = "Name of the virtual machine"
  type        = string
}

variable "os_type" {
  description = "OS type for VM (linux or windows)"
  type        = string

  validation {
    condition     = contains(["linux", "windows"], var.os_type)
    error_message = "os_type must be either 'linux' or 'windows'"
  }
}

variable "vm_size" {
  description = "VM size"
  type        = string
}

variable "rg_name" {
  type = string
}

variable "location" {
  type = string
}

variable "nic_id" {
  description = "NIC ID attached to VM"
  type        = string
}

variable "admin_username" {
  type = string
}

variable "admin_password" {
  type      = string
  sensitive = true
}

variable "tags" {
  type    = map(string)
  default = {}
}
