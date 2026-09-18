variable "project_name" {
  type        = string
  description = "Short name of the project, used as a prefix for resource names."
  default     = "dataplatform"
}

variable "environment" {
  type        = string
  description = "Deployment environment. Must be one of: dev, prod."
  default     = "prod"

  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "environment must be one of: dev, prod."
  }
}

variable "location" {
  type        = string
  description = "Azure region resources are deployed into."
  default     = "northeurope"
}

variable "vnet_address_space" {
  type        = list(string)
  description = "Address space assigned to the virtual network."
  default     = ["10.1.0.0/16"]
}

variable "public_subnet_prefix" {
  type        = list(string)
  description = "Address prefix assigned to the public subnet."
  default     = ["10.1.1.0/24"]
}

variable "private_subnet_prefix" {
  type        = list(string)
  description = "Address prefix assigned to the private subnet."
  default     = ["10.1.2.0/24"]
}
