# Terraform Practice Labs - Complete Documentation

## Overview

This is an Azure Terraform learning project containing multiple labs to teach Infrastructure as Code (IaC) concepts. Each folder demonstrates different Terraform features and best practices.

---

## Project Structure

```
PracticeLabs/
├── VM/                          # Basic VM creation with networking
├── Lab_KayVaults/               # VM with Key Vault secrets
├── workspace/                   # Terraform workspaces
├── importfile/                  # Importing existing resources
├── backendblock_import/         # Backend block imports
├── Datatype/                    # Terraform data types
├── Variables_tvars_datatype/    # Variables and .tfvars
├── TerraformLab1/               # Basic Terraform intro
├── StorageBackend/              # Remote state storage
│   └── dev1/                    # Storage backend demo
└── git-rebase-lab/              # Git practice (non-Terraform)
```

---

## Lab 1: VM (Basic Infrastructure)

### Purpose
Create Virtual Machines with complete networking infrastructure for multiple environments.

### What It Creates

```
┌─────────────────────────────────────────────────────────────────┐
│                    AZURE CLOUD                                   │
│                                                                  │
│  ┌─────────────────┐   ┌─────────────────┐   ┌──────────────┐  │
│  │   DEV ENVIRONMENT│   │  QA ENVIRONMENT │   │ PROD ENV     │  │
│  │                   │   │                 │   │              │  │
│  │ ┌─────────────┐  │   │ ┌─────────────┐  │   │ ┌─────────┐  │  │
│  │ │ Resource    │  │   │ │ Resource    │  │   │ │Resource │  │  │
│  │ │ Group       │  │   │ │ Group       │  │   │ │Group    │  │  │
│  │ └─────────────┘  │   │ └─────────────┘  │   │ └─────────┘  │  │
│  │         │        │   │         │        │   │      │       │  │
│  │   ┌─────┴─────┐  │   │   ┌─────┴─────┐  │   │  ┌──┴──┐    │  │
│  │   │Virtual    │  │   │   │Virtual    │  │   │  │Virt │    │  │
│  │   │Network    │  │   │   │Network    │  │   │  │Net  │    │  │
│  │   └─────┬─────┘  │   │   └─────┬─────┘  │   │  └──┬──┘    │  │
│  │         │        │   │         │        │   │     │       │  │
│  │    ┌────┴────┐   │   │    ┌────┴────┐   │   │  ┌──┴──┐   │  │
│  │    │ Subnet  │   │   │    │ Subnet  │   │   │  │Subs │   │  │
│  │    └────┬────┘   │   │    └────┬────┘   │   │  └──┬──┘   │  │
│  │         │        │   │         │        │   │     │      │  │
│  │   ┌─────┴─────┐  │   │   ┌─────┴─────┐  │   │ ┌──┴──┐   │  │
│  │   │   NIC     │  │   │   │   NIC     │  │   │ │NIC  │   │  │
│  │   └─────┬─────┘  │   │   └─────┬─────┘  │   │ └──┬──┘   │  │
│  │         │        │   │         │        │   │    │      │  │
│  │   ┌─────┴─────┐  │   │   ┌─────┴─────┐  │   │ ┌─┴────┐  │  │
│  │   │     VM    │  │   │   │    VM     │  │   │ │ VM   │  │  │
│  │   └───────────┘  │   │   └───────────┘  │   │ └──────┘  │  │
│  └───────────────────┘   └─────────────────┘   └────────────┘  │
└─────────────────────────────────────────────────────────────────┘
```

### Resources Created
- Resource Groups (dev, qa, prod)
- Virtual Networks
- Subnets
- Public IPs
- Network Security Groups (NSG)
- Network Interfaces
- Linux Virtual Machines

### Key Code Pattern (for_each)
```hcl
resource "azurerm_resource_group" "rg" {
  for_each = var.environment
  name     = "rg-${each.key}"
  location = var.location
}
```

