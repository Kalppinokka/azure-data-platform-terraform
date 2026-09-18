locals {
  name_prefix = "${var.project_name}-${var.environment}"

  tags = merge(var.tags, {
    module = "databricks"
  })
}

resource "azurerm_databricks_workspace" "this" {
  name                        = "${local.name_prefix}-databricks"
  resource_group_name         = var.resource_group_name
  location                    = var.location
  sku                         = "premium"
  managed_resource_group_name = "${local.name_prefix}-databricks-managed-rg"

  custom_parameters {
    virtual_network_id                                   = var.vnet_id
    public_subnet_name                                   = var.public_subnet_name
    private_subnet_name                                  = var.private_subnet_name
    public_subnet_network_security_group_association_id  = var.public_nsg_id
    private_subnet_network_security_group_association_id = var.private_nsg_id
  }

  tags = local.tags
}
