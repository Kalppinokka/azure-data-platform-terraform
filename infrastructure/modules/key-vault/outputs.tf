output "key_vault_id" {
  value       = azurerm_key_vault.this.id
  description = "ID of the key vault."
}

output "key_vault_uri" {
  value       = azurerm_key_vault.this.vault_uri
  description = "URI of the key vault."
}

output "key_vault_name" {
  value       = azurerm_key_vault.this.name
  description = "Name of the key vault."
}
