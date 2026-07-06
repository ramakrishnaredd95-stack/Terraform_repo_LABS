
# Create Resource Groups for each environment
resource "azurerm_resource_group" "rg" {
  for_each = var.environment
  name     = "rg-${each.key}"
  location = var.location
}

# Create Virtual Networks for each environment
resource "azurerm_virtual_network" "vnet" {
  for_each            = var.environment
  name                = "vnet-${each.key}"
  location            = azurerm_resource_group.rg[each.key].location
  resource_group_name = azurerm_resource_group.rg[each.key].name
  address_space       = ["10.${each.key == "dev" ? 10 : each.key == "qa" ? 2 : each.key == "prod" ? 3 : 0}.0.0/16"]
}

# Create Subnets for each environment
resource "azurerm_subnet" "subnet" {
  for_each             = var.environment
  name                 = "subnet-${each.key}"
  address_prefixes     = ["10.${each.key == "dev" ? 10 : each.key == "qa" ? 2 : each.key == "prod" ? 3 : 0}.1.0/24"]
  resource_group_name  = azurerm_resource_group.rg[each.key].name
  virtual_network_name = azurerm_virtual_network.vnet[each.key].name
}

# Create Network Interfaces and Public IPs for each environment
resource "azurerm_public_ip" "pip" {
  for_each            = var.environment
  name                = "pip-${each.key}"
  location            = azurerm_resource_group.rg[each.key].location
  resource_group_name = azurerm_resource_group.rg[each.key].name
  allocation_method   = "Static"
}

# Create Network Security Groups for each environment
resource "azurerm_network_security_group" "nsg" {
  for_each = var.environment
  name                = "nsg-${each.key}"
  location            = azurerm_resource_group.rg[each.key].location
  resource_group_name = azurerm_resource_group.rg[each.key].name
}

# NOTE: this allows RDP from any network
resource "azurerm_network_security_rule" "rdp" {
  for_each = var.environment
  name                        = "rdp-${each.key}"
  resource_group_name         = azurerm_resource_group.rg[each.key].name
  network_security_group_name = azurerm_network_security_group.nsg[each.key].name
  priority                    = 102
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "22"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
}

# Associate NSG with Subnet 
resource "azurerm_subnet_network_security_group_association" "nsg_subnet_assoc" {
  for_each = var.environment
  subnet_id                 = azurerm_subnet.subnet[each.key].id
  network_security_group_id = azurerm_network_security_group.nsg[each.key].id
}

# Create Network Interfaces for each environment
resource "azurerm_network_interface" "nic" {
  for_each            = var.environment
  name                = "nic-${each.key}"
  location            = azurerm_resource_group.rg[each.key].location
  resource_group_name = azurerm_resource_group.rg[each.key].name
  ip_configuration {
    name                          = "ipcofig-${each.key}"
    subnet_id                     = azurerm_subnet.subnet[each.key].id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.pip[each.key].id
  }
}


# Create Virtual Machines for each environment
resource "azurerm_linux_virtual_machine" "vm" {
  for_each            = var.environment
  name                = "vm-${each.key}"
  resource_group_name = azurerm_resource_group.rg[each.key].name
  location            = azurerm_resource_group.rg[each.key].location
  size                = each.value
  admin_username = var.admin_username
  admin_password = var.admin_password
  # admin_username      = data.azurerm_key_vault_secret.example1.value
  # admin_password      = data.azurerm_key_vault_secret.example2.value

  disable_password_authentication = false

  # admin_ssh_key {
  #   username   = var.vm.admin_username
  #   public_key = file(var.ssh_public_key_path)
  # }


  source_image_reference {

    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }
  network_interface_ids = [
    azurerm_network_interface.nic[each.key].id

  ]

  os_disk {
    name                 = "osdisk-${each.key}"
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

}