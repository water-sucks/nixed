resource "authentik_provider_oauth2" "openbao" {
  name               = "OpenBao"
  client_id          = "openbao"
  client_type        = "confidential"
  grant_types        = ["authorization_code", "refresh_token"]
  authorization_flow = data.authentik_flow.default_authorization_flow.id
  invalidation_flow  = data.authentik_flow.default_invalidation_flow.id
  signing_key        = data.authentik_certificate_key_pair.default.id
  property_mappings = concat(
    data.authentik_property_mapping_provider_scope.default_oidc_scopes.ids,
    [
      authentik_property_mapping_provider_scope.groups.id
    ]
  )

  issuer_mode = "per_provider"

  allowed_redirect_uris = [
    {
      matching_mode = "strict"
      url           = "https://secrets.int.snare.dev"
    },
    {
      matching_mode = "strict",
      url           = "http://localhost:8250/oidc/callback"
    }
  ]
}

resource "authentik_application" "openbao" {
  name              = "OpenBao"
  slug              = "openbao"
  protocol_provider = authentik_provider_oauth2.openbao.id
}

resource "authentik_group" "openbao_users" {
  name = "openbao-users"
  users = [
    data.authentik_user.varun.id
  ]
}

resource "authentik_group" "openbao_admins" {
  name = "openbao-admins"
  users = [
    data.authentik_user.varun.id
  ]
}
