variable "compute" {
  default = {
    count  = 3
    region = "us-mia"
    os     = "linode/debian13"
    size   = "g6-nanode-1"
  }
}
