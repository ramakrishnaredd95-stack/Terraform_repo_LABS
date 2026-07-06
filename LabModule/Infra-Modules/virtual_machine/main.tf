############################
# LINUX VM
############################
resource "azurerm_linux_virtual_machine" "linux" {
  for_each = var.os_type == "linux" ? { "linux" = true } : {}

  name                = var.vm_name
  resource_group_name = var.rg_name
  location            = var.location
  size                = var.vm_size

  admin_username = var.admin_username
  admin_password = var.admin_password
  disable_password_authentication = false

  network_interface_ids = [var.nic_id]

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }

  os_disk {
    name                 = "${var.vm_name}-osdisk"
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  tags = var.tags
}

############################
# WINDOWS VM
############################
resource "azurerm_windows_virtual_machine" "windows" {
  for_each = var.os_type == "windows" ? { "windows" = true } : {}

  name                = var.vm_name
  resource_group_name = var.rg_name
  location            = var.location
  size                = var.vm_size

  admin_username = var.admin_username
  admin_password = var.admin_password

  network_interface_ids = [var.nic_id]

  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2022-Datacenter"
    version   = "latest"
  }

  os_disk {
    name                 = "${var.vm_name}-osdisk"
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  tags = var.tags
}
