terraform {
  required_providers {
    porkbun = {
      source  = "jianyuan/porkbun"
      version = "~> 0.4"
    }
  }
}

provider "porkbun" {}
