provider "acme" {
  server_url = local.secrets.acme.url
}

resource "acme_registration" "phonebook" {
  account_key_pem = tls_private_key.phonebook.private_key_pem
  email_address   = local.secrets.acme.email
}

resource "acme_certificate" "phonebook" {
  account_key_pem = acme_registration.phonebook.account_key_pem
  common_name     = "${local.secrets.app.frontend.host}.${local.secrets.acme.domain}"

  dns_challenge {
    provider = "cloudflare"
    config   = {
      CLOUDFLARE_DNS_API_TOKEN = local.secrets.cloudflare.token
    }
  }

  depends_on = [ acme_registration.phonebook ]
}

resource "local_sensitive_file" "phonebook_certificate" {
  filename = abspath(pathexpand("../etc/tls/certs/cert.pem"))
  content  = acme_certificate.phonebook.certificate_pem

  depends_on = [ acme_certificate.phonebook ]
}

resource "local_sensitive_file" "phonebook_certificate_key" {
  filename = abspath(pathexpand("../etc/tls/private/cert.key"))
  content  = acme_certificate.phonebook.private_key_pem

  depends_on = [ acme_certificate.phonebook ]
}