
resource "azurerm_resource_group" "rg" {
  name     = var.resource_group_name
  location = var.location
}

# VNet
resource "azurerm_virtual_network" "vnet" {
  name                = var.vnet_name
  address_space       = ["10.0.0.0/16"]
  location            = var.location
  resource_group_name = azurerm_resource_group.rg.name
}

#Subnet
resource "azurerm_subnet" "subnet" {
  name                 = var.subnet_name
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.0.1.0/24"]
  service_endpoints = ["Microsoft.KeyVault"]
}

# SQL Server
resource "azurerm_mssql_server" "sql_server" {
  name                         = var.sql_server_name
  resource_group_name          = azurerm_resource_group.rg.name
  location                     = var.location
  version                      = "12.0"
  administrator_login          = var.sql_admin_username
  administrator_login_password = var.sql_admin_password
}

# SQL DB
resource "azurerm_mssql_database" "sql_db" {
  name                = "sqldbdemo"
  server_id           = azurerm_mssql_server.sql_server.id
  sku_name            = "S0"
  auto_pause_delay_in_minutes = 60
}

# Key Vault
resource "azurerm_key_vault" "kv" {
  name                        = var.key_vault_name
  location                    = var.location
  resource_group_name         = azurerm_resource_group.rg.name
  tenant_id                   = data.azurerm_client_config.current.tenant_id
  # soft_delete_enabled is no longer supported and has been removed
  purge_protection_enabled    = true
  enable_rbac_authorization   = false
  sku_name                    = "standard"
  network_acls {
    default_action = "Deny"
    bypass         = "AzureServices"
    ip_rules = ["49.37.208.206"]
    virtual_network_subnet_ids = [azurerm_subnet.subnet.id]
  }
}

data "azurerm_client_config" "current" {}

# Key Vault Access Policy
/*resource "azurerm_key_vault_access_policy" "kv_policy" {
  key_vault_id = azurerm_key_vault.kv.id
  tenant_id    = data.azurerm_client_config.current.tenant_id
  object_id    = data.azurerm_client_config.current.object_id

  secret_permissions = [
    "Set", "Get", "Delete", "List"
  ]
}*/

resource "azurerm_key_vault_access_policy" "terraform_access" {
  key_vault_id = azurerm_key_vault.kv.id

  tenant_id = data.azurerm_client_config.current.tenant_id
  object_id = data.azurerm_client_config.current.object_id  # This is the identity running Terraform

  secret_permissions = [
    "Get",
    "Set",
    "List",
    "Delete"  ]
}

# Store password in Key Vault
resource "azurerm_key_vault_secret" "sql_password" {
  name         = "sqladmin-password"
  value        = var.sql_admin_password
  key_vault_id = azurerm_key_vault.kv.id
  depends_on = [azurerm_key_vault_access_policy.terraform_access,azurerm_mssql_server.sql_server]
}

