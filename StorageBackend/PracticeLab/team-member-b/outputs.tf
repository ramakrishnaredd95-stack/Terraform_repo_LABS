output "resource_group_id" {
  value       = azurerm_resource_group.rsg.id
  description = "Resource Group ID"
}

output "vnet_id" {
  value       = azurerm_virtual_network.vnet.id
  description = "Virtual Network ID"
}

output "storage_account_id" {
  value       = azurerm_storage_account.sa.id
  description = "Storage Account ID"
}

output "terraform_state_file" {
  value       = "team-a.terraform.tfstate"
  description = "Terraform state file location in Azure Storage"
}
