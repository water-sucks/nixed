resource "porkbun_dns_record" "app" {
  domain    = "snare.dev"
  subdomain = "pangolin"
  type      = "A"
  content   = data.terraform_remote_state.vultr.outputs.john_madden_ipv4
  ttl       = 600
}

resource "porkbun_dns_record" "__snare_dev_a" {
  domain    = "snare.dev"
  subdomain = "*"
  type      = "A"
  content   = data.terraform_remote_state.vultr.outputs.john_madden_ipv4
  ttl       = 600
}
