resource "vault_policy" "recovery" {
  name = "recovery"

  policy = <<-EOT
    path "sys/generate-root-token/*" {
      capabilities = ["create", "read", "update", "delete", "sudo"]
    }

    path "sys/generate-recovery-token/*" {
      capabilities = ["create", "read", "update", "delete", "sudo"]
    }
  EOT
}

resource "vault_auth_backend" "userpass" {
  type        = "userpass"
  path        = "userpass"
  description = "Local authentication for initiating recovery"
}
