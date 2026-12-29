locals {
  cluster_namespace_manifest_filename = "namespace.yaml"
}

locals {
  cluster_namespace_manifest = <<-EOT
apiVersion: v1
kind: Namespace
metadata:
  name: ${local.build.name}
EOT
}

resource "random_string" "phonebook_cluster_token" {
  length  = 16
  special = false
}

resource "null_resource" "phonebook_cluster_controlplane" {
    connection {
        host        = tolist(linode_instance.phonebook_cluster_nodes[0].ipv4)[0]
        private_key = tls_private_key.phonebook.private_key_openssh
    }

    provisioner "remote-exec" {
        inline = [
            "curl -sfL https://get.k3s.io | K3S_TOKEN=\"${random_string.phonebook_cluster_token.result}\" sh -"
        ]
    }

    depends_on = [
        tls_private_key.phonebook,
        linode_instance.phonebook_cluster_nodes,
        null_resource.phonebook_cluster_nodes_setup,
        random_string.phonebook_cluster_token
    ]
}

resource "null_resource" "phonebook_cluster_workers" {
    count = 2

    connection {
        host        = tolist(linode_instance.phonebook_cluster_nodes[count.index + 1].ipv4)[0]
        private_key = tls_private_key.phonebook.private_key_openssh
    }

    provisioner "remote-exec" {
        inline = [
            "curl -sfL https://get.k3s.io | K3S_URL=https://${tolist(linode_instance.phonebook_cluster_nodes[0].ipv4)[0]}:6443 K3S_TOKEN=\"${random_string.phonebook_cluster_token.result}\" sh -"
        ]
    }

    depends_on = [
        tls_private_key.phonebook,
        linode_instance.phonebook_cluster_nodes,
        null_resource.phonebook_cluster_nodes_setup,
        null_resource.phonebook_cluster_controlplane,
        random_string.phonebook_cluster_token
    ]
}

resource "null_resource" "phonebook_cluster_setup" {
  triggers = {
    hash = timestamp()
  }

  connection {
    host        = tolist(linode_instance.phonebook_cluster_nodes[0].ipv4)[0]
    private_key = tls_private_key.phonebook.private_key_openssh
  }

  provisioner "file" {
    content     = local.cluster_namespace_manifest
    destination = "/tmp/${local.cluster_namespace_manifest_filename}"
  }

  provisioner "file" {
    content     = local.cluster_database_settings_manifest
    destination = "/tmp/${local.cluster_database_settings_manifest_filename}"
  }

  provisioner "file" {
    content     = local.cluster_database_credentials_manifest
    destination = "/tmp/${local.cluster_database_credentials_manifest_filename}"
  }

  provisioner "file" {
    content     = local.cluster_database_manifest
    destination = "/tmp/${local.cluster_database_manifest_filename}"
  }

  provisioner "file" {
    content     = local.cluster_backend_settings_manifest
    destination = "/tmp/${local.cluster_backend_settings_manifest_filename}"
  }

  provisioner "file" {
    content     = local.cluster_backend_manifest
    destination = "/tmp/${local.cluster_backend_manifest_filename}"
  }

  provisioner "file" {
    content     = local.cluster_frontend_assets_manifest
    destination = "/tmp/${local.cluster_frontend_assets_manifest_filename}"
  }

  provisioner "file" {
    content     = local.cluster_frontend_settings_manifest
    destination = "/tmp/${local.cluster_frontend_settings_manifest_filename}"
  }

  provisioner "file" {
    content     = local.cluster_frontend_manifest
    destination = "/tmp/${local.cluster_frontend_manifest_filename}"
  }

  provisioner "remote-exec" {
    inline = [
      "cd /tmp",
      "kubectl apply -f ${local.cluster_namespace_manifest_filename}",
      "kubectl apply -f ${local.cluster_database_settings_manifest_filename}",
      "kubectl apply -f ${local.cluster_database_credentials_manifest_filename}",
      "kubectl apply -f ${local.cluster_database_manifest_filename}",
      "kubectl apply -f ${local.cluster_backend_settings_manifest_filename}",
      "kubectl apply -f ${local.cluster_backend_manifest_filename}",
      "kubectl apply --server-side -f ${local.cluster_frontend_assets_manifest_filename}",
      "kubectl apply --server-side -f ${local.cluster_frontend_settings_manifest_filename}",
      "kubectl apply -f ${local.cluster_frontend_manifest_filename}",
      "rm -rf /tmp/*.yaml"
    ]
  }

  depends_on = [
    linode_instance.phonebook_cluster_nodes,
    null_resource.phonebook_cluster_nodes_setup,
    null_resource.phonebook_cluster_controlplane,
    null_resource.phonebook_cluster_workers,
    tls_private_key.phonebook,
    local_sensitive_file.phonebook_credentials,
    local_sensitive_file.phonebook_certificate,
    local_sensitive_file.phonebook_certificate_key
  ]
}
