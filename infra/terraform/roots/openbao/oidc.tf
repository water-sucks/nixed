resource "vault_jwt_auth_backend" "oidc" {
  path = "oidc"
  type = "oidc"

  description = "Authentik OIDC authentication"

  default_role = "user"

  oidc_discovery_url = "https://auth.snare.dev/application/o/openbao/"
  oidc_client_id     = data.terraform_remote_state.authentik.outputs.openbao_client_id
  oidc_client_secret = data.terraform_remote_state.authentik.outputs.openbao_client_secret
}

resource "vault_jwt_auth_backend_role" "users" {
  backend = vault_jwt_auth_backend.oidc.path

  role_name = "user"
  role_type = "oidc"

  user_claim   = "email"
  groups_claim = "groups"

  oidc_scopes = [
    "openid",
    "profile",
    "email",
    "groups",
  ]

  bound_audiences = [
    data.terraform_remote_state.authentik.outputs.openbao_client_id,
  ]

  allowed_redirect_uris = [
    "http://localhost:8250/oidc/callback"
  ]

  token_policies = ["default"]
  token_ttl      = 3600
  token_max_ttl  = 7200
}
