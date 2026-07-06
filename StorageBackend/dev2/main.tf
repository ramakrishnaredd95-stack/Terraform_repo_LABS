provider "azurerm" {
  features {}

  client_id       = "17ef6fd3-028c-41f8-8ca6-a57052a501af"
  client_secret   = ""
  tenant_id       = "b30b896e-cb71-4b39-8e1f-c49aedb07bde"
  subscription_id = "16d60876-2016-4013-9895-cc00224e539c"
}

variable "vm_admin_username" {
  description = "Admin username for the VM."
  type        = string
  default     = "azureuser"
}

variable "vm_admin_password" {
  description = "Admin password for the VM."
  type        = string
  sensitive   = true
  default     = "Abcd@12345"

  validation {
    condition     = length(var.vm_admin_password) >= 8
    error_message = "vm_admin_password must be at least 8 characters long."
  }
}

variable "vm_size" {
  description = "Windows VM size. Standard_E2s_v3 gives 2 vCPU and 16 GB RAM."
  type        = string
  default     = "Standard_E2s_v3"
}

variable "windows_image_sku" {
  description = "Windows Server SKU."
  type        = string
  default     = "2022-datacenter-azure-edition"
}

variable "windows_image_version" {
  description = "Image version for Windows Server."
  type        = string
  default     = "latest"
}

resource "azurerm_resource_group" "rg2" {
  name     = "dev2-rg-storage"
  location = "canadacentral"
}

resource "azurerm_virtual_network" "vnet2" {
  name                = "dev2-vnet"
  address_space       = ["10.1.0.0/16"]
  location            = azurerm_resource_group.rg2.location
  resource_group_name = azurerm_resource_group.rg2.name
}

resource "azurerm_subnet" "subnet2" {
  name                 = "dev2-subnet"
  resource_group_name  = azurerm_resource_group.rg2.name
  virtual_network_name = azurerm_virtual_network.vnet2.name
  address_prefixes     = ["10.1.1.0/24"]
}

resource "azurerm_public_ip" "pip2" {
  name                = "dev2-pip"
  location            = azurerm_resource_group.rg2.location
  resource_group_name = azurerm_resource_group.rg2.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_network_security_group" "nsg2" {
  name                = "dev2-nsg"
  location            = azurerm_resource_group.rg2.location
  resource_group_name = azurerm_resource_group.rg2.name
}

resource "azurerm_network_security_rule" "allow_rdp" {
  name                        = "Allow-RDP"
  priority                    = 1000
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "3389"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.rg2.name
  network_security_group_name = azurerm_network_security_group.nsg2.name
}

resource "azurerm_subnet_network_security_group_association" "subnet_nsg2" {
  subnet_id                 = azurerm_subnet.subnet2.id
  network_security_group_id = azurerm_network_security_group.nsg2.id
}

resource "azurerm_network_interface" "nic2" {
  name                = "dev2-nic"
  location            = azurerm_resource_group.rg2.location
  resource_group_name = azurerm_resource_group.rg2.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.subnet2.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.pip2.id
  }
}

resource "azurerm_windows_virtual_machine" "vm2" {
  name                = "dev2-windows-vm"
  computer_name       = "dev2winvm"
  location            = azurerm_resource_group.rg2.location
  resource_group_name = azurerm_resource_group.rg2.name
  size                = var.vm_size
  admin_username      = var.vm_admin_username
  admin_password      = var.vm_admin_password
  network_interface_ids = [
    azurerm_network_interface.nic2.id
  ]

  os_disk {
    name                 = "dev2-windows-osdisk"
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = var.windows_image_sku
    version   = var.windows_image_version
  }
}
