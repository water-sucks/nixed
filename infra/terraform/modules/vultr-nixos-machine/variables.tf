variable "name" {
  description = "Machine name"
  type        = string
}

variable "region" {
  description = "Machine region"
  type        = string
}

variable "plan" {
  description = "Machine instance plan"
  type        = string
}

variable "os_id" {
  description = "Initial Vultr OS image ID"
  type        = number
  # TODO: should this directly boot to a NIX_INSTALLER instead? This is Ubuntu
  # for now, but this can be considered later to avoid `kexec` on
  # resource-constrained machines
  default = 2760 # Ubuntu 26.04 LTS x64
}

variable "vpc_ids" {
  description = "Vultr VPCs to attach instance to"
  type        = list(string)
  default     = []
}

variable "enable_ipv6" {
  description = "Enable IPv6 interface on this instance; required if IPv4 is off"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Extra tags to attach to Vultr instance"
  type        = list(string)
  default     = []
}

variable "vultr_ssh_key_ids" {
  description = "SSH public key IDs to authorize on instance"
  type        = list(string)
  default     = []
}

variable "nixos_anywhere_flake_ref" {
  description = "Git ref or tag to use for nixos-anywhere repository"
  default     = "1.14.0"
}

variable "install_nixos" {
  description = "Actually invoke `nixos-anywhere` and start NixOS installations"
  default     = false
}

variable "nixos_flake" {
  description = "Nix flake ref that contains NixOS configuration(s) to install"
  type        = string
}

variable "nixos_configuration" {
  description = "NixOS configuration attribute to install"
  type        = string
}

variable "build_on_remote" {
  description = "Build the NixOS configuration on the instance during installation"
  default     = true
}

variable "authorized_keys" {
  description = "SSH public keys that are authorized on the resulting installation"
  type        = list(string)
  default     = []
}

variable "extra_files" {
  description = "Extra files to include in the new installation"
  type = map(object({
    src  = string,
    dest = string,
    mode = optional(string, "600")
  }))
  default = {}

  validation {
    condition = (
      length(distinct([
        for file in values(var.extra_files) : file.dest
      ])) == length(var.extra_files)
    )

    error_message = <<EOF
Each extra_files entry must have a unique destination path.
Combine source files before provisioning if they need to share a destination."
EOF
  }

  validation {
    condition = alltrue([
      for file in values(var.extra_files) :
      startswith(file.dest, "/") &&
      !strcontains(file.dest, "/../") &&
      !strcontains(file.dest, "/./") &&
      !strendswith(file.dest, "/..") &&
      !strendswith(file.dest, "/.")
    ])

    error_message = <<EOF
Extra file destinations must be absolute, normalized paths without dot or
parent-directory components."
EOF
  }
}