---

## Lab 2: Lab_KayVaults (Secure Secrets)

### Purpose
Use Azure Key Vault to store and retrieve sensitive VM credentials.

### Workflow

```
┌──────────────────────────────────────────────────────────────────┐
│                    SECRETS MANAGEMENT WORKFLOW                   │
│                                                                  │
│    1. CREATE KEY VAULT                                           │
│         │                                                        │
│         ▼                                                        │
│    ┌─────────────┐                                               │
│    │ Azure       │                                               │
│    │ Key Vault   │◄────────── Store:                             │
│    │             │             - web01_username                  │
│    └─────────────┘             - web01_password                  │
│         │                                                        │
│         │  2. READ SECRETS                                       │
│         ▼                                                        │
│    ┌─────────────┐      3. USE IN VM                             │
│    │ Terraform   │──────────────────┐                           │
│    │ Data Source │                   │                           │
│    └─────────────┘                   ▼                           │
│                              ┌─────────────────┐                 │
│                              │ VM Creation     │                 │
│                              │ with secrets    │                 │
│                              │ from Key Vault  │                 │
│                              └─────────────────┘                 │
└──────────────────────────────────────────────────────────────────┘
```

### Key Code
```hcl
# Get secret from Key Vault
admin_username = azurerm_key_vault_secret.web01_username.value
admin_password = azurerm_key_vault_secret.web01_password.value
```

### Benefits
- Credentials are NOT hardcoded in Terraform files
- Secrets stored securely in Azure Key Vault
- Audit logging for secret access
- Secrets can be rotated without changing code

---

## Lab 3: Workspace (Multiple Environments)

### Purpose
Use Terraform workspaces to manage different environments (dev, uat, prod).

### Workspace Workflow

```
┌─────────────────────────────────────────────────────────────────┐
│                 TERRAFORM WORKSPACES                            │
│                                                                 │
│   ┌─────────────────────────────────────────────────────────┐  │
│   │              terraform.workspace                         │  │
│   │                                                         │  │
│   │   ┌─────────┐   ┌─────────┐   ┌─────────┐              │  │
│   │   │ default │   │  uat    │   │  prod   │              │  │
│   │   │         │   │         │   │         │              │  │
│   │   │ state:  │   │ state:  │   │ state:  │              │  │
│   │   │ local   │   │ remote  │   │ remote  │              │  │
│   │   └─────────┘   └─────────┘   └─────────┘              │  │
│   └─────────────────────────────────────────────────────────┘  │
│                         │                                        │
│                         ▼                                        │
│   ┌─────────────────────────────────────────────────────────┐  │
│   │                 terraform.tfstate.d/                     │  │
│   │                                                          │  │
│   │   ┌────────────────────┐   ┌────────────────────┐       │  │
│   │   │ uat-env/           │   │ prod-env/          │       │  │
│   │   │ terraform.tfstate  │   │ terraform.tfstate  │       │  │
│   │   └────────────────────┘   └────────────────────┘       │  │
│   └─────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────┘
```

### Commands
```bash
# List workspaces
terraform workspace list

# Create new workspace
terraform workspace new uat

# Switch workspace
terraform workspace select uat

# Apply with specific workspace
terraform apply -var-file=uat.tfvars
```

### Files Structure
- `uat.tfvars` - Variables for UAT environment
- `prod.tfvars` - Variables for production environment

---

## Lab 4: Import (Existing Resources)

### Purpose
Import existing Azure resources into Terraform management.

### Import Workflow

