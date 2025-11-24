output "sql_server_fqdn" {
  value = azurerm_mssql_server.sql_server.fully_qualified_domain_name
}

output "key_vault_uri" {
  value = azurerm_key_vault.kv.vault_uri
}
