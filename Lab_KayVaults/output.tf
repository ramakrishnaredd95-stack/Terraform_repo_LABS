# Output the Key Vault name
output "key_vault_name" {
  description = "The name of the Key Vault"
  value       = azurerm_key_vault.kv.name
}

# Output the Key Vault ID
output "key_vault_id" {
  description = "The ID of the Key Vault"
  value       = azurerm_key_vault.kv.id
}

# Output the Key Vault URI
output "key_vault_uri" {
  description = "The URI of the Key Vault"
  value       = azurerm_key_vault.kv.vault_uri
}

# Output VM public IPs for each environment
output "vm_public_ips" {
  description = "Public IP addresses of the VMs"
  value = {
    for k, v in azurerm_public_ip.pip : k => v.ip_address
  }
}

# Output resource group names
output "resource_group_names" {
  description = "Names of the resource groups"
  value = {
    for k, v in azurerm_resource_group.rg : k => v.name
  }
}

# Output instructions for accessing VM credentials
output "access_instructions" {
  description = "Instructions for accessing VM credentials from Key Vault"
  value       = <<-EOT
    
    To retrieve VM credentials from Key Vault:
    
    1. Get Username:
       az keyvault secret show --vault-name ${azurerm_key_vault.kv.name} --name vm-admin-username --query value -o tsv
    
    2. Get Password:
       az keyvault secret show --vault-name ${azurerm_key_vault.kv.name} --name vm-admin-password --query value -o tsv
    
    3. SSH to VM:
       ssh $(az keyvault secret show --vault-name ${azurerm_key_vault.kv.name} --name vm-admin-username --query value -o tsv)@<VM_PUBLIC_IP>
    
    For detailed access configuration guide, see: ACCESS_GUIDE.md
  EOT
}
