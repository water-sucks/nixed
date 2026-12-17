resource "porkbun_dns_record" "snare_dev_ns-1" {
  domain  = "snare.dev"
  type    = "NS"
  content = "curitiba.porkbun.com"
  ttl     = 86400
}

resource "porkbun_dns_record" "snare_dev_ns-2" {
  domain  = "snare.dev"
  type    = "NS"
  content = "fortaleza.porkbun.com"
  ttl     = 86400
}

resource "porkbun_dns_record" "snare_dev_ns-3" {
  domain  = "snare.dev"
  type    = "NS"
  content = "maceio.porkbun.com"
  ttl     = 86400
}

resource "porkbun_dns_record" "snare_dev_ns-4" {
  domain  = "snare.dev"
  type    = "NS"
  content = "salvador.porkbun.com"
  ttl     = 86400
}


