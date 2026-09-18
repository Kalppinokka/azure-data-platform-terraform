locals {
  name_prefix = "${var.project_name}-${var.environment}"

  # Storage account names must be globally unique, lowercase alphanumeric,
  # and 3-24 characters long, so hyphens are stripped and a random suffix
  # is appended instead of following the standard naming convention.
  storage_account_name = lower(substr(
    "${replace(var.project_name, "-", "")}${var.environment}${random_string.storage_suffix.result}",
    0,
    24,
  ))

  tags = merge(var.tags, {
    module = "storage"
  })

  containers = ["bronze", "silver", "gold"]
}

resource "random_string" "storage_suffix" {
  length  = 4
  special = false
  upper   = false
}

resource "azurerm_storage_account" "this" {
  name                     = local.storage_account_name
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  account_kind             = "StorageV2"
  is_hns_enabled           = true
  min_tls_version          = "TLS1_2"

  tags = local.tags
}

resource "azurerm_storage_container" "this" {
  for_each              = toset(local.containers)
  name                  = each.value
  storage_account_name  = azurerm_storage_account.this.name
  container_access_type = "private"
}
