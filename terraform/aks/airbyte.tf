variable "pg_airbyte_enabled" {
  type        = bool
  default     = false
  description = "Enable logical replication on Postgres for Airbyte. Restarts the database server"
}
