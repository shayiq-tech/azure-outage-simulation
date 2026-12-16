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

resource "azurerm_network_security_group" "main" {                   # Create virtual firewall for the lab VM
  name                = "${var.project_name}-${var.environment}-nsg" # Name NSG using project and environment
  location            = azurerm_resource_group.main.location         # Match resource group region (uksouth)
  resource_group_name = azurerm_resource_group.main.name             # Place NSG inside main resource group
  tags                = var.tags                                     # Apply shared cost and tracking tags
}                                                                    # End of azurerm_network_security_group.main

resource "azurerm_network_interface" "main" {                        # Create virtual network card for the Linux VM
  name                = "${var.project_name}-${var.environment}-nic" # Name NIC using project and environment
  location            = azurerm_resource_group.main.location         # Match resource group region (uksouth)
  resource_group_name = azurerm_resource_group.main.name             # Place NIC inside main resource group
  tags                = var.tags                                     # Apply shared cost and tracking tags

  ip_configuration {                                           # Define how the NIC gets an IP address on the subnet
    name                          = "internal"                 # Name of primary IP configuration block
    subnet_id                     = azurerm_subnet.internal.id # Attach NIC to 10.10.1.0/24 subnet
    private_ip_address_allocation = "Dynamic"                  # Let Azure assign a private IP from 10.10.1.0/24
    # No public_ip_address_id is set so the VM has no public IP (Option B)
  } # End of ip_configuration block
}   # End of azurerm_network_interface.main

resource "azurerm_network_interface_security_group_association" "main" { # Bind NSG firewall to NIC
  network_interface_id      = azurerm_network_interface.main.id          # Target NIC ID
  network_security_group_id = azurerm_network_security_group.main.id     # Associated NSG ID
}                                                                        # End of azurerm_network_interface_security_group_association.main

resource "azurerm_linux_virtual_machine" "main" {                               # Provision the target Linux VM for outage tests
  name                            = "${var.project_name}-${var.environment}-vm" # VM resource name in Azure
  location                        = azurerm_resource_group.main.location        # Match resource group region (uksouth)
  resource_group_name             = azurerm_resource_group.main.name            # Place VM inside main resource group
  size                            = var.vm_size                                 # Use burstable SKU from variables.tf (Standard_B1s)
  admin_username                  = var.admin_username                          # Set Linux administrative login user (azureuser)
  disable_password_authentication = true                                        # Enforce key-based auth only; disable SSH passwords
  network_interface_ids = [                                                     # Attach the NIC created above to the VM
    azurerm_network_interface.main.id,                                          # Primary network interface ID
  ]                                                                             # End of network_interface_ids list
  tags = var.tags                                                               # Apply shared cost and tracking tags

  admin_ssh_key {                              # Satisfy Azure VM credential requirement using local public key
    username   = var.admin_username            # Match admin_username so key maps to that account
    public_key = file(var.ssh_public_key_path) # Read public key string from ~/.ssh/id_ed25519.pub
  }                                            # End of admin_ssh_key block

  os_disk {                               # Configure managed operating system disk
    caching              = "ReadWrite"    # Disk caching mode suited for Linux OS disk
    storage_account_type = "Standard_LRS" # Low-cost locally redundant HDD storage for lab tests
  }                                       # End of os_disk block

  source_image_reference {         # Specify Ubuntu 24.04 LTS marketplace image
    publisher = "Canonical"        # Image publisher name
    offer     = "ubuntu-24_04-lts" # Ubuntu 24.04 LTS offering
    sku       = "server"           # Server edition SKU
    version   = "latest"           # Use latest available patch version of this image
  }                                # End of source_image_reference block
}                                  # End of azurerm_linux_virtual_machine.main
