# Azure Key Vault Lab - Terraform Configuration

## 📖 Overview

This Terraform configuration deploys Azure infrastructure with secure credential management using Azure Key Vault. VM credentials are stored in Key Vault and retrieved dynamically during deployment.

## 🏗️ Infrastructure Components

- **Resource Groups**: Per environment (dev, qa, prod)
- **Virtual Networks & Subnets**: Isolated networking per environment
- **Network Security Groups**: SSH access configured
- **Linux Virtual Machines**: Ubuntu 24.04 LTS
- **Azure Key Vault**: Centralized credential storage
- **Public IPs**: For VM access

## 🚀 Quick Start

### Prerequisites

- Azure CLI installed
- Terraform >= 1.4.0
- Azure subscription

### 1. Authenticate to Azure

```bash
az login
```

### 2. Initialize Terraform

```bash
terraform init
```

### 3. Review and Apply

```bash
terraform plan
terraform apply
```

### 4. Get VM Credentials

```bash
# Get Key Vault name
terraform output key_vault_name

# Retrieve credentials
az keyvault secret show --vault-name $(terraform output -raw key_vault_name) --name vm-admin-username --query value -o tsv
az keyvault secret show --vault-name $(terraform output -raw key_vault_name) --name vm-admin-password --query value -o tsv
```

### 5. Access VM

```bash
# Get VM IP
terraform output vm_public_ips

# SSH to VM
ssh azureuser@<VM_PUBLIC_IP>
```

## 📁 File Structure

```
Lab_KayVaults/
├── main.tf              # Main infrastructure resources
├── keyvault.tf          # Key Vault and access policies
├── provider.tf          # Azure provider configuration
├── variable.tf          # Input variables
├── random.tf            # Random resource generators
├── output.tf            # Output values
└── ACCESS_GUIDE.md      # Detailed access configuration guide
```

## 🔐 Key Vault Features

- ✅ **VM Deployment Enabled**: VMs can retrieve secrets during deployment
- ✅ **Template Deployment Enabled**: ARM templates can reference secrets
- ✅ **Disk Encryption Enabled**: Supports Azure Disk Encryption
- ✅ **Soft Delete**: 7-day retention for deleted secrets
- ✅ **Dynamic Access Policies**: Easy user access management

## 🔑 Access Configuration

### Granting Access to Additional Users

#### Option 1: Via Terraform Variable

Add to `terraform.tfvars`:

```hcl
additional_access_policies = {
  "admin-user" = "12345678-1234-1234-1234-123456789012"  # User's Object ID
}
```

#### Option 2: Via Azure CLI

```bash
az keyvault set-policy \
  --name <keyvault-name> \
  --object-id <user-object-id> \
  --secret-permissions get list
```

### Get User Object ID

```bash
az ad user show --id user@domain.com --query id -o tsv
```

## 📚 Documentation

- **[ACCESS_GUIDE.md](ACCESS_GUIDE.md)** - Comprehensive guide for:
  - Retrieving VM credentials
  - Configuring access policies
  - SSH login procedures
  - Troubleshooting
  - Security best practices

## 🔒 Security Features

| Feature                  | Status | Description                   |
| ------------------------ | ------ | ----------------------------- |
| No hardcoded credentials | ✅     | Uses Azure CLI authentication |
| Random Key Vault name    | ✅     | Ensures global uniqueness     |
| Soft delete enabled      | ✅     | Prevents accidental deletion  |
| Network ACLs             | ✅     | Controls network access       |
| RBAC ready               | ✅     | Supports role-based access    |

## 📤 Outputs

After deployment, Terraform provides:

- `key_vault_name` - Name of the Key Vault
- `key_vault_id` - Resource ID
- `key_vault_uri` - Vault URI
- `vm_public_ips` - Public IPs for all VMs
- `resource_group_names` - All resource group names
- `access_instructions` - Quick command reference

View outputs:

```bash
terraform output
terraform output access_instructions
```

## 🛠️ Configuration

### Environments

Currently configured for **qa** environment. To add more environments, update `variable.tf`:

```hcl
variable "environment" {
  default = {
    "dev"  = "standard_B2s"
    "qa"   = "standard_B2s"
    "prod" = "standard_B2s"
  }
}
```

### Location

Default: `canadacentral`

Change in `variable.tf` or override:

```bash
terraform apply -var="location=eastus"
```

## 🧹 Cleanup

To destroy all resources:

```bash
terraform destroy
```

## ⚠️ Important Notes

1. **Authentication**: Ensure you're logged in via `az login` before running Terraform
2. **Key Vault Name**: Globally unique name is auto-generated with random suffix
3. **SSH Access**: NSG allows SSH from any IP (restrict for production)
4. **Credentials**: Never commit credentials to version control

## 📞 Support & Troubleshooting

See [ACCESS_GUIDE.md](ACCESS_GUIDE.md#-troubleshooting) for common issues and solutions.

### Common Issues

**"Key Vault name not available"**

- The random suffix ensures uniqueness. Get actual name: `terraform output key_vault_name`

**"Access denied to Key Vault"**

- Grant yourself access: `az keyvault set-policy --name <kv-name> --upn your-email@domain.com --secret-permissions get list`

**"Cannot SSH to VM"**

- Verify VM is running: `az vm list -d -o table`
- Check NSG rules allow port 22
- Verify public IP: `terraform output vm_public_ips`

## 📝 Version History

- **v2.0** - Added comprehensive access configuration
- **v1.1** - Fixed critical bugs and security issues
- **v1.0** - Initial configuration

---

**For detailed access configuration and management, see [ACCESS_GUIDE.md](ACCESS_GUIDE.md)**
