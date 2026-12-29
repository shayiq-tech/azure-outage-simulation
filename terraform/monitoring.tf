# Generate a deterministic 8-character lowercase hex suffix from the RG ID
locals {
  storage_suffix = substr(sha256(azurerm_resource_group.main.id), 0, 8)
}

# Provision Storage Account for immutable JSON incident records
resource "azurerm_storage_account" "incident_logs" {
  name                     = "stoutage${local.storage_suffix}"
  resource_group_name      = azurerm_resource_group.main.name
  location                 = azurerm_resource_group.main.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  min_tls_version          = "TLS1_2"
  tags                     = var.tags
}

# Create private Blob container inside the Storage Account
resource "azurerm_storage_container" "logs" {
  name                  = "incident-logs"
  storage_account_id    = azurerm_storage_account.incident_logs.id
  container_access_type = "private"
}

# Provision Consumption Logic App with a System-Assigned Managed Identity
resource "azurerm_logic_app_workflow" "outage_handler" {
  name                = "${var.project_name}-${var.environment}-logic"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  tags                = var.tags

  identity {
    type = "SystemAssigned"
  }
}

# Grant the Logic App permission to upload JSON incident logs to the Storage Account
resource "azurerm_role_assignment" "logic_app_blob_contributor" {
  scope                = azurerm_storage_account.incident_logs.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azurerm_logic_app_workflow.outage_handler.identity[0].principal_id
}
