resource "linode_object_storage_bucket" "phonebook" {
  region = "us-iad-2"
  label  = local.build.name
  acl    = "public-read" 
}

resource "linode_object_storage_key" "phonebook" {
  label   = "${local.build.name}-key"

  bucket_access {
    bucket_name = local.build.name
    region      = linode_object_storage_bucket.phonebook.region
    permissions = "read_write"
  }

  depends_on = [ linode_object_storage_bucket.phonebook ]
}