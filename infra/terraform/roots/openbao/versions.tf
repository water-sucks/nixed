terraform {
  required_providers {
    vault = {
      source  = "opentofu/vault"
      version = "~> 5.14"
    }
  }
}

provider "vault" {
  address = "https://secrets.int.snare.dev"
}
