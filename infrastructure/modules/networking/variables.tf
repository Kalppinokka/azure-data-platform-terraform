variable "resource_group_name" {
  type        = string
  description = "Name of the resource group the networking resources are deployed into."
}

variable "location" {
  type        = string
  description = "Azure region the networking resources are deployed into."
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

variable "vnet_address_space" {
  type        = list(string)
  description = "Address space assigned to the virtual network."
  default     = ["10.0.0.0/16"]
}

variable "public_subnet_prefix" {
  type        = list(string)
  description = "Address prefix assigned to the public subnet."
  default     = ["10.0.1.0/24"]
}

variable "private_subnet_prefix" {
  type        = list(string)
  description = "Address prefix assigned to the private subnet."
  default     = ["10.0.2.0/24"]
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to all networking resources."
  default     = {}
}
