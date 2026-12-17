data "terraform_remote_state" "vultr" {
  backend = "pg"

  config = {
    schema_name = "vultr"
  }
}
