resource "porkbun_dns_record" "zignix_snare_dev_cname" {
  domain    = "snare.dev"
  subdomain = "zignix"
  type      = "CNAME"
  content   = "zignix.netlify.app."
  ttl       = 600
}
