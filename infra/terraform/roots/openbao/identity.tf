resource "vault_identity_group" "openbao_users" {
  name = "openbao-users"
  type = "external"

  policies = [
    vault_policy.openbao_secrets.name
  ]
}

resource "vault_identity_group" "openbao_admins" {
  name = "openbao-admins"
  type = "external"

  policies = [
    vault_policy.openbao_admin.name
  ]
}

resource "vault_identity_group_alias" "openbao_users" {
  name = "openbao-users"

  mount_accessor = vault_jwt_auth_backend.oidc.accessor
  canonical_id   = vault_identity_group.openbao_users.id
}

resource "vault_identity_group_alias" "openbao_admins" {
  name = "openbao-admins"

  mount_accessor = vault_jwt_auth_backend.oidc.accessor
  canonical_id   = vault_identity_group.openbao_admins.id
}
