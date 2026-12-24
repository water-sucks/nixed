data "terraform_remote_state" "authentik" {
  backend = "pg"

  config = {
    schema_name = "authentik"
  }
}

resource "vault_mount" "secret" {
  path        = "secret"
  type        = "kv-v2"
  description = "KV v2 secrets store for Terraform and workflows"
}
