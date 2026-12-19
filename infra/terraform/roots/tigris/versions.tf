terraform {
  required_providers {
    tigris = {
      source  = "tigrisdata/tigris"
      version = "~> 1.0"
    }
  }
}

provider "tigris" {
  access_key = var.tigris_access_key
  secret_key = var.tigris_secret_key
}
