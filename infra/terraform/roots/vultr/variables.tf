variable "region" {
  type        = string
  description = "Vultr region identifier"
}

variable "install_nixos" {
  type    = bool
  default = false
}

variable "JohnMadden_sops_age_key_path" {
  type      = string
  default   = null
  sensitive = true

  validation {
    condition     = !var.install_nixos || coalesce(var.JohnMadden_sops_age_key_path, "") != ""
    error_message = "Installing NixOS on JohnMadden requires an age key path."
  }

  validation {
    condition = (
      var.JohnMadden_sops_age_key_path == null ||
      var.JohnMadden_sops_age_key_path == "" ||
      try(fileexists(var.JohnMadden_sops_age_key_path), false)
    )
    error_message = "No age key file found at ${coalesce(var.JohnMadden_sops_age_key_path, "<unset>")}."
  }
}

