resource "azurerm_key_vault" "kv" {
  name                = "${var.keyvault_name}${random_string.kv_suffix.result}"
  location            = azurerm_resource_group.rg[var.kv_environment].location
  resource_group_name = azurerm_resource_group.rg[var.kv_environment].name
  tenant_id           = data.azurerm_client_config.current.tenant_id

  sku_name                    = "standard"
  enabled_for_disk_encryption = true
  soft_delete_retention_days  = 7
  purge_protection_enabled    = false
}

# Access Policy for Terraform Service Principal (Full Management)
resource "azurerm_key_vault_access_policy" "terraform_sp" {
  key_vault_id = azurerm_key_vault.kv.id
  tenant_id    = data.azurerm_client_config.current.tenant_id
  object_id    = data.azurerm_client_config.current.object_id

  key_permissions = [
    "Create",
    "Get",
    "List",
    "Update",
    "Delete",
    "Recover",
    "Backup",
    "Restore"
  ]

  secret_permissions = [
    "Get",
    "List",
    "Set",
    "Delete",
    "Recover",
    "Purge",
    "Backup",
    "Restore"
  ]

  certificate_permissions = [
    "Get",
    "List",
    "Create",
    "Delete"
  ]

  storage_permissions = [
    "Get",
    "List",
    "Set",
    "Delete",
    "Recover",
    "Purge"
  ]
}

# Example: Access Policy for Additional Administrator
# To use: Uncomment and replace object_id with real Object ID from: az ad user show --id user@domain.com --query id -o tsv
# OR use the 'additional_access_policies' variable in terraform.tfvars (recommended)
# resource "azurerm_key_vault_access_policy" "admin_user" {
#   key_vault_id = azurerm_key_vault.kv.id
#   tenant_id    = data.azurerm_client_config.current.tenant_id
#   object_id    = "YOUR-ADMIN-USER-OBJECT-ID"
#
#   secret_permissions = [
#     "Get",
#     "List",
#     "Set",
#     "Delete"
#   ]
# }

# Example: Access Policy for Application/VM Managed Identity (Read-Only)
# To use: Uncomment and replace object_id with real Object ID
# OR use the 'additional_access_policies' variable in terraform.tfvars (recommended)
# resource "azurerm_key_vault_access_policy" "app_reader" {
#   key_vault_id = azurerm_key_vault.kv.id
#   tenant_id    = data.azurerm_client_config.current.tenant_id
#   object_id    = "YOUR-APP-OR-VM-MANAGED-IDENTITY-OBJECT-ID"
#
#   secret_permissions = [
#     "Get",
#     "List"
#   ]
# }

# Create Key Vault Secret for VM Username
resource "azurerm_key_vault_secret" "web01_username" {
  name         = "vm-admin-username"
  value        = "azureuser"
  key_vault_id = azurerm_key_vault.kv.id

  depends_on = [azurerm_key_vault_access_policy.terraform_sp]
}

# Create Key Vault Secret for VM Password
resource "azurerm_key_vault_secret" "web01_password" {
  name         = "vm-admin-password"
  value        = random_password.web01_password.result
  key_vault_id = azurerm_key_vault.kv.id

  depends_on = [azurerm_key_vault_access_policy.terraform_sp]
}

# Dynamic Access Policies for Additional Users/Service Principals
# Configure via the 'additional_access_policies' variable in terraform.tfvars
# Example:
#   additional_access_policies = {
#     "admin-user" = "12345678-1234-1234-1234-123456789012"
#     "app-reader" = "87654321-4321-4321-4321-210987654321"
#   }
resource "azurerm_key_vault_access_policy" "additional_users" {
  for_each = var.additional_access_policies

  key_vault_id = azurerm_key_vault.kv.id
  tenant_id    = data.azurerm_client_config.current.tenant_id
  object_id    = each.value

  secret_permissions = [
    "Get",
    "List"
  ]
}
