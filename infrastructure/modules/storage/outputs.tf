output "storage_account_id" {
  value       = azurerm_storage_account.this.id
  description = "ID of the ADLS Gen2 storage account."
}

output "storage_account_name" {
  value       = azurerm_storage_account.this.name
  description = "Name of the ADLS Gen2 storage account."
}

output "primary_dfs_endpoint" {
  value       = azurerm_storage_account.this.primary_dfs_endpoint
  description = "Primary Data Lake Storage (DFS) endpoint of the storage account."
}

output "container_names" {
  value       = [for c in azurerm_storage_container.this : c.name]
  description = "Names of the bronze, silver, and gold containers."
}

output "container_ids" {
  value       = { for k, c in azurerm_storage_container.this : k => c.id }
  description = "Map of container name to container resource ID."
}
