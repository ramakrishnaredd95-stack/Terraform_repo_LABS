output "vm_id" {
  value = var.os_type == "linux" ? azurerm_linux_virtual_machine.linux["linux"].id : azurerm_windows_virtual_machine.windows["windows"].id
}
