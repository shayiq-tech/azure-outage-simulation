terraform {                      # Configure core Terraform settings
  required_version = ">= 1.17.0" # Require Terraform 1.17.0 or newer

  required_providers {              # Declare external providers Terraform must download
    azurerm = {                     # Microsoft Azure provider alias
      source  = "hashicorp/azurerm" # Official Azure provider registry address
      version = "~> 5.16.0"         # Allow 5.16.x patch updates up to 5.17.0
    }
  }
}

provider "azurerm" { # Configure how Terraform connects to Azure
  features {}        # Required empty block for azurerm provider initialisation
}
