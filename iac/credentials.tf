resource "local_sensitive_file" "phonebook_frontend_credentials" {
  filename = local.frontend_credentials_filename
  content  = "${local.secrets.app.frontend.user}:${bcrypt(local.secrets.app.frontend.password, 10)}\n"
}