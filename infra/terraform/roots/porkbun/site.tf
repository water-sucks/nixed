resource "porkbun_dns_record" "snare_dev_alias" {
  domain  = "snare.dev"
  type    = "ALIAS"
  content = "apex-loadbalancer.netlify.com"
  ttl     = 600
}

resource "porkbun_dns_record" "www_snare_dev_alias" {
  domain    = "snare.dev"
  subdomain = "www"
  type      = "ALIAS"
  content   = "apex-loadbalancer.netlify.com"
  ttl       = 600
}

resource "porkbun_dns_record" "snare_dev_txt" {
  domain  = "snare.dev"
  type    = "TXT"
  content = "google-site-verification=nRKS4BBBzePv031aXSHkaWe9Oiv21aZZ3hp1EoPyFjs"
  ttl     = 600
}
