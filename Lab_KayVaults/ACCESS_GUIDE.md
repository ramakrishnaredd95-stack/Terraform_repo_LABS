# Azure Key Vault Access Configuration Guide

## Overview

This guide explains how to access VM credentials stored in Azure Key Vault and configure access policies.

## 🔑 Retrieving VM Credentials from Key Vault

### Method 1: Using Azure CLI

#### Get VM Username

```bash
az keyvault secret show --vault-name <your-keyvault-name> --name vm-admin-username --query value -o tsv
```

#### Get VM Password

```bash
az keyvault secret show --vault-name <your-keyvault-name> --name vm-admin-password --query value -o tsv
```

#### Get Key Vault Name (from Terraform output)

```bash
terraform output key_vault_name
```

### Method 2: Using Azure Portal

1. Navigate to Azure Portal → Key Vaults
2. Select your Key Vault (name will be in format: `azureuser25xxxxxxxx`)
3. Go to **Secrets** in the left menu
4. Click on the secret name (`vm-admin-username` or `vm-admin-password`)
5. Click on the current version
6. Click **Show Secret Value**

### Method 3: Using PowerShell

```powershell
# Get VM Username
Get-AzKeyVaultSecret -VaultName "<your-keyvault-name>" -Name "vm-admin-username" -AsPlainText

# Get VM Password
Get-AzKeyVaultSecret -VaultName "<your-keyvault-name>" -Name "vm-admin-password" -AsPlainText
```

## 🔐 Logging into VMs

### SSH Login (Linux VMs)

```bash
# Get the credentials
USERNAME=$(az keyvault secret show --vault-name <keyvault-name> --name vm-admin-username --query value -o tsv)
PASSWORD=$(az keyvault secret show --vault-name <keyvault-name> --name vm-admin-password --query value -o tsv)
VM_IP=$(terraform output -json vm_public_ips | jq -r '.dev')

# SSH into the VM
ssh $USERNAME@$VM_IP
# Enter the password when prompted
```

### Alternative: One-liner to get VM IP and credentials

```bash
# Get all info at once
terraform output key_vault_name
terraform output vm_public_ips
az keyvault secret show --vault-name $(terraform output -raw key_vault_name) --name vm-admin-username --query value -o tsv
az keyvault secret show --vault-name $(terraform output -raw key_vault_name) --name vm-admin-password --query value -o tsv
```

## 👥 Configuring Access Policies

### Prerequisites

You need the **Object ID** of the user, service principal, or managed identity you want to grant access to.

#### Get User Object ID

```bash
az ad user show --id user@domain.com --query id -o tsv
```

#### Get Service Principal Object ID

```bash
az ad sp show --id <app-id> --query id -o tsv
```

#### Get Managed Identity Object ID

```bash
az identity show --name <identity-name> --resource-group <rg-name> --query principalId -o tsv
```

### Adding Access Policies in Terraform

#### 1. For Administrator Access (Read/Write)

Edit `keyvault.tf` and add:

```hcl
resource "azurerm_key_vault_access_policy" "admin_user" {
  key_vault_id = azurerm_key_vault.kv.id
  tenant_id    = data.azurerm_client_config.current.tenant_id
  object_id    = "PASTE-OBJECT-ID-HERE"

  secret_permissions = [
    "Get",
    "List",
    "Set",
    "Delete",
    "Recover",
    "Backup",
    "Restore"
  ]
}
```

#### 2. For Application/VM Read-Only Access

```hcl
resource "azurerm_key_vault_access_policy" "app_reader" {
  key_vault_id = azurerm_key_vault.kv.id
  tenant_id    = data.azurerm_client_config.current.tenant_id
  object_id    = "PASTE-OBJECT-ID-HERE"

  secret_permissions = [
    "Get",
    "List"
  ]
}
```

#### 3. Apply the changes

```bash
terraform plan
terraform apply
```

### Adding Access Policies via Azure CLI (Quick Method)

#### Grant Read Access

```bash
az keyvault set-policy \
  --name <keyvault-name> \
  --object-id <user-or-sp-object-id> \
  --secret-permissions get list
```

#### Grant Full Secret Management

```bash
az keyvault set-policy \
  --name <keyvault-name> \
  --object-id <user-or-sp-object-id> \
  --secret-permissions get list set delete recover backup restore purge
```

## 🛡️ Key Vault Features Enabled

The Key Vault is configured with the following features:

- ✅ **Enabled for Disk Encryption**: Allows Azure Disk Encryption to retrieve secrets
- ✅ **Enabled for Deployment**: Allows VMs to retrieve certificates/secrets during deployment
- ✅ **Enabled for Template Deployment**: Allows ARM templates to reference secrets
- ✅ **Soft Delete**: Deleted secrets are retained for 7 days (can be recovered)
- ✅ **Network Access**: Currently allows all networks (change to "Deny" for production)

## 🔒 Security Best Practices

1. **Use Managed Identities**: Assign managed identities to VMs and grant them Key Vault access instead of using passwords
2. **Limit Network Access**: In production, configure firewall rules to allow only specific IP ranges
3. **Enable Purge Protection**: For production, set `purge_protection_enabled = true`
4. **Use RBAC**: Consider using Azure RBAC instead of access policies for more granular control
5. **Rotate Secrets**: Regularly rotate VM passwords and update Key Vault
6. **Audit Access**: Enable diagnostic logs to track who accesses secrets

## 📋 Common Commands Reference

```bash
# List all secrets in Key Vault
az keyvault secret list --vault-name <keyvault-name> --query "[].name" -o table

# Show Key Vault details
az keyvault show --name <keyvault-name>

# List all access policies
az keyvault show --name <keyvault-name> --query "properties.accessPolicies"

# Remove an access policy
az keyvault delete-policy --name <keyvault-name> --object-id <object-id>
```

## 🚀 Quick Start Workflow

1. **Deploy Infrastructure**

   ```bash
   terraform init
   terraform apply
   ```

2. **Get Key Vault Name**

   ```bash
   terraform output key_vault_name
   ```

3. **Retrieve VM Credentials**

   ```bash
   KV_NAME=$(terraform output -raw key_vault_name)
   az keyvault secret show --vault-name $KV_NAME --name vm-admin-username --query value -o tsv
   az keyvault secret show --vault-name $KV_NAME --name vm-admin-password --query value -o tsv
   ```

4. **Login to VM**
   ```bash
   VM_IP=$(terraform output -json vm_public_ips | jq -r '.qa')
   ssh azureuser@$VM_IP
   ```

## 📞 Troubleshooting

### Error: "The user, group or application does not have secrets get permission"

**Solution**: Add an access policy for your user:

```bash
az keyvault set-policy --name <keyvault-name> --upn your-email@domain.com --secret-permissions get list
```

### Error: "Key Vault name not available"

**Solution**: The random suffix ensures uniqueness. Check the actual name with `terraform output key_vault_name`

### Cannot SSH to VM

**Solution**:

1. Verify NSG allows SSH (port 22)
2. Check VM is running: `az vm list -d -o table`
3. Verify public IP: `terraform output vm_public_ips`
