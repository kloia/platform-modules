terraform {
  required_version = ">= 1.5.2"

  required_providers {
    aws = {
      source = "hashicorp/aws"
      # aws_msk_topic first shipped in 6.38.0.
      version = ">= 6.38.0, < 7.0.0"
    }
  }
}
