terraform {
  required_version = ">= 1.5.0"

  cloud {
    organization = "REPLACE_WITH_YOUR_ORG"

    workspaces {
      name = "data-platform-prod"
    }
  }

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.80"
    }
  }
}

provider "azurerm" {
  features {}
}

locals {
  name_prefix = "${var.project_name}-${var.environment}"

  tags = {
    project     = var.project_name
    environment = var.environment
    managed_by  = "terraform"
  }
}

resource "azurerm_resource_group" "this" {
  name     = "${local.name_prefix}-rg"
  location = var.location
  tags     = local.tags
}

module "networking" {
  source = "../../modules/networking"

  resource_group_name   = azurerm_resource_group.this.name
  location              = var.location
  environment           = var.environment
  project_name          = var.project_name
  vnet_address_space    = var.vnet_address_space
  public_subnet_prefix  = var.public_subnet_prefix
  private_subnet_prefix = var.private_subnet_prefix
  tags                  = local.tags
}

module "storage" {
  source = "../../modules/storage"

  resource_group_name = azurerm_resource_group.this.name
  location            = var.location
  environment         = var.environment
  project_name        = var.project_name
  tags                = local.tags
}

module "key_vault" {
  source = "../../modules/key-vault"

  resource_group_name = azurerm_resource_group.this.name
  location            = var.location
  environment         = var.environment
  project_name        = var.project_name
  tags                = local.tags
}

module "databricks" {
  source = "../../modules/databricks"

  resource_group_name = azurerm_resource_group.this.name
  location            = var.location
  environment         = var.environment
  project_name        = var.project_name
  vnet_id             = module.networking.vnet_id
  public_subnet_name  = "${local.name_prefix}-public-subnet"
  private_subnet_name = "${local.name_prefix}-private-subnet"
  public_nsg_id       = module.networking.public_nsg_id
  private_nsg_id      = module.networking.private_nsg_id
  tags                = local.tags
}