```
┌─────────────────────────────────────────────────────────────────┐
│                    IMPORT WORKFLOW                               │
│                                                                 │
│   EXISTING AZURE RESOURCE          TERRAFORM                    │
│   (Created manually or            (New Terraform                │
│    outside Terraform)              project)                     │
│        │                                │                        │
│        │                                │                        │
│        ▼                                ▼                        │
│   ┌──────────────────┐           ┌──────────────┐              │
│   │ Virtual Network  │           │ main.tf      │              │
│   │ "my-vnet121"     │           │ (empty)      │              │
│   │ Resource Group   │           └──────────────┘              │
│   │ Subnet           │                  │                       │
│   └──────────────────┘                  │                       │
│        │                               │                        │
│        ▼                               ▼                        │
│   ┌─────────────────────────────────────────────┐              │
│   │ terraform import command                    │              │
│   │                                             │              │
│   │ terraform import azurerm_resource_group.rg │              │
│   │   /subscriptions/.../resourceGroups/RSG    │              │
│   │                                             │              │
│   │ terraform import azurerm_virtual_network   │              │
│   │   .vnet /subscriptions/.../vnet/my-vnet121 │              │
│   └─────────────────────────────────────────────┘              │
│                         │                                        │
│                         ▼                                        │
│                  terraform.tfstate                              │
│                  (now contains imported                         │
│                   resource state)                               │
└─────────────────────────────────────────────────────────────────┘
```

### Import Commands
```bash
# Import a resource group
terraform import azurerm_resource_group.rg /subscriptions/.../resourceGroups/RSG

# Import a virtual network
terraform import azurerm_virtual_network.vnet /subscriptions/.../virtualNetworks/my-vnet121

# Import a subnet
terraform import azurerm_subnet.subnet /subscriptions/.../subnets/my-subnet
```

---

## Lab 5: Variables & tfvars

### Purpose
Learn different data types and how to use variable files.

### Variable Types

```hcl
# variable.tf
variable "simple_string" {
  description = "A simple string"
  type        = string
  default     = "hello"
}

variable "simple_number" {
  description = "A number"
  type        = number
  default     = 100
}

variable "simple_bool" {
  description = "A boolean"
  type        = bool
  default     = true
}

variable "list_example" {
  description = "A list of strings"
  type        = list(string)
  default     = ["dev", "qa", "prod"]
}

variable "map_example" {
  description = "A map"
  type        = map(string)
  default     = {
    dev  = "Standard_B1s"
    qa   = "Standard_B2s"
    prod = "Standard_D2s_v3"
  }
}

variable "object_example" {
  description = "An object"
  type = object({
    name    = string
    size    = string
    storage = number
  })
  default = {
    name    = "myvm"
    size    = "Standard_B1s"
    storage = 128
  }
}
```

### terraform.tfvars File
```hcl
# Values assigned to variables
location       = "canadacentral"
admin_username = "adminuser"
admin_password = "SecurePassword123!"

environment = {
  dev  = "Standard_B1s"
  qa   = "Standard_B2s"
  prod = "Standard_D2s_v3"
}
```

---

## Lab 6: Storage Backend

### Purpose
Store Terraform state remotely in Azure Storage for team collaboration.

