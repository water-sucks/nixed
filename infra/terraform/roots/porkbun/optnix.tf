resource "porkbun_dns_record" "optnix_snare_dev_cname" {
  domain    = "snare.dev"
  subdomain = "optnix"
  type      = "CNAME"
  content   = "optnix-snare-dev.netlify.app."
  ttl       = 600
}


