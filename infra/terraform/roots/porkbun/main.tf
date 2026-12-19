data "terraform_remote_state" "vultr" {
  backend = "pg"

  config = {
    schema_name = "vultr"
  }
}

data "terraform_remote_state" "tigris" {
  backend = "pg"

  config = {
    schema_name = "tigris"
  }
}
