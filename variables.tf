variable "location" {
  description = "Azure region"
  default     = "Central India"
}

variable "resource_group_name" {
  description = "Resource group name"
  default     = "rg-sql-demo"
}

variable "sql_server_name" {
  description = "SQL Server name"
  default     = "sqlserverdemo1234"
}

variable "sql_admin_username" {
  description = "SQL admin username"
  default     = "sqladminuser"
}

variable "sql_admin_password" {
  description = "SQL admin password"
  sensitive   = true
  default = "Ahila@123$"
 }

variable "key_vault_name" {
  description = "Azure Key Vault name"
  default     = "kv-sqldemo010101"
}

variable "vnet_name" {
  description = "Virtual network name"
  default     = "vnet-sqldemo"
}

variable "subnet_name" {
  description = "Subnet name for Key Vault access"
  default     = "subnet-keyvault"
}
