# Random password for VM admin
resource "random_password" "web01_password" {
  length  = 16
  special = true
}

# Random string for Key Vault name suffix (ensures global uniqueness)
resource "random_string" "kv_suffix" {
  length  = 8
  special = false
  upper   = false
}

output "randomstring" {
  value     = random_password.web01_password.result
  sensitive = true
}
