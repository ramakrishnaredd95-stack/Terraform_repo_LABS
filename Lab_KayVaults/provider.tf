terraform {
  required_version = ">=1.4.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">=4.0"
    }
  }
}

provider "azurerm" {
  features {}

  # client_id       = "17ef6fd3-028c-41f8-8ca6-a57052a501af"
  # client_secret   = ""
  # tenant_id       = "b30b896e-cb71-4b39-8e1f-c49aedb07bde"
  subscription_id = "16d60876-2016-4013-9895-cc00224e539c"
}

data "azurerm_client_config" "current" {}
