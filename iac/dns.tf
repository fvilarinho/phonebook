data "cloudflare_zone" "phonebook" {
  filter = {
    name = local.secrets.acme.domain
  }
}

resource "cloudflare_dns_record" "phonebook" {
  count   = 3
  zone_id = data.cloudflare_zone.phonebook.id
  name    = "${local.secrets.app.frontend.host}.${local.secrets.acme.domain}"
  type    = "A"
  content = tolist(linode_instance.phonebook_cluster_nodes[count.index].ipv4)[0]
  ttl     = 1
  proxied = true

  depends_on = [
    data.cloudflare_zone.phonebook,
    linode_instance.phonebook_cluster_nodes
  ]
}
