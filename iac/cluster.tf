locals {
  namespace_manifest_filename = abspath(pathexpand("../etc/namespace.yaml"))
}

resource "local_file" "phonebook_namespace_manifest" {
  filename = local.namespace_manifest_filename
  content  = <<-EOT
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
    source      = local.namespace_manifest_filename
    destination = "/tmp/${basename(local.namespace_manifest_filename)}"
  }

  provisioner "file" {
    source      = local.database_settings_manifest_filename
    destination = "/tmp/${basename(local.database_settings_manifest_filename)}"
  }

  provisioner "file" {
    source      = local.database_credentials_manifest_filename
    destination = "/tmp/${basename(local.database_credentials_manifest_filename)}"
  }

  provisioner "file" {
    source      = local.database_manifest_filename
    destination = "/tmp/${basename(local.database_manifest_filename)}"
  }

  provisioner "file" {
    source      = local.backend_settings_manifest_filename
    destination = "/tmp/${basename(local.backend_settings_manifest_filename)}"
  }

  provisioner "file" {
    source      = local.backend_manifest_filename
    destination = "/tmp/${basename(local.backend_manifest_filename)}"
  }

  provisioner "file" {
    source      = local.frontend_assets_manifest_filename
    destination = "/tmp/${basename(local.frontend_assets_manifest_filename)}"
  }

  provisioner "file" {
    source      = local.frontend_settings_manifest_filename
    destination = "/tmp/${basename(local.frontend_settings_manifest_filename)}"
  }

  provisioner "file" {
    source      = local.frontend_manifest_filename
    destination = "/tmp/${basename(local.frontend_manifest_filename)}"
  }

  provisioner "remote-exec" {
    inline = [
      "cd /tmp",
      "kubectl apply -f ${basename(local.namespace_manifest_filename)}",
      "kubectl apply -f ${basename(local.database_settings_manifest_filename)}",
      "kubectl apply -f ${basename(local.database_credentials_manifest_filename)}",
      "kubectl apply -f ${basename(local.database_manifest_filename)}",
      "kubectl apply -f ${basename(local.backend_settings_manifest_filename)}",
      "kubectl apply -f ${basename(local.backend_manifest_filename)}",
      "kubectl apply --server-side -f ${basename(local.frontend_assets_manifest_filename)}",
      "kubectl apply --server-side -f ${basename(local.frontend_settings_manifest_filename)}",
      "kubectl apply -f ${basename(local.frontend_manifest_filename)}",
      "rm -rf /tmp/*.yaml"
    ]
  }

  depends_on = [
    tls_private_key.phonebook,
    linode_instance.phonebook_cluster_nodes,
    null_resource.phonebook_cluster_nodes_setup,
    null_resource.phonebook_cluster_controlplane,
    null_resource.phonebook_cluster_workers,
    local_file.phonebook_namespace_manifest,
    local_file.phonebook_frontend_assets_manifest,
    local_sensitive_file.phonebook_frontend_settings_manifest,
    local_file.phonebook_frontend_manifest,
    local_file.phonebook_backend_settings_manifest,
    local_file.phonebook_backend_manifest,
    local_file.phonebook_database_settings_manifest,
    local_sensitive_file.phonebook_database_credentials_manifest,
    local_file.phonebook_database_manifest
  ]
}
