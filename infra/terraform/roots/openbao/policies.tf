resource "vault_policy" "openbao_secrets" {
  name = "openbao-secrets"

  policy = <<-EOT
    path "secret/data/*" {
      capabilities = [
        "create",
        "read",
        "update",
        "delete"
      ]
    }

    path "secret/metadata/*" {
      capabilities = [
        "read",
        "list",
        "delete"
      ]
    }

    path "secret/delete/*" {
      capabilities = ["update"]
    }

    path "secret/undelete/*" {
      capabilities = ["update"]
    }

    path "secret/destroy/*" {
      capabilities = ["update"]
    }
  EOT
}

resource "vault_policy" "openbao_admin" {
  name = "openbao-admin"

  policy = <<-EOT
    path "*" {
      capabilities = [
        "create",
        "read",
        "update",
        "delete",
        "list",
        "sudo"
      ]
    }
  EOT
}
