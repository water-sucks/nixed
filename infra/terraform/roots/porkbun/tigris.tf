resource "porkbun_dns_record" "slop" {
  domain    = "snare.dev"
  subdomain = "slop-assets"
  type      = "CNAME"

  content = data.terraform_remote_state.tigris.outputs.slop_endpoint
  ttl     = 600
}
