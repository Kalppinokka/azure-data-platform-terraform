output "resource_group_name" {
  value       = azurerm_resource_group.this.name
  description = "Name of the resource group."
}

output "vnet_id" {
  value       = module.networking.vnet_id
  description = "ID of the virtual network."
}

output "public_subnet_id" {
  value       = module.networking.public_subnet_id
  description = "ID of the public subnet."
}

output "private_subnet_id" {
  value       = module.networking.private_subnet_id
  description = "ID of the private subnet."
}

output "storage_account_name" {
  value       = module.storage.storage_account_name
  description = "Name of the ADLS Gen2 storage account."
}

output "primary_dfs_endpoint" {
  value       = module.storage.primary_dfs_endpoint
  description = "Primary Data Lake Storage (DFS) endpoint of the storage account."
}

output "key_vault_uri" {
  value       = module.key_vault.key_vault_uri
  description = "URI of the key vault."
}

output "databricks_workspace_url" {
  value       = module.databricks.workspace_url
  description = "URL of the Databricks workspace."
}
