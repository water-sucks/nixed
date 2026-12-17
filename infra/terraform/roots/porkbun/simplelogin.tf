resource "porkbun_dns_record" "simple_snare_dev_mx-1" {
  domain    = "snare.dev"
  subdomain = "simple"
  type      = "MX"
  content   = "mx1.simplelogin.co."
  ttl       = 600
  priority  = 10
}

resource "porkbun_dns_record" "simple_snare_dev_mx-2" {
  domain    = "snare.dev"
  subdomain = "simple"
  type      = "MX"
  content   = "mx2.simplelogin.co."
  ttl       = 600
  priority  = 20
}

resource "porkbun_dns_record" "fm1__domainkey_snare_dev_cname" {
  domain    = "snare.dev"
  subdomain = "fm1._domainkey"
  type      = "CNAME"
  content   = "fm1.snare.dev.dkim.fmhosted.com"
  ttl       = 600
}

resource "porkbun_dns_record" "fm2__domainkey_snare_dev_cname" {
  domain    = "snare.dev"
  subdomain = "fm2._domainkey"
  type      = "CNAME"
  content   = "fm2.snare.dev.dkim.fmhosted.com"
  ttl       = 600
}

resource "porkbun_dns_record" "fm3__domainkey_snare_dev_cname" {
  domain    = "snare.dev"
  subdomain = "fm3._domainkey"
  type      = "CNAME"
  content   = "fm3.snare.dev.dkim.fmhosted.com"
  ttl       = 600
}

resource "porkbun_dns_record" "dkim__domainkey_simple_snare_dev_cname" {
  domain    = "snare.dev"
  subdomain = "dkim._domainkey.simple"
  type      = "CNAME"
  content   = "dkim._domainkey.simplelogin.co."
  ttl       = 600
}

resource "porkbun_dns_record" "dkim02__domainkey_simple_snare_dev_cname" {
  domain    = "snare.dev"
  subdomain = "dkim02._domainkey.simple"
  type      = "CNAME"
  content   = "dkim02._domainkey.simplelogin.co."
  ttl       = 600
}

resource "porkbun_dns_record" "dkim03__domainkey_simple_snare_dev_cname" {
  domain    = "snare.dev"
  subdomain = "dkim03._domainkey.simple"
  type      = "CNAME"
  content   = "dkim03._domainkey.simplelogin.co."
  ttl       = 600
}

resource "porkbun_dns_record" "_dmarc_simple_snare_dev_txt-dmarc1" {
  domain    = "snare.dev"
  subdomain = "_dmarc.simple"
  type      = "TXT"
  content   = "v=DMARC1; p=quarantine; pct=100; adkim=s; aspf=s"
  ttl       = 600
}

resource "porkbun_dns_record" "simple_snare_dev_txt-spf1" {
  domain    = "snare.dev"
  subdomain = "simple"
  type      = "TXT"
  content   = "v=spf1 include:simplelogin.co ~all"
  ttl       = 600
}

resource "porkbun_dns_record" "simple_snare_dev_txt-sl-verification" {
  domain    = "snare.dev"
  subdomain = "simple"
  type      = "TXT"
  content   = "sl-verification=jxjyvwujeujbiqssrtmkknjqiahvsy"
  ttl       = 600
}
