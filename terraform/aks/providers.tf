provider "azurerm" {
  features {}

  resource_provider_registrations = "none"
}

provider "kubernetes" {
  host                   = module.cluster_data.kubernetes_host
  client_certificate     = module.cluster_data.kubernetes_client_certificate
  client_key             = module.cluster_data.kubernetes_client_key
  cluster_ca_certificate = module.cluster_data.kubernetes_cluster_ca_certificate
  dynamic "exec" {
    for_each = module.cluster_data.azure_RBAC_enabled ? [1] : []
    content {
      api_version = "client.authentication.k8s.io/v1beta1"
      command     = "kubelogin"
      args        = module.cluster_data.kubelogin_args
    }
  }
}

provider "airbyte" {
  server_url    = "${local.airbyte_server_url}/api/public/v1"
  client_id     = try(module.infrastructure_secrets.map.AIRBYTE-CLIENT-ID, "")
  client_secret = try(module.infrastructure_secrets.map.AIRBYTE-CLIENT-SECRET, "")
}

provider "statuscake" {
  api_token = data.azurerm_key_vault_secret.statuscake_api_token.value
}
