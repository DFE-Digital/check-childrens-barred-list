module "airbyte" {
  source = "./vendor/modules/aks//aks/airbyte"

  count = var.airbyte_enabled ? 1 : 0

  environment           = local.app_name_suffix
  azure_resource_prefix = var.azure_resource_prefix
  service_short         = var.service_short
  service_name          = local.service_name
  docker_image          = var.app_docker_image
  postgres_version      = var.postgres_version
  postgres_url          = module.postgres.url

  host_name     = module.postgres.host
  database_name = module.postgres.name

  workspace_id      = var.airbyte_enabled ? module.infrastructure_secrets.map.AIRBYTE-WORKSPACE-ID : null
  client_id         = var.airbyte_enabled ? module.infrastructure_secrets.map.AIRBYTE-CLIENT-ID : null
  client_secret     = var.airbyte_enabled ? module.infrastructure_secrets.map.AIRBYTE-CLIENT-SECRET : null
  repl_password     = var.airbyte_enabled ? module.infrastructure_secrets.map.AIRBYTE-REPLICATION-PASSWORD : null
  server_url        = local.airbyte_server_url
  connection_status = var.connection_status

  cluster           = var.cluster
  namespace         = var.namespace
  gcp_taxonomy_id   = local.gcp_taxonomy_id
  gcp_policy_tag_id = local.gcp_policy_tag_id
  gcp_keyring       = local.gcp_keyring
  gcp_key           = local.gcp_key

  config_map_ref = module.application_configuration.kubernetes_config_map_name
  secret_ref     = module.application_configuration.kubernetes_secret_name
  cpu            = module.cluster_data.configuration_map.cpu_min

  use_azure         = var.deploy_azure_backing_services
  gcp_bq_sa         = try(module.dfe_analytics[0].service_account_email, null)
  gcp_bq_sa_enabled = var.enable_dfe_analytics_federated_auth
}

variable "airbyte_enabled" {
  type        = bool
  default     = false
  description = "Create the Airbyte source, destination and connection"
}

variable "connection_status" {
  type        = string
  default     = "inactive"
  description = "Airbyte connection status, either active or inactive"

  validation {
    condition     = contains(["active", "inactive"], var.connection_status)
    error_message = "connection_status must be either active or inactive."
  }
}

variable "pg_airbyte_enabled" {
  type        = bool
  default     = false
  description = "Enable logical replication on Postgres for Airbyte. Restarts the database server"
}

locals {
  gcp_project       = "teaching-qualifications"
  gcp_keyring       = "aytq-key-ring"
  gcp_key           = "aytq-key"
  gcp_taxonomy_id   = 5159319666739647034
  gcp_policy_tag_id = 2606812594222933114

  gcp_dataset_name   = replace("${var.service_short}_airbyte_${local.app_name_suffix}", "-", "_")
  airbyte_server_url = "https://airbyte-${var.namespace}.${module.cluster_data.ingress_domain}"

  airbyte_variables = var.airbyte_enabled ? {
    ENABLE_AIRBYTE           = "true"
    BIGQUERY_AIRBYTE_DATASET = local.gcp_dataset_name
    AIRBYTE_SERVER_URL       = local.airbyte_server_url
    BIGQUERY_POLICY_TAGS     = "{\"hidden\":\"projects/${local.gcp_project}/locations/europe-west2/taxonomies/${local.gcp_taxonomy_id}/policyTags/${local.gcp_policy_tag_id}\"}"
  } : {}

  airbyte_secrets = var.airbyte_enabled ? {
    AIRBYTE_CLIENT_ID     = module.infrastructure_secrets.map.AIRBYTE-CLIENT-ID
    AIRBYTE_CLIENT_SECRET = module.infrastructure_secrets.map.AIRBYTE-CLIENT-SECRET
    AIRBYTE_CONFIGURATION = jsonencode({
      SOURCE_ID      = module.airbyte[0].airbyte_source_id
      DESTINATION_ID = module.airbyte[0].airbyte_destination_id
      CONNECTION_ID  = module.airbyte[0].airbyte_connection_id
    })
  } : {}
}
