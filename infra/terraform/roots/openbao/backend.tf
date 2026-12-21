terraform {
  backend "pg" {
    schema_name = "openbao"
  }
}
