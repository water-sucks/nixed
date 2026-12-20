terraform {
  required_providers {
    authentik = {
      source = "goauthentik/authentik"
      # Sync with the NixOS version during version
      # upgrades!!
      version = "~> 2026.5.2"
    }
  }
}

provider "authentik" {}