### Backend Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                  REMOTE STATE STORAGE                           │
│                                                                 │
│   ┌─────────────┐        ┌──────────────────────────────┐      │
│   │ Developer 1 │        │     AZURE STORAGE            │      │
│   │             │        │                              │      │
│   │ terraform   │───────►│  ┌────────────────────────┐  │      │
│   │ apply       │        │  │  terraform-state/      │  │      │
│   └─────────────┘        │  │    └── prod/           │  │      │
│                          │  │        terraform.tfstate│  │      │
│   ┌─────────────┐        │  │    └── dev/            │  │      │
│   │ Developer 2 │        │  │        terraform.tfstate│ │      │
│   │             │───────►│  └────────────────────────┘  │      │
│   │ terraform   │        │                              │      │
│   │ apply       │        │  ┌────────────────────────┐  │      │
│   └─────────────┘        │  │  terraform-state/      │  │      │
│                          │  │    └── uat/            │  │      │
│   ┌─────────────┐        │  │        terraform.tfstate│ │      │
│   │ Developer 3 │───────►│  └────────────────────────┘  │      │
│   │             │        │                              │      │
│   │ terraform   │        │  Container: terraform-state  │      │
│   │ apply       │        │  Account: stgterraform123    │      │
│   └─────────────┘        └──────────────────────────────┘      │
│                                                                 │
│   ✓ State is shared                                            │
│   ✓ Team members see same infrastructure                       │
│   ✓ Prevents concurrent modifications                          │
└─────────────────────────────────────────────────────────────────┘
```

### Backend Configuration
```hcl
# backend.tf
terraform {
  backend "azurerm" {
    resource_group_name  = "terraform-rg"
    storage_account_name = "stgterraform123"
    container_name       = "terraform-state"
    key                  = "prod/terraform.tfstate"
  }
}
```

---

## Complete Terraform Workflow

```
┌─────────────────────────────────────────────────────────────────┐
│                 TERRAFORM LIFECYCLE                             │
│                                                                 │
│   ┌─────────┐                                                   │
│   │  WRITE  │  Create .tf files                                 │
│   │  CODE   │  Define infrastructure                           │
│   └────┬────┘                                                   │
│        │                                                        │
│        ▼                                                        │
│   ┌─────────┐                                                   │
│   │  INIT   │  terraform init                                   │
│   │         │  - Download providers                             │
│   └────┬────┘  - Setup backend                                  │
│        │        - Initialize state                              │
│        ▼                                                        │
│   ┌─────────┐                                                   │
│   │ PLAN    │  terraform plan                                   │
│   │         │  - Read current state                             │
│   └────┬────┘  - Compare with desired state                    │
│        │    - Show what will be created/                        │
│        │      modified/destroyed                                │
│        ▼                                                        │
│   ┌─────────┐                                                   │
│   │ APPROVE │  Review plan output                               │
│   └────┬────┘  (for production: PR review)                     │
│        │                                                        │
│        ▼                                                        │
│   ┌─────────┐                                                   │
│   │  APPLY  │  terraform apply                                  │
│   │         │  - Create/modify resources                        │
│   └────┬────┘  - Update state file                              │
│        │                                                        │
│        ▼                                                        │
│   ┌─────────┐                                                   │
│   │ STATE   │  terraform.tfstate                                │
│   │ STORED  │  (local or remote)                                │
│   └─────────┘                                                   │
│                                                                 │
│   ┌─────────┐                                                   │
│   │ DESTROY │  terraform destroy                                │
│   │         │  - Delete all resources                           │
│   └─────────┘  - Clean up state                                 │
└─────────────────────────────────────────────────────────────────┘
```

---

## Best Practices Summary

| Practice | Description |
|----------|-------------|
| **Use Variables** | Never hardcode values; use variables |
| **Use tfvars** | Environment-specific values in .tfvars files |
| **Remote State** | Use Azure Storage for team collaboration |
| **Key Vault** | Store secrets in Key Vault, not in code |
| **Workspaces** | Separate environments with workspaces |
| **Import** | Bring existing resources under Terraform management |
| **State file** | Never commit terraform.tfstate to version control |

---

## File Descriptions

| File | Purpose |
|------|---------|
| `main.tf` | Main Terraform configuration |
| `variable.tf` | Variable definitions |
| `provider.tf` | Azure provider configuration |
| `terraform.tfvars` | Variable values |
| `output.tf` | Output values after apply |
| `backend.tf` | Remote backend configuration |
| `*.tfstate` | Terraform state (DO NOT COMMIT) |
| `.terraform.lock.hcl` | Provider version lock |

---

## Quick Start Commands

```bash
# Initialize Terraform
terraform init

# Plan changes
terraform plan -var-file=dev.tfvars

# Apply changes
terraform apply -var-file=dev.tfvars

# Show current state
terraform state list

# Destroy resources
terraform destroy -var-file=dev.tfvars
```
