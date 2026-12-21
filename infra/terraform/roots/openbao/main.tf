data "terraform_remote_state" "authentik" {
  backend = "pg"

  config = {
    schema_name = "authentik"
  }
}
