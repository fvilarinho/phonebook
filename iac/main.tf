terraform {
  required_providers {
    acme = {
      source  = "vancluever/acme"
      version = "3.7.0"
    }
    
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "5.20.0"
    }

    linode = {
      source  = "linode/linode"
      version = "4.10.0"
    }

    local = {
      source  = "hashicorp/local"
      version = "2.7.0"
    }

    random = {
      source  = "hashicorp/random"
      version = "3.8.1"
    }

    null = {
      source  = "hashicorp/null"
      version = "3.3.1"
    }
  }
}

locals {
  build           = jsondecode(file(abspath(pathexpand("../build.json"))))
  secrets         = jsondecode(file(abspath(pathexpand("../secrets.json"))))
  banner_filename = abspath(pathexpand("../banner.txt"))
}

provider "linode" {
  token = local.secrets.linode.token
}

provider "cloudflare" {
  api_token = local.secrets.cloudflare.token
}