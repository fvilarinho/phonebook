provider "acme" {
  server_url = local.secrets.acme.url
}

resource "acme_registration" "phonebook" {
  account_key_pem = tls_private_key.phonebook.private_key_pem
  email_address   = local.secrets.acme.email
}

resource "acme_certificate" "phonebook_frontend" {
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

resource "local_sensitive_file" "phonebook_frontend_certificate" {
  filename = local.frontend_certificate_filename
  content  = acme_certificate.phonebook_frontend.certificate_pem

  depends_on = [ acme_certificate.phonebook_frontend ]
}

resource "local_sensitive_file" "phonebook_frontend_certificate_key" {
  filename = local.frontend_certificate_key_filename
  content  = acme_certificate.phonebook_frontend.private_key_pem

  depends_on = [ acme_certificate.phonebook_frontend ]
}