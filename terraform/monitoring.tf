locals { # Define local helper values
  storage_suffix = substr(sha256(azurerm_resource_group.main.id), 0, 8) # Unique 8-char suffix from RG ID
} # End locals block

resource "azurerm_storage_account" "incident_logs" { # Create Storage Account for incident JSON logs
  name                     = "stoutage${local.storage_suffix}" # Globally unique lowercase storage name
  resource_group_name      = azurerm_resource_group.main.name # Place inside main Resource Group
  location                 = azurerm_resource_group.main.location # Match Resource Group region
  account_tier             = "Standard" # Standard tier for low-cost storage
  account_replication_type = "LRS" # Locally redundant storage for low lab cost
  min_tls_version          = "TLS1_2" # Enforce TLS 1.2 minimum encryption
  tags                     = var.tags # Apply shared project tags
} # End storage account block

resource "azurerm_storage_container" "logs" { # Create private Blob container for logs
  name                  = "incident-logs" # Container name for incident JSON files
  storage_account_id    = azurerm_storage_account.incident_logs.id # Link to incident_logs Storage Account
  container_access_type = "private" # Block anonymous public access
} # End storage container block

resource "azurerm_logic_app_workflow" "outage_handler" { # Create serverless Logic App workflow
  name                = "${var.project_name}-${var.environment}-logic" # Name Logic App using project/env
  location            = azurerm_resource_group.main.location # Match Resource Group region
  resource_group_name = azurerm_resource_group.main.name # Place inside main Resource Group
  tags                = var.tags # Apply shared project tags

  identity { # Configure Managed Identity block
    type = "SystemAssigned" # Enable Azure-managed Entra ID identity
  } # End identity block
} # End Logic App workflow block

resource "azurerm_role_assignment" "logic_app_blob_contributor" { # Grant Logic App storage write access
  scope                = azurerm_storage_account.incident_logs.id # Scope permission to incident_logs account
  role_definition_name = "Storage Blob Data Contributor" # Built-in role allowing blob writes
  principal_id         = azurerm_logic_app_workflow.outage_handler.identity[0].principal_id # Logic App identity ID
} # End role assignment block

resource "azurerm_logic_app_trigger_http_request" "alert_receiver" { # Expose HTTP endpoint to receive alerts
  name         = "manual" # Default trigger name required by Logic Apps
  logic_app_id = azurerm_logic_app_workflow.outage_handler.id # Attach trigger to outage_handler workflow

  schema = jsonencode({ # Define expected Common Alert Schema JSON structure
    type = "object" # Root payload is a JSON object
    properties = { # Expected top-level JSON fields
      schemaId = { type = "string" } # Alert schema identifier string
      data     = { type = "object" } # Nested alert details object
    } # End properties map
  }) # End JSON schema definition
} # End HTTP trigger block

resource "azurerm_logic_app_action_custom" "write_incident_blob" { # Define custom HTTP action to save JSON log
  name         = "Write_Incident_JSON_to_Blob" # Action name shown in Logic App run history
  logic_app_id = azurerm_logic_app_workflow.outage_handler.id # Attach action to outage_handler workflow

  body = jsonencode({ # Serialize Logic App workflow action definition
    type = "Http" # Use built-in HTTP connector action
    inputs = { # Configure HTTP request parameters
      method = "PUT" # HTTP PUT creates or overwrites a blob
      uri    = "https://${azurerm_storage_account.incident_logs.name}.blob.core.windows.net/${azurerm_storage_container.logs.name}/incident-@{utcNow('yyyyMMdd-HHmmss')}.json" # Target timestamped blob URL
      headers = { # Required Azure Blob REST API headers
        "x-ms-blob-type" = "BlockBlob" # Specify standard BlockBlob upload type
        "x-ms-version"   = "2020-04-08" # Azure Storage REST API version
        "Content-Type"   = "application/json" # Store payload as JSON content
      } # End headers map
      body = "@triggerBody()" # Forward full incoming alert JSON payload
      authentication = { # Authenticate using Managed Identity
        type     = "ManagedServiceIdentity" # Use the Logic App's SystemAssigned identity
        audience = "https://storage.azure.com/" # Target Azure Resource Manager / Storage audience
      } # End authentication map
    } # End inputs map
    runAfter = {} # Run immediately after trigger fires
  }) # End action body definition
} # End custom Blob writer action block

resource "azurerm_monitor_action_group" "ops_team" { # Create Action Group to dispatch notifications
  name                = "${var.project_name}-${var.environment}-ag" # Name Action Group using project/env
  resource_group_name = azurerm_resource_group.main.name # Place inside main Resource Group
  short_name          = "vmoutage" # Short display name (max 12 chars) for SMS/email headers
  tags                = var.tags # Apply shared project tags

  email_receiver { # Configure email alert destination
    name                    = "sendtoadmin" # Receiver identifier inside Action Group
    email_address           = var.alert_email # Recipient email from terraform.tfvars
    use_common_alert_schema = true # Use unified JSON schema with rich VM/event details
  } # End email receiver block

  logic_app_receiver { # Configure Logic App webhook destination
    name                    = "triggerincidentlogger" # Receiver identifier inside Action Group
    resource_id             = azurerm_logic_app_workflow.outage_handler.id # Target Logic App resource ID
    callback_url            = azurerm_logic_app_trigger_http_request.alert_receiver.callback_url # HTTP trigger URL
    use_common_alert_schema = true # Send unified JSON payload to Logic App
  } # End Logic App receiver block
} # End Action Group block

resource "azurerm_monitor_activity_log_alert" "vm_deallocate" { # Create alert rule watching for VM power-off
  name                = "${var.project_name}-${var.environment}-deallocate-alert" # Descriptive alert rule name
  resource_group_name = azurerm_resource_group.main.name # Place alert rule inside main Resource Group
  location            = "global" # Activity Log Alerts must use global location in Azure
  scopes              = [azurerm_linux_virtual_machine.main.id] # Monitor only our target lab VM
  description         = "CRITICAL P1/P2 POWER OUTAGE: Target Linux VM deallocated. Immediate Action: Follow the 3 AM Blackout Runbook step-by-step at https://github.com/shayiq-tech/azure-outage-simulation/blob/main/RUNBOOK.md" # Alert description
  tags                = var.tags # Apply shared project tags

  criteria { # Define conditions that trigger the alert
    category       = "Administrative" # Watch Azure Resource Manager control-plane events
    operation_name = "Microsoft.Compute/virtualMachines/deallocate/action" # Match VM deallocate action
    status         = "Succeeded" # Fire only after deallocation finishes (avoids duplicate alerts)
  } # End criteria block

  action { # Link alert rule to Action Group
    action_group_id = azurerm_monitor_action_group.ops_team.id # Invoke ops_team Action Group on match
  } # End action block
} # End Activity Log Alert block
