resource "linode_instance" "phonebook_cluster_nodes" {
    count           = var.compute.count
    label           = "phonebook_cluster_node${count.index}"
    image           = var.compute.os
    region          = var.compute.region
    type            = var.compute.size
    authorized_keys = [ linode_sshkey.phonebook.ssh_key ]
    private_ip      = true

    depends_on = [ tls_private_key.phonebook ]
}

resource "null_resource" "phonebook_cluster_nodes_setup" {
  count = 3

  connection {
    host        = tolist(linode_instance.phonebook_cluster_nodes[count.index].ipv4)[0]
    private_key = tls_private_key.phonebook.private_key_openssh
  }

  provisioner "remote-exec" {
    inline = [
      "apt update",
      "DEBIAN_FRONTEND=noninteractive apt -y upgrade",
      "DEBIAN_FRONTEND=noninteractive apt -y install curl htop unzip net-tools dnsutils",
      "hostnamectl set-hostname phonebook_cluster_node${count.index}"
    ]
  }

  depends_on = [
    tls_private_key.phonebook,
    linode_instance.phonebook_cluster_nodes
  ]
}