output "vnet_id" {
  value       = azurerm_virtual_network.this.id
  description = "ID of the virtual network."
}

output "vnet_name" {
  value       = azurerm_virtual_network.this.name
  description = "Name of the virtual network."
}

output "public_subnet_id" {
  value       = azurerm_subnet.public.id
  description = "ID of the public subnet."
}

output "private_subnet_id" {
  value       = azurerm_subnet.private.id
  description = "ID of the private subnet."
}

output "public_nsg_id" {
  value       = azurerm_network_security_group.public.id
  description = "ID of the network security group attached to the public subnet."
}

output "private_nsg_id" {
  value       = azurerm_network_security_group.private.id
  description = "ID of the network security group attached to the private subnet."
}
