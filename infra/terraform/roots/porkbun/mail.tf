resource "porkbun_dns_record" "snare_dev_mx-1" {
  domain   = "snare.dev"
  type     = "MX"
  content  = "in1-smtp.messagingengine.com"
  ttl      = 600
  priority = 10
}

resource "porkbun_dns_record" "snare_dev_mx-2" {
  domain   = "snare.dev"
  type     = "MX"
  content  = "in2-smtp.messagingengine.com"
  ttl      = 600
  priority = 20
}

resource "porkbun_dns_record" "_dmarc_snare_dev_txt-dmarc" {
  domain    = "snare.dev"
  subdomain = "_dmarc"
  type      = "TXT"
  content   = "v=DMARC1; p=quarantine"
  ttl       = 600
}

resource "porkbun_dns_record" "snare_dev_txt-spf" {
  domain  = "snare.dev"
  type    = "TXT"
  content = "v=spf1 include:spf.messagingengine.com ?all"
  ttl     = 600
}
