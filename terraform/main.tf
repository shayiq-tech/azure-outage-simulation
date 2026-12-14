resource "azurerm_resource_group" "main" {               # Create the main Azure Resource Group container/folder
  name     = "${var.project_name}-${var.environment}-rg" # Name the Resource Group using project and environment variables
  location = var.location                                # Set the Azure region (e.g., uksouth) from variables.tf
  tags     = var.tags                                    # Attach shared project and cost-tracking labels
}                                                        # End of the Resource Group block

resource "azurerm_virtual_network" "main" {                           # Create a Virtual Network called "main" in Terraform
  name                = "${var.project_name}-${var.environment}-vnet" # Name the VNet using your project and environment variables
  address_space       = ["10.10.0.0/16"]                              # Give the VNet a private pool of 65,536 IP addresses
  location            = azurerm_resource_group.main.location          # Match the Resource Group's region (and build it first/beforehand)
  resource_group_name = azurerm_resource_group.main.name              # Put the VNet inside the Resource Group (and build it first/beforehand)
  tags                = var.tags                                      # Attach your shared project and cost-tracking labels
}                                                                     # End of the Virtual Network block

resource "azurerm_subnet" "internal" {                                   # Create a Subnet named "internal" in Terraform
  name                 = "${var.project_name}-${var.environment}-subnet" # Name the subnet using your project and environment variables
  resource_group_name  = azurerm_resource_group.main.name                # Place the subnet under the same Resource Group
  virtual_network_name = azurerm_virtual_network.main.name               # Link the subnet to the VNet above (and build the VNet first)
  address_prefixes     = ["10.10.1.0/24"]                                # Carve out 256 private IPs from the VNet (Azure reserves 5)
}                                                                        # End of the Subnet block
