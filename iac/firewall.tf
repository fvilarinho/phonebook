data "http" "my_ip" {
  url = "https://ipinfo.io"
}

resource "linode_firewall" "phonebook_cluster_nodes" {
  label           = "phonebook_cluster"  
  inbound_policy  = "DROP"
  outbound_policy = "ACCEPT"

  inbound {
    label    = "allow-http"
    action   = "ACCEPT"
    protocol = "TCP"
    ports    = "80"
    ipv4     = [ "0.0.0.0/0" ]
  }
  
  inbound {
    label    = "allow-https"
    action   = "ACCEPT"
    protocol = "TCP"
    ports    = "443"
    ipv4     = [ "0.0.0.0/0" ]
  }

  inbound {
    label    = "allow-ssh"
    action   = "ACCEPT"
    protocol = "TCP"
    ports    = "22"
    ipv4     = [ "${jsondecode(chomp(data.http.my_ip.response_body)).ip}/32" ]
  }

  dynamic "inbound" {
    for_each = toset([for i in range(3) : tostring(i)])

    content {
        label    = "allow-controlplane-api-for-node${inbound.value}"
        action   = "ACCEPT"
        protocol = "TCP"
        ports    = "6443"
        ipv4     = [ "${tolist(linode_instance.phonebook_cluster_nodes[inbound.value].ipv4)[0]}/32" ]
    }
  }

  dynamic "inbound" {
    for_each = toset([for i in range(3) : tostring(i)])

    content {
        label    = "allow-metrics-api-for-node${inbound.value}"
        action   = "ACCEPT"
        protocol = "TCP"
        ports    = "10250"
        ipv4     = [ "${tolist(linode_instance.phonebook_cluster_nodes[inbound.value].ipv4)[0]}/32" ]
    }
  }

  dynamic "inbound" {
    for_each = toset([for i in range(3) : tostring(i)])

    content {
        label    = "allow-flannel-for-node${inbound.value}"
        action   = "ACCEPT"
        protocol = "UDP"
        ports    = "8472"
        ipv4     = [ "${tolist(linode_instance.phonebook_cluster_nodes[inbound.value].ipv4)[0]}/32" ]
    }
  }

  dynamic "inbound" {
    for_each = toset([for i in range(3) : tostring(i)])

    content {
        label    = "allow-wireguard-for-node${inbound.value}"
        action   = "ACCEPT"
        protocol = "UDP"
        ports    = "51820"
        ipv4     = [ "${tolist(linode_instance.phonebook_cluster_nodes[inbound.value].ipv4)[0]}/32" ]
    }
  }

  depends_on = [
    linode_instance.phonebook_cluster_nodes,
    data.http.my_ip
  ]
}

resource "linode_firewall_device" "phonebook_cluster_nodes" {
  count       = 3 
  firewall_id = linode_firewall.phonebook_cluster_nodes.id
  entity_id   = linode_instance.phonebook_cluster_nodes[count.index].id

  depends_on = [
    linode_firewall.phonebook_cluster_nodes,
    linode_instance.phonebook_cluster_nodes
  ]
}