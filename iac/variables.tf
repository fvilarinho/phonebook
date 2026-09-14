variable "compute" {
  default = {
    approved_ami_id = "ami-07574623ba26e48f8"
    ami_id          = "ami-025d99823a4caad37"
    instance_type   = "c8i-flex.large"
    user            = "ubuntu"
    home_dir        = "/home/ubuntu"
  }
}

variable "network" {
  default = {
    vpc = {
      cidr = "10.0.0.0/16"

      public_subnet_a = {
        cidr = "10.0.1.0/24"
      }

      private_subnet_a = {
        cidr = "10.0.2.0/24"
      }

      public_subnet_b = {
        cidr = "10.0.3.0/24"
      }

      private_subnet_b = {
        cidr = "10.0.4.0/24"
      }
    }
  }
}

variable "bastion" {
  default = {
    restrictions = {
      allowed_ips = [ "179.97.191.75/32" ]
    }
  }
}

variable "waf" {
  default = {
    restrictions = {
      rate_limit   = 10
      body_size    = 16384
      allowed_ips  = []
      allowed_geos = ["BR", "US"]
    }
  }
}