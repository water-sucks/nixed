terraform {
  required_version = ">= 1.11.0"

  required_providers {
    vultr = {
      source  = "vultr/vultr"
      version = "~> 2.0"
    }
  }

  backend "pg" {}
}
