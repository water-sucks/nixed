output "openbao_client_id" {
  description = "OpenBao client ID"
  value       = authentik_provider_oauth2.openbao.client_id
}

output "openbao_client_secret" {
  description = "OpenBao client secret"
  sensitive   = true
  value       = authentik_provider_oauth2.openbao.client_secret
}
