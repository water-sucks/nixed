variable "region" {
  type        = string
  description = "Vultr region identifier"
}

variable "nixos_bootstrap" {
  description = "Optional one-time NixOS bootstrap settings. Leave null to skip."
  type = object({
    john_madden_sops_age_key_path = string
  })
  default = null
}
