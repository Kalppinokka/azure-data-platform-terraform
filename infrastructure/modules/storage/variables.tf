variable "resource_group_name" {
  type        = string
  description = "Name of the resource group the storage resources are deployed into."
}

variable "location" {
  type        = string
  description = "Azure region the storage resources are deployed into."
}

variable "environment" {
  type        = string
  description = "Deployment environment. Must be one of: dev, prod."

  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "environment must be one of: dev, prod."
  }
}

variable "project_name" {
  type        = string
  description = "Short name of the project, used as a prefix for resource names."
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to all storage resources."
  default     = {}
}
