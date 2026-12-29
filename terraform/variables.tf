variable "location" {                                            # Define the Azure region input variable
  description = "Azure region where resources will be deployed." # Explain what this variable controls
  type        = string                                           # Require text value
  default     = "ukwest"                                         # Default to UK West region
}                                                                # End of location variable

variable "project_name" {                                                   # Define the project name prefix variable
  description = "Short identifier for the project used in resource naming." # Explain naming purpose
  type        = string                                                      # Require text value
  default     = "azure-outage-sim"                                          # Default project name
}                                                                           # End of project_name variable

variable "environment" {                                                        # Define the environment name variable
  description = "Deployment environment name (for example, lab, dev, or prod)." # Explain environment purpose
  type        = string                                                          # Require text value
  default     = "lab"                                                           # Default to lab environment
}                                                                               # End of environment variable

variable "tags" {                                                     # Define shared resource tags map
  description = "Common tags applied to provisioned Azure resources." # Explain tagging purpose
  type        = map(string)                                           # Require key-value text pairs
  default = {                                                         # Default tag values
    project    = "azure-outage-simulation"                            # Project tag for grouping resources
    managed_by = "terraform"                                          # Mark resource as Terraform-managed
    cost_tier  = "zero-idle-lab"                                      # Remind to keep idle cost near zero
  }                                                                   # End of default tags map
}                                                                     # End of tags variable

variable "vm_size" {                                                                      # Define the Linux VM size variable
  description = "Azure Linux VM size (defaults to Standard_D2s_v6 general-purpose SKU for reliable UK West capacity under ephemeral runs)." # Explain sizing choice
  type        = string                                                                    # Require text value
  default     = "Standard_D2s_v6"                                                         # VM Size
}                                                                                         # End of vm_size variable

variable "admin_username" {                                              # Define the Linux admin login username
  description = "Administrative username for the Linux virtual machine." # Explain admin user setting
  type        = string                                                   # Require text value
  default     = "azureuser"                                              # Default SSH login username
}                                                                        # End of admin_username variable

variable "ssh_public_key_path" {                                                              # Define path to your local SSH public key
  description = "Path to the local SSH public key file used to authenticate to the Linux VM." # Explain SSH key path
  type        = string                                                                        # Require file path text
  default     = "~/.ssh/id_ed25519.pub"                                                       # Default ed25519 public key location on your Mac
}                                                                                             # End of ssh_public_key_path variable

variable "alert_email" {                                                        # Define the recipient email variable for outage alerts
  description = "Email address to receive automated outage alerts."             # Explain what this variable is for
  type        = string                                                          # Require text value
}                                                                               # End of alert_email variable
