variable "resource_group_name" {
  type        = string
  description = "Name of the resource group the Databricks workspace is deployed into."
}

variable "location" {
  type        = string
  description = "Azure region the Databricks workspace is deployed into."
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

variable "vnet_id" {
  type        = string
  description = "ID of the virtual network the workspace is injected into."
}

variable "public_subnet_name" {
  type        = string
  description = "Name of the public (host) subnet used for VNet injection."
}

variable "private_subnet_name" {
  type        = string
  description = "Name of the private (container) subnet used for VNet injection."
}

variable "public_nsg_id" {
  type        = string
  description = "ID of the network security group attached to the public subnet."
}

variable "private_nsg_id" {
  type        = string
  description = "ID of the network security group attached to the private subnet."
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to the Databricks workspace."
  default     = {}
}
