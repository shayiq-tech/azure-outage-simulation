variable "location" {
  description = "Azure region where simulation resources will be deployed."
  type        = string
  default     = "uksouth"
}

variable "project_name" {
  description = "Short project identifier used for naming Azure resources."
  type        = string
  default     = "azure-outage-sim"
}

variable "environment" {
  description = "Deployment environment label (for example, lab, dev, or staging)."
  type        = string
  default     = "lab"
}

variable "tags" {
  description = "Common tags applied to all provisioned Azure resources."
  type        = map(string)
  default = {
    managed_by  = "terraform"
    project     = "azure-outage-simulation"
    environment = "lab"
  }
}
