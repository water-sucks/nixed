output "oidc_mount_accessor" {
  description = "OpenBao OIDC mount accessor"
  value       = vault_jwt_auth_backend.oidc.accessor
}

output "oidc_role" {
  value = vault_jwt_auth_backend_role.users.role_name
}

output "identity_groups" {
  value = {
    users  = vault_identity_group.openbao_users.id
    admins = vault_identity_group.openbao_admins.id
  }
}
