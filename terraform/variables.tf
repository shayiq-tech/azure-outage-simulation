variable "location" {
  description = "Azure region where resources will be deployed."
  type        = string
  default     = "uksouth"
}

variable "project_name" {
  description = "Short identifier for the project used in resource naming."
  type        = string
  default     = "azure-outage-sim"
}

variable "environment" {
  description = "Deployment environment name (for example, lab, dev, or prod)."
  type        = string
  default     = "lab"
}

variable "tags" {
  description = "Common tags applied to provisioned Azure resources."
  type        = map(string)
  default = {
    project    = "azure-outage-simulation"
    managed_by = "terraform"
    cost_tier  = "zero-idle-lab"
  }
}

variable "vm_size" {
  description = "Azure Linux virtual machine size (use a small burstable SKU for cost-conscious testing)."
  type        = string
  default     = "Standard_B1s"
}

variable "admin_username" {
  description = "Administrative username for the Linux virtual machine."
  type        = string
  default     = "azureuser"
}

variable "ssh_public_key_path" {
  description = "Path to the local SSH public key file used to authenticate to the Linux VM."
  type        = string
  default     = "~/.ssh/id_ed25519.pub"
}
