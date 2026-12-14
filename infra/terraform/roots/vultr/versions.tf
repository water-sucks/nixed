terraform {
  required_version = ">= 1.11.0"

  required_providers {
    null = {
      source = "hashicorp/null"
    }

    external = {
      source = "hashicorp/external"
    }

    vultr = {
      source  = "vultr/vultr"
      version = "~> 2.0"
    }
  }
}
