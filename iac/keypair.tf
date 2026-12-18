resource "tls_private_key" "phonebook" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "local_sensitive_file" "phonebook_private_key" {
  filename = abspath(pathexpand("../etc/id_rsa"))
  content  = tls_private_key.phonebook.private_key_openssh

  depends_on = [ tls_private_key.phonebook ]
}

resource "linode_sshkey" "phonebook" {
  label   = "phoneoook"
  ssh_key = chomp(tls_private_key.phonebook.public_key_openssh)

  depends_on = [ tls_private_key.phonebook ]
}
